import AppKit
import Foundation
import Observation

/// 메뉴의 도구: 명령줄 도구 설치, 원격 데몬(SSH 터널)에 연결.
@MainActor
enum AppTools {
    // MARK: 명령줄 도구

    /// `~/.local/bin/apis`를 만든다. 앱에 실은 Node로 앱에 실은 CLI를 띄우고, 앱의 데몬(6780)에 붙는다.
    static func installCLI() -> String {
        guard let res = Bundle.main.resourceURL else { return "앱 폴더를 찾지 못했다" }
        let node = res.appendingPathComponent("runtime/node").path
        let cli = res.appendingPathComponent("daemon/packages/cli/bin/paseo").path
        guard FileManager.default.isExecutableFile(atPath: node), FileManager.default.fileExists(atPath: cli) else {
            return "이 빌드에는 명령줄 도구가 실려 있지 않다(배포용 앱에서 설치한다)"
        }
        let port = DaemonHost.shared.config.port
        let dir = URL(fileURLWithPath: NSHomeDirectory()).appendingPathComponent(".local/bin")
        let target = dir.appendingPathComponent("apis")
        let script = """
        #!/bin/sh
        # Apis 명령줄 도구: Apis 앱의 데몬에 붙는 Paseo CLI. 예: apis ls, apis run "할 일", apis logs <id>
        export PASEO_HOST="${PASEO_HOST:-127.0.0.1:\(port)}"
        exec "\(node)" --disable-warning=DEP0040 "\(cli)" "$@"

        """
        do {
            try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
            try script.write(to: target, atomically: true, encoding: .utf8)
            try FileManager.default.setAttributes([.posixPermissions: 0o755], ofItemAtPath: target.path)
        } catch {
            return "설치하지 못했다: \(error.localizedDescription)"
        }
        let path = DaemonHost.loginEnvironment["PATH"] ?? ""
        return path.split(separator: ":").contains(Substring(dir.path)) ? "설치했다: \(target.path)" : "설치했다: \(target.path) (PATH에 ~/.local/bin을 더해야 한다)"
    }

    // MARK: 원격 데몬

    /// 붙어 있는 원격 호스트(없으면 이 Mac)
    static var remoteHost: String?

    /// `host` 또는 `host:원격포트`로 SSH 터널을 열고 그 주소를 돌려준다. 원격의 데몬(기본 6767)에 이 Mac의 포트로 붙는다.
    /// 터널이 열리기 전에는 연결이 다시 붙기를 되풀이한다. 비밀번호를 묻지 않는(키로 들어가는) 호스트여야 한다.
    static func startTunnel(_ spec: String) -> URL {
        let parts = spec.split(separator: ":", maxSplits: 1).map(String.init)
        let host = parts[0]
        let remotePort = parts.count > 1 ? parts[1] : "6767"
        let local = 6790 + abs(host.hashValue % 100)
        let p = Process()
        p.executableURL = URL(fileURLWithPath: "/usr/bin/ssh")
        p.arguments = ["-N", "-o", "ExitOnForwardFailure=yes", "-o", "ServerAliveInterval=20", "-o", "BatchMode=yes",
                       "-L", "\(local):127.0.0.1:\(remotePort)", host]
        p.environment = DaemonHost.loginEnvironment
        p.standardOutput = FileHandle.nullDevice
        // ssh가 남기는 말(호스트를 못 찾음, 키 거부, 포트 사용 중)을 모아 터널이 끊기면 오류 띠에 보인다
        let err = Pipe()
        p.standardError = err
        let box = TunnelLog()
        err.fileHandleForReading.readabilityHandler = { h in
            let d = h.availableData
            if d.isEmpty { h.readabilityHandler = nil; return }
            box.append(String(decoding: d, as: UTF8.self))
        }
        p.terminationHandler = { proc in
            let text = box.text.trimmingCharacters(in: .whitespacesAndNewlines)
            let line = text.split(separator: "\n").last.map(String.init)
            Task { @MainActor in
                AppHealth.shared.tunnelError = "SSH 터널이 닫혔다(\(host), 종료 코드 \(proc.terminationStatus))" + (line.map { ": " + $0 } ?? "")
            }
        }
        do { try p.run() } catch { AppHealth.shared.tunnelError = "ssh를 띄우지 못했다: " + error.localizedDescription }
        tunnel = p
        remoteHost = host
        // 앱이 끝나면 터널도 닫는다
        NotificationCenter.default.addObserver(forName: NSApplication.willTerminateNotification, object: nil, queue: nil) { _ in p.terminate() }
        return URL(string: "ws://127.0.0.1:\(local)/ws")!
    }

    static var tunnel: Process?

    /// 원격 데몬에 붙은 앱으로 다시 연다(지금 창은 닫힌다). 이 Mac으로 돌아갈 때는 host를 비운다.
    static func relaunch(remote host: String?) {
        let config = NSWorkspace.OpenConfiguration()
        config.createsNewApplicationInstance = true
        config.arguments = host.map { ["-ssh", $0] } ?? []
        NSWorkspace.shared.openApplication(at: Bundle.main.bundleURL, configuration: config) { _, _ in
            Task { @MainActor in NSApp.terminate(nil) }
        }
    }

    /// 글 한 줄을 묻는 창
    static func ask(_ title: String, _ message: String, placeholder: String, value: String = "", button: String = "연결") -> String? {
        let alert = NSAlert()
        alert.messageText = title
        alert.informativeText = message
        let field = NSTextField(frame: NSRect(x: 0, y: 0, width: 280, height: 24))
        field.placeholderString = placeholder
        field.stringValue = value
        alert.accessoryView = field
        alert.addButton(withTitle: button)
        alert.addButton(withTitle: "취소")
        alert.window.initialFirstResponder = field
        guard alert.runModal() == .alertFirstButtonReturn else { return nil }
        let text = field.stringValue.trimmingCharacters(in: .whitespaces)
        return text.isEmpty ? nil : text
    }

    /// 단추 여럿 중 하나를 고른다. 마지막 단추가 「취소」면 Esc가 그것을 누른다. 고른 단추의 글을 돌려준다.
    static func choose(_ title: String, _ message: String, buttons: [String]) -> String {
        // 확인용: `-chooseAnswer <단추>`면 창을 띄우지 않고 그 단추를 고른다
        if let forced = UserDefaults.standard.string(forKey: "chooseAnswer") { print("CHOOSE \(title) \(message) → \(forced)"); return forced }
        let alert = NSAlert()
        alert.messageText = title
        alert.informativeText = message
        for b in buttons { alert.addButton(withTitle: b) }
        if buttons.last == "취소" { alert.buttons.last?.keyEquivalent = "\u{1b}" }
        let r = alert.runModal().rawValue - NSApplication.ModalResponse.alertFirstButtonReturn.rawValue
        return buttons.indices.contains(r) ? buttons[r] : ""
    }

    /// 폴더를 고른다(프로젝트 추가, 홈 레포)
    static func chooseFolder(_ prompt: String, _ message: String) -> String? {
        let panel = NSOpenPanel()
        panel.canChooseDirectories = true
        panel.canChooseFiles = false
        panel.allowsMultipleSelection = false
        panel.prompt = prompt
        panel.message = message
        return panel.runModal() == .OK ? panel.url?.path : nil
    }

    /// 에이전트가 일하는 곳을 바꾼다: 원격 호스트를 적거나 이 Mac으로 돌아간다
    static func chooseHost() {
        if remoteHost != nil, choose("이 Mac의 데몬으로 돌아갈까요?", "앱이 다시 열린다.", buttons: ["이 Mac으로", "취소"]) == "이 Mac으로" {
            relaunch(remote: nil); return
        }
        if let host = ask("원격 데몬에 연결", "SSH로 들어갈 수 있는 호스트의 이름을 적는다(키로 들어가는 호스트). 그 호스트의 데몬(기본 포트 6767)에 붙는다. 다른 포트면 호스트:포트로 적는다.", placeholder: "devbox 또는 devbox:6767") {
            relaunch(remote: host)
        }
    }

    static func tell(_ text: String) {
        let alert = NSAlert()
        alert.messageText = text
        alert.runModal()
    }
}

/// 앱 쪽 상태(데몬 밖): SSH 터널의 오류
@MainActor
@Observable
final class AppHealth {
    static let shared = AppHealth()
    var tunnelError: String?
}

private final class TunnelLog: @unchecked Sendable {
    private let lock = NSLock()
    private var buffer = ""
    func append(_ s: String) { lock.lock(); buffer = String((buffer + s).suffix(2000)); lock.unlock() }
    var text: String { lock.lock(); defer { lock.unlock() }; return buffer }
}
