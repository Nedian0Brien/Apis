import AppKit
import CryptoKit
import Foundation
import Observation
import Security

/// 앱 업데이트: GitHub Releases에 올린 `latest.json`을 읽고, 더 새 빌드가 있으면 받아 앱을 바꾼다.
/// - 피드 기본값은 `https://github.com/<repo>/releases/latest/download/latest.json`이다. `-updateFeed <URL>`(file:// 포함)로 바꾼다.
/// - 받은 앱은 지금 앱과 같은 팀(Developer ID)·같은 bundle id로 서명됐는지, 빌드 번호가 더 큰지 확인한 뒤에만 바꾼다.
///   ad-hoc으로 서명한 앱(개발 빌드)은 팀이 없어 업데이트를 찾지 않는다.
/// - 앱 안의 Node·데몬을 바꾸므로, 바꾸기 전에 이 앱의 데몬을 멈춘다. 일하던 티켓이 있으면 묻는 창에 그 수를 적는다.
/// - 받은 것은 `~/Library/Application Support/Apis/Updates`에 두고, 「나중에」를 고르면 다음 실행 때 다시 묻는다.
@MainActor
@Observable
final class Updater {
    static let shared = Updater()

    struct Release: Decodable, Equatable {
        let version: String
        let build: Int
        let url: String
        let sha256: String
        let notes: String?
    }

    enum State: Equatable {
        case idle, checking, downloading, ready(Release), failed(String)
    }

    private(set) var state: State = .idle {
        didSet { NSLog("UPDATE %@", String(describing: state)) }
    }
    /// 일하는 티켓 수(앱이 정한다)
    @ObservationIgnored var running: () -> Int = { 0 }
    @ObservationIgnored private var started = false
    @ObservationIgnored private var asked: Int?

    /// 릴리스를 올리는 레포(make-app.sh의 APIS_RELEASE_REPO와 같다)
    static let repo = "Nedian0Brien/Apis"
    static var feed: URL {
        UserDefaults.standard.string(forKey: "updateFeed").flatMap(URL.init(string:))
            ?? URL(string: "https://github.com/\(repo)/releases/latest/download/latest.json")!
    }

    static var build: Int { Int(Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "") ?? 0 }
    static var version: String { Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "?" }

    static var folder: URL {
        FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("Apis/Updates", isDirectory: true)
    }

    /// 이 앱을 서명한 팀(ad-hoc이면 nil)
    static let team: String? = {
        var me: SecCode?
        var stat: SecStaticCode?
        var info: CFDictionary?
        guard SecCodeCopySelf([], &me) == errSecSuccess, let me,
              SecCodeCopyStaticCode(me, [], &stat) == errSecSuccess, let stat,
              SecCodeCopySigningInformation(stat, SecCSFlags(rawValue: kSecCSSigningInformation), &info) == errSecSuccess
        else { return nil }
        return (info as? [String: Any])?[kSecCodeInfoTeamIdentifier as String] as? String
    }()

    /// 실행하자마자 한 번(조금 뒤), 그 뒤로 6시간마다 찾는다. `-updateCheck NO`면 찾지 않는다.
    func start() {
        guard !started else { return }
        started = true
        Self.cleanUp()
        guard Self.team != nil, UserDefaults.standard.object(forKey: "updateCheck") as? Bool ?? true else { return }
        Task {
            try? await Task.sleep(for: .seconds(UserDefaults.standard.object(forKey: "updateDelay") as? Double ?? 20))
            while true {
                await check(manual: false)
                try? await Task.sleep(for: .seconds(6 * 3600))
            }
        }
    }

    /// 새 빌드를 찾고, 있으면 받아서 설치할지 묻는다. `manual`이면 결과를 알린다(메뉴의 「업데이트 확인…」).
    func check(manual: Bool) async {
        if case .downloading = state { return }
        if case let .ready(r) = state { prompt(r, again: manual); return }
        guard Self.team != nil else {
            if manual { AppTools.tell("이 빌드는 개발용 서명이라 업데이트를 찾지 않습니다.") }
            return
        }
        state = .checking
        do {
            var req = URLRequest(url: Self.feed, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 20)
            req.setValue("Apis/\(Self.version)", forHTTPHeaderField: "User-Agent")
            let (data, res) = try await URLSession.shared.data(for: req)
            if let http = res as? HTTPURLResponse, http.statusCode != 200 { throw Fail("피드를 읽지 못했다(HTTP \(http.statusCode))") }
            let release = try JSONDecoder().decode(Release.self, from: data)
            guard release.build > Self.build else {
                state = .idle
                if manual { AppTools.tell("최신 버전입니다. (\(Self.version), 빌드 \(Self.build))") }
                return
            }
            state = .downloading
            _ = try await stage(release)
            state = .ready(release)
            prompt(release, again: manual)
        } catch {
            state = .failed(error.localizedDescription)
            if manual { AppTools.tell("업데이트를 확인하지 못했습니다. \(error.localizedDescription)") }
        }
    }

    /// 받은 앱의 자리. 이미 받아 확인한 것이 있으면 다시 받지 않는다
    private func stage(_ r: Release) async throws -> URL {
        let fm = FileManager.default
        let dir = Self.folder.appendingPathComponent(String(r.build), isDirectory: true)
        let app = dir.appendingPathComponent("Apis.app", isDirectory: true)
        if fm.fileExists(atPath: app.path), (try? Self.verify(app, build: r.build)) != nil { return app }
        try? fm.removeItem(at: dir)
        try fm.createDirectory(at: dir, withIntermediateDirectories: true)
        guard let url = URL(string: r.url) else { throw Fail("받을 주소가 잘못됐다") }
        let zip = dir.appendingPathComponent("Apis.zip")
        if url.isFileURL {
            try fm.copyItem(at: url, to: zip)
        } else {
            let (tmp, res) = try await URLSession.shared.download(from: url)
            if let http = res as? HTTPURLResponse, http.statusCode != 200 { throw Fail("앱을 받지 못했다(HTTP \(http.statusCode))") }
            try fm.moveItem(at: tmp, to: zip)
        }
        let sum = SHA256.hash(data: try Data(contentsOf: zip, options: .mappedIfSafe)).map { String(format: "%02x", $0) }.joined()
        guard sum == r.sha256.lowercased() else { throw Fail("받은 파일의 해시가 맞지 않는다") }
        try await Self.run("/usr/bin/ditto", ["-x", "-k", zip.path, dir.path])
        try? fm.removeItem(at: zip)
        try Self.verify(app, build: r.build)
        return app
    }

    /// 받은 앱이 지금 앱과 같은 팀·같은 bundle id로 서명됐고, 빌드 번호가 피드와 같은지
    static func verify(_ app: URL, build: Int) throws {
        guard let team, let id = Bundle.main.bundleIdentifier else { throw Fail("이 앱에 서명 팀이 없다") }
        var code: SecStaticCode?
        var req: SecRequirement?
        let text = "anchor apple generic and identifier \"\(id)\" and certificate leaf[subject.OU] = \"\(team)\""
        guard SecStaticCodeCreateWithPath(app as CFURL, [], &code) == errSecSuccess, let code,
              SecRequirementCreateWithString(text as CFString, [], &req) == errSecSuccess, let req
        else { throw Fail("받은 앱의 서명을 읽지 못했다") }
        let flags = SecCSFlags(rawValue: kSecCSCheckAllArchitectures | kSecCSStrictValidate | kSecCSCheckNestedCode)
        let status = SecStaticCodeCheckValidity(code, flags, req)
        guard status == errSecSuccess else { throw Fail("받은 앱의 서명이 맞지 않는다(\(status))") }
        let plist = NSDictionary(contentsOf: app.appendingPathComponent("Contents/Info.plist"))
        guard Int(plist?["CFBundleVersion"] as? String ?? "") == build else { throw Fail("받은 앱의 빌드 번호가 피드와 다르다") }
    }

    /// 설치할지 묻는다. 한 번 실행하는 동안 같은 빌드는 저절로 한 번만 묻는다.
    /// 저절로 찾았을 때는 다른 앱을 쓰는 중이면 끼어들지 않고, Apis가 앞으로 올 때 묻는다(창이 뜨기 전에도 기다린다)
    private func prompt(_ r: Release, again: Bool) {
        guard again || asked != r.build else { return }
        if !again, !(NSApp.isActive && NSApp.windows.contains(where: { $0.isVisible })) {
            Task {
                repeat { try? await Task.sleep(for: .seconds(1)) } while !(NSApp.isActive && NSApp.windows.contains(where: { $0.isVisible }))
                prompt(r, again: false)
            }
            return
        }
        NSLog("UPDATE ask %d", r.build)
        asked = r.build
        var message = "앱이 닫혔다가 새 버전으로 다시 열립니다."
        let n = running()
        if n > 0 { message += " 일하던 티켓 \(n)개는 멈춥니다." }
        if let notes = r.notes?.trimmingCharacters(in: .whitespacesAndNewlines), !notes.isEmpty { message += "\n\n" + notes }
        guard AppTools.choose("새 버전 \(r.version)(빌드 \(r.build))을 설치할까요?", message, buttons: ["지금 설치", "나중에"]) == "지금 설치" else { return }
        Task { await install(r) }
    }

    /// 데몬을 멈추고, 앱이 닫힌 뒤 번들을 바꾸고 다시 여는 작은 스크립트를 띄운 다음 앱을 닫는다
    func install(_ r: Release) async {
        let fm = FileManager.default
        let current = Bundle.main.bundleURL
        let parent = current.deletingLastPathComponent()
        let staged = Self.folder.appendingPathComponent("\(r.build)/Apis.app", isDirectory: true)
        guard fm.isWritableFile(atPath: parent.path) else {
            state = .failed("\(parent.path)에 쓸 수 없다")
            AppTools.tell("\(parent.path)에 쓸 수 없어 업데이트하지 못했습니다. 새 버전을 직접 설치하세요.")
            NSWorkspace.shared.open(URL(string: "https://github.com/\(Self.repo)/releases/latest")!)
            return
        }
        do { try Self.verify(staged, build: r.build) } catch {
            state = .failed(error.localizedDescription)
            AppTools.tell("업데이트하지 못했습니다. \(error.localizedDescription)")
            return
        }
        // 다른 곳의 데몬(-daemon, -ssh)에 붙어 있으면 데몬은 그대로 둔다
        if AppTools.remoteHost == nil, UserDefaults.standard.string(forKey: "daemon") == nil {
            await DaemonHost.shared.stop()
        }
        let old = parent.appendingPathComponent(".Apis-old-\(getpid()).app")
        let script = """
        while kill -0 "$1" 2>/dev/null; do sleep 0.2; done
        if mv "$2" "$4"; then
          if mv "$3" "$2" || ditto "$3" "$2"; then rm -rf "$4"; else rm -rf "$2"; mv "$4" "$2"; fi
        fi
        xattr -dr com.apple.quarantine "$2" 2>/dev/null
        open "$2"
        """
        let p = Process()
        p.executableURL = URL(fileURLWithPath: "/bin/sh")
        p.arguments = ["-c", script, "apis-update", String(getpid()), current.path, staged.path, old.path]
        p.standardOutput = FileHandle.nullDevice
        p.standardError = FileHandle.nullDevice
        do { try p.run() } catch {
            state = .failed(error.localizedDescription)
            AppTools.tell("업데이트하지 못했습니다. \(error.localizedDescription)")
            return
        }
        NSApp.terminate(nil)
    }

    /// 지금 빌드보다 오래된 받은 것을 지운다
    private static func cleanUp() {
        let fm = FileManager.default
        for name in (try? fm.contentsOfDirectory(atPath: folder.path)) ?? [] where (Int(name) ?? 0) <= build {
            try? fm.removeItem(at: folder.appendingPathComponent(name))
        }
    }

    private static func run(_ tool: String, _ args: [String]) async throws {
        try await withCheckedThrowingContinuation { (cont: CheckedContinuation<Void, Error>) in
            let p = Process()
            p.executableURL = URL(fileURLWithPath: tool)
            p.arguments = args
            p.standardOutput = FileHandle.nullDevice
            p.standardError = FileHandle.nullDevice
            p.terminationHandler = { proc in
                proc.terminationStatus == 0 ? cont.resume() : cont.resume(throwing: Fail("\(tool) 실패(\(proc.terminationStatus))"))
            }
            do { try p.run() } catch { cont.resume(throwing: error) }
        }
    }

    struct Fail: LocalizedError {
        let text: String
        init(_ text: String) { self.text = text }
        var errorDescription: String? { text }
    }
}
