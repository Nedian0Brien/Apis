import AppKit
import Foundation
import Observation

/// 앱이 싣고 다니는 데몬을 띄우고 감시한다.
/// - 이미 그 포트에 데몬이 떠 있으면 붙기만 한다. 앱을 닫아도 데몬은 남아 에이전트가 하던 일을 이어 간다.
/// - Node는 번들의 `Resources/runtime/node`, 데몬은 `Resources/daemon`을 쓴다. 개발 빌드는 `APIS_DAEMON_DIR`(레포 루트)를 쓴다.
/// - 로그인 셸의 환경(PATH 등)을 읽어 데몬에 넘긴다. Finder에서 연 앱에는 셸의 PATH가 없어 claude, codex, git을 못 찾는다.
@MainActor
@Observable
final class DaemonHost {
    struct Config {
        var port: Int
        var home: URL
        var logFile: URL
    }

    enum Status: Equatable {
        case idle, starting, running(pid: Int32), external, failed(String)
    }

    private(set) var status: Status = .idle
    /// 다시 시작하는 중(오류 띠의 단추가 돌고 있는 동안)
    private(set) var restarting = false
    @ObservationIgnored let config: Config
    @ObservationIgnored private var process: Process?
    @ObservationIgnored private var restarts = 0
    @ObservationIgnored private var stopping = false

    var url: URL { URL(string: "ws://127.0.0.1:\(config.port)/ws")! }

    static let shared = DaemonHost()

    init() {
        let defaults = UserDefaults.standard
        let port = defaults.integer(forKey: "daemonPort")
        let support = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("Apis", isDirectory: true)
        let logs = FileManager.default.urls(for: .libraryDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("Logs/Apis", isDirectory: true)
        config = Config(
            port: port > 0 ? port : 6780,
            home: support.appendingPathComponent("daemon", isDirectory: true),
            logFile: logs.appendingPathComponent("daemon.log")
        )
    }

    /// 데몬이 떠 있게 한다. 이미 떠 있으면 그대로 쓴다.
    func ensureRunning() async {
        if await Self.listening(port: config.port) {
            status = .external
            return
        }
        launch()
        // 처음 뜨는 데 몇 초 걸린다(플러그인 준비)
        for _ in 0..<60 {
            if await Self.listening(port: config.port) { return }
            try? await Task.sleep(for: .milliseconds(250))
            if case .failed = status { return }
        }
    }

    private func launch() {
        guard let node = Self.nodeBinary() else { status = .failed("Node를 찾지 못했다"); return }
        guard let entry = Self.daemonEntry() else { status = .failed("데몬 파일을 찾지 못했다"); return }
        let fm = FileManager.default
        try? fm.createDirectory(at: config.home, withIntermediateDirectories: true)
        try? fm.createDirectory(at: config.logFile.deletingLastPathComponent(), withIntermediateDirectories: true)
        if !fm.fileExists(atPath: config.logFile.path) { fm.createFile(atPath: config.logFile.path, contents: nil) }

        var env = Self.loginEnvironment
        env["PASEO_HOME"] = config.home.path
        env["PASEO_LISTEN"] = "127.0.0.1:\(config.port)"
        env["PASEO_DICTATION_ENABLED"] = "false"
        env["PASEO_NODE_ENV"] = "production"
        // 이벤트 루프 지연 측정(10ms 타이머)이 쉬는 데몬을 초당 약 180번 깨운다: 배터리를 위해 끈다
        env["PASEO_EVENT_LOOP_DELAY_MONITOR"] = "0"
        env["APIS_APP"] = "1"
        // 페어링 주소는 iPhone·iPad의 Apis가 여는 apis://pair로
        env["PASEO_APP_BASE_URL"] = "apis://pair"
        // 릴레이(iPhone·iPad 연결): 켰을 때만 데몬이 릴레이에 밖으로 붙는다
        let relay = Self.relaySettings
        env["PASEO_RELAY_ENABLED"] = relay.enabled ? "true" : "false"
        env["PASEO_RELAY_ENDPOINT"] = relay.endpoint
        env["PASEO_RELAY_USE_TLS"] = relay.tls ? "true" : "false"
        // 데몬이 띄우는 에이전트가 쓸 node도 같은 것으로
        env["PATH"] = node.deletingLastPathComponent().path + ":" + (env["PATH"] ?? "/usr/bin:/bin")

        let p = Process()
        p.executableURL = node
        p.arguments = [entry.path]
        p.environment = env
        p.currentDirectoryURL = config.home
        if let log = try? FileHandle(forWritingTo: config.logFile) {
            log.seekToEndOfFile()
            p.standardOutput = log
            p.standardError = log
        }
        p.terminationHandler = { [weak self] proc in
            Task { @MainActor in self?.exited(proc.terminationStatus) }
        }
        do {
            try p.run()
            process = p
            status = .running(pid: p.processIdentifier)
        } catch {
            status = .failed(error.localizedDescription)
        }
    }

    private func exited(_ code: Int32) {
        process = nil
        guard !stopping else { return }
        // 다른 데몬이 같은 폴더를 잡고 있으면(pid 잠금) 그쪽에 붙는다
        Task {
            if await Self.listening(port: config.port) { status = .external; return }
            restarts += 1
            guard restarts <= 5 else { status = .failed("데몬이 계속 멈춘다(종료 코드 \(code)). 로그: \(config.logFile.path)"); return }
            try? await Task.sleep(for: .seconds(Double(restarts)))
            launch()
        }
    }

    /// 데몬을 멈추고 다시 띄운다(메뉴와 오류 띠의 「데몬 다시 시작」).
    /// 앱을 닫아도 데몬은 남으므로, 지난번에 띄운 데몬(이 앱의 데몬 폴더의 paseo.pid)도 멈춘다. 다른 폴더의 데몬은 건드리지 않는다.
    func restart() async {
        guard !restarting else { return }
        restarting = true
        defer { restarting = false }
        await stop()
        stopping = false
        restarts = 0
        status = .starting
        await ensureRunning()
        if case .starting = status, await Self.listening(port: config.port) { status = .external }
    }

    /// 이 앱의 데몬을 멈추고 포트가 풀릴 때까지(길어야 8초) 기다린다. 멈춘 뒤 다시 띄우지 않는다(업데이트 전에 부른다).
    /// 이 앱이 띄운 데몬과, 이 앱의 데몬 폴더에 pid를 적은 데몬만 멈춘다. 그래도 포트를 쥔 것이 이 번들의 Node면 그것도 멈춘다.
    func stop() async {
        stopping = true
        if let p = process {
            p.terminate()
        } else if let pid = ownDaemonPID() {
            kill(pid, SIGTERM)
        }
        process = nil
        for round in 0..<2 {
            for _ in 0..<32 {
                try? await Task.sleep(for: .milliseconds(250))
                if !(await Self.listening(port: config.port)) { return }
            }
            guard round == 0 else { break }
            for pid in Self.listeners(port: config.port) where Self.path(of: pid)?.hasPrefix(Bundle.main.bundlePath + "/") == true {
                kill(pid, SIGTERM)
            }
        }
    }

    /// 그 포트에서 듣는 프로세스
    static func listeners(port: Int) -> [pid_t] {
        let p = Process()
        p.executableURL = URL(fileURLWithPath: "/usr/sbin/lsof")
        p.arguments = ["-tnP", "-iTCP:\(port)", "-sTCP:LISTEN"]
        let out = Pipe()
        p.standardOutput = out
        p.standardError = FileHandle.nullDevice
        guard (try? p.run()) != nil else { return [] }
        p.waitUntilExit()
        let text = String(data: out.fileHandleForReading.readDataToEndOfFile(), encoding: .utf8) ?? ""
        return text.split(separator: "\n").compactMap { pid_t($0) }
    }

    /// 프로세스의 실행 파일 경로
    static func path(of pid: pid_t) -> String? {
        var buf = [CChar](repeating: 0, count: 4096)
        guard proc_pidpath(pid, &buf, UInt32(buf.count)) > 0 else { return nil }
        return String(cString: buf)
    }

    /// 이 앱의 데몬 폴더에 적힌 데몬 pid(살아 있을 때만)
    private func ownDaemonPID() -> pid_t? {
        let file = config.home.appendingPathComponent("paseo.pid")
        guard let text = try? String(contentsOf: file, encoding: .utf8) else { return nil }
        // pid 파일은 숫자 하나 또는 {"pid": n, ...} 꼴이다
        let digits = text.range(of: #"\d+"#, options: .regularExpression).map { String(text[$0]) }
        guard let n = digits.flatMap({ Int32($0) }), n > 1, kill(n, 0) == 0 else { return nil }
        return n
    }

    /// 데몬 로그를 콘솔 앱으로 연다
    func openLog() {
        NSWorkspace.shared.open(config.logFile)
    }

    // MARK: 릴레이

    /// Apis 릴레이(오라클 서버). `-relayEndpoint`, `-relayTls`로 바꿀 수 있다.
    static let defaultRelayEndpoint = "apis-relay.projects.ai.kr:443"
    static var relaySettings: (enabled: Bool, endpoint: String, tls: Bool) {
        let d = UserDefaults.standard
        let endpoint = d.string(forKey: "relayEndpoint") ?? defaultRelayEndpoint
        let tls = d.object(forKey: "relayTls") == nil ? endpoint.hasSuffix(":443") : d.bool(forKey: "relayTls")
        return (d.bool(forKey: "relayEnabled"), endpoint, tls)
    }

    /// 설정의 「밖에서 접속」: 데몬을 다시 띄워야 하므로 먼저 묻는다(일하던 티켓이 멈춘다).
    func setRelay(_ on: Bool) async {
        guard Self.relaySettings.enabled != on else { return }
        let verb = on ? "켜기" : "끄기"
        guard AppTools.choose("밖에서 접속을 \(on ? "켤" : "끌")까요?", "데몬이 다시 뜨고, 일하던 티켓은 멈춘다.", buttons: [verb, "취소"]) == verb else { return }
        UserDefaults.standard.set(on, forKey: "relayEnabled")
        await restart()
    }

    /// 릴레이를 켜고 데몬을 다시 띄운다(하던 에이전트는 멈춘다).
    func enableRelay() async {
        UserDefaults.standard.set(true, forKey: "relayEnabled")
        await restart()
    }

    // MARK: 찾기

    static func nodeBinary() -> URL? {
        let fm = FileManager.default
        if let bundled = Bundle.main.resourceURL?.appendingPathComponent("runtime/node"), fm.isExecutableFile(atPath: bundled.path) {
            return bundled
        }
        if let dir = ProcessInfo.processInfo.environment["APIS_NODE"], fm.isExecutableFile(atPath: dir) { return URL(fileURLWithPath: dir) }
        for dir in (loginEnvironment["PATH"] ?? "").split(separator: ":") {
            let path = "\(dir)/node"
            if fm.isExecutableFile(atPath: path) { return URL(fileURLWithPath: path) }
        }
        return nil
    }

    static func daemonEntry() -> URL? {
        let fm = FileManager.default
        let rel = "packages/server/dist/scripts/supervisor-entrypoint.js"
        if let bundled = Bundle.main.resourceURL?.appendingPathComponent("daemon/" + rel), fm.fileExists(atPath: bundled.path) {
            return bundled
        }
        if let dir = ProcessInfo.processInfo.environment["APIS_DAEMON_DIR"] ?? UserDefaults.standard.string(forKey: "daemonDir") {
            let url = URL(fileURLWithPath: dir).appendingPathComponent(rel)
            if fm.fileExists(atPath: url.path) { return url }
        }
        return nil
    }

    /// 그 포트에 HTTP로 답하는 것이 있는지.
    static func listening(port: Int) async -> Bool {
        var req = URLRequest(url: URL(string: "http://127.0.0.1:\(port)/")!)
        req.timeoutInterval = 1.0
        do {
            let (_, res) = try await URLSession.shared.data(for: req)
            return (res as? HTTPURLResponse) != nil
        } catch {
            return false
        }
    }

    /// 로그인 셸에서 읽은 환경. 한 번 읽고 둔다.
    static let loginEnvironment: [String: String] = {
        var env = ProcessInfo.processInfo.environment
        let shell = env["SHELL"] ?? "/bin/zsh"
        let marker = "__APIS_ENV_\(UUID().uuidString.prefix(8))__"
        let p = Process()
        p.executableURL = URL(fileURLWithPath: shell)
        p.arguments = ["-ilc", "printf '\(marker)'; /usr/bin/env -0"]
        let out = Pipe()
        p.standardOutput = out
        p.standardError = FileHandle.nullDevice
        p.standardInput = FileHandle.nullDevice
        do {
            try p.run()
            let box = DataBox()
            let done = DispatchSemaphore(value: 0)
            let handle = out.fileHandleForReading
            DispatchQueue.global().async { box.data = handle.readDataToEndOfFile(); done.signal() }
            if done.wait(timeout: .now() + 8) == .timedOut {
                p.terminate()
                _ = done.wait(timeout: .now() + 1)
            }
            let data = box.data
            if let text = String(data: data, encoding: .utf8), let r = text.range(of: marker) {
                for entry in text[r.upperBound...].split(separator: "\0") {
                    guard let eq = entry.firstIndex(of: "=") else { continue }
                    let key = String(entry[..<eq]), value = String(entry[entry.index(after: eq)...])
                    if ["PWD", "SHLVL", "_", "OLDPWD"].contains(key) { continue }
                    env[key] = value
                }
            }
        } catch {}
        let home = NSHomeDirectory()
        let extra = ["/opt/homebrew/bin", "/usr/local/bin", "\(home)/.local/bin", "\(home)/.bun/bin", "\(home)/.npm-global/bin"]
        var path = (env["PATH"] ?? "/usr/bin:/bin:/usr/sbin:/sbin").split(separator: ":").map(String.init)
        for dir in extra where !path.contains(dir) { path.append(dir) }
        env["PATH"] = path.joined(separator: ":")
        return env
    }()
}

private final class DataBox: @unchecked Sendable {
    var data = Data()
}
