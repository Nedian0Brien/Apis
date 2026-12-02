import ApisProtocol
import ApisSync
import Foundation

/// 확인용: `-parity <폴더>`. 코딩 도구 공백 메우기(coding-tool-parity)에서 더한 기능을 실제 데몬에서 차례로 해 본다.
/// 새 git 레포(`-paritycwd`, 기본 /tmp/apis-parity)를 만들어 쓰고, 만든 티켓은 끝에 지운다. 결과는 <폴더>/log.txt, 화면은 <폴더>/NN-*.png.
@MainActor
enum ParityCheck {
    static func run(_ m: ZoomModel) {
        let d = UserDefaults.standard
        guard let dir = d.string(forKey: "parity") else { return }
        let only = Set((d.string(forKey: "parityonly") ?? "").split(separator: ",").map(String.init))
        let live = m.live
        let store = live.store
        let cwd = d.string(forKey: "paritycwd") ?? "/tmp/apis-parity"
        let start = Date()
        var log: [String] = []
        var made: [String] = []
        var n = 0
        func note(_ s: String) {
            let line = String(format: "%6.1f ", Date().timeIntervalSince(start)) + s
            print(line); log.append(line)
            try? log.joined(separator: "\n").write(toFile: dir + "/log.txt", atomically: true, encoding: .utf8)
        }
        func shot(_ name: String) { n += 1; WindowShot.write(dir + String(format: "/%02d-", n) + name + ".png") }
        func sh(_ args: [String], in path: String = cwd) -> String {
            let p = Process(); p.executableURL = URL(fileURLWithPath: "/usr/bin/env"); p.currentDirectoryURL = URL(fileURLWithPath: path)
            p.arguments = args
            let pipe = Pipe(); p.standardOutput = pipe; p.standardError = pipe; try? p.run(); p.waitUntilExit()
            return String(data: pipe.fileHandleForReading.readDataToEndOfFile(), encoding: .utf8)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        }
        func wants(_ step: String) -> Bool { only.isEmpty || only.contains(step) }
        /// 그 티켓이 쉴 때까지 기다린다. 허가가 오면 기록하고 허락한다
        func work(_ id: String, limit: Double) async -> Int {
            let end = Date().addingTimeInterval(limit)
            var perms = 0
            try? await Task.sleep(for: .seconds(3))
            while Date() < end {
                if let p = store.permissions[id]?.first {
                    perms += 1
                    note("  허가 \(perms): \(p.kind) \(p.name)")
                    try? await store.answer(id, request: p, allow: true)
                    try? await Task.sleep(for: .seconds(1.5))
                    continue
                }
                let st = store.agents[id]?.snapshot.status
                if st == "idle" || st == "error" {
                    try? await Task.sleep(for: .seconds(1.5))
                    if store.agents[id]?.snapshot.status != "running", (store.permissions[id] ?? []).isEmpty { break }
                }
                try? await Task.sleep(for: .milliseconds(400))
            }
            return perms
        }
        /// 판 아래에서 새 티켓을 시키고 그 id를 돌려준다
        func give(_ text: String) async -> String? {
            let before = Set(store.tickets.map(\.id))
            m.snap(to: 0)
            try? await Task.sleep(for: .seconds(0.6))
            m.boardDock.text = text
            m.boardGive()
            let end = Date().addingTimeInterval(40)
            while Date() < end {
                if let t = store.tickets.first(where: { !before.contains($0.id) }) { made.append(t.id); return t.id }
                if let msg = m.liveMessage { note("  화면 오류: \(msg)"); }
                try? await Task.sleep(for: .milliseconds(300))
            }
            return nil
        }

        Task { @MainActor in
            try? FileManager.default.createDirectory(atPath: dir, withIntermediateDirectories: true)
            let end0 = Date().addingTimeInterval(15)
            while Date() < end0 { if case .connected = store.connection { break }; try? await Task.sleep(for: .milliseconds(200)) }
            await store.loadProviders()
            // 레포는 데몬을 띄운 사용자가 미리 만들어 둔다(tools: parity-prep.sh). 여기서는 있는지만 본다
            guard FileManager.default.fileExists(atPath: cwd + "/.git") else { note("FAIL 레포 없음: \(cwd)"); exit(0) }
            live.addProject(cwd)
            note("레포 \(cwd): " + sh(["git", "log", "--oneline", "-1"]))

            // 2단계: Codex 티켓이 고른 모델·권한·생각 깊이로 만들어지고, 연 티켓에서 바꾸면 그 티켓에 간다
            if wants("codex") {
                m.snap(to: 0)
                m.choose("provider", "Codex")
                note("Codex 고를 것: 모델 \(m.options("model").map(\.label)), 깊이 \(m.options("effort").map(\.label)), 권한 \(m.options("perm").map(\.label))")
                let wantModel = m.options("model").first { $0.label != m.setting("model") }?.label ?? m.setting("model")
                m.choose("model", wantModel)
                if let deep = m.options("effort").last?.label { m.choose("effort", deep) }
                m.choose("perm", "필요할 때 묻기")
                note("새 티켓 값: \(m.setting("provider")) · \(m.setting("model")) · \(m.setting("effort")) · \(m.setting("perm"))")
                if let id = await give("Create a file named codex-note.txt containing the single word hello. Do not commit.") {
                    m.select(ticket: id); m.snap(to: 1)
                    let perms = await work(id, limit: 240)
                    let s = store.agents[id]?.snapshot
                    note("Codex 티켓: provider \(s?.provider ?? "?") · model \(s?.model ?? "nil") · mode \(s?.currentModeId ?? "nil") · thinking \(s?.thinkingOptionId ?? "nil") · 허가 \(perms)회 · 파일 \(FileManager.default.fileExists(atPath: cwd + "/codex-note.txt") ? "있음" : "없음")")
                    note("연 티켓의 면: \(m.shown("provider")) · \(m.shown("model")) · \(m.shown("effort")) · \(m.shown("perm"))")
                    m.choose("perm", "묻지 않음")
                    try? await Task.sleep(for: .seconds(3))
                    note("권한을 「묻지 않음」으로 바꾼 뒤: mode \(store.agents[id]?.snapshot.currentModeId ?? "nil")")
                    shot("codex-ticket")
                } else { note("FAIL Codex 티켓을 만들지 못함") }
                m.snap(to: 0)
                m.choose("provider", "Claude Code")
                m.choose("model", "Sonnet 5.5"); m.choose("effort", "보통"); m.choose("perm", "고칠 때 묻지 않음")
            }

            await ParityCheck.more(m, cwd: cwd, wants: wants, note: note, shot: shot, sh: sh, work: work, give: give)

            // 정리: 만든 티켓을 지운다
            for id in made { await store.delete(id) }
            try? await Task.sleep(for: .seconds(1.5))
            note("정리: 만든 티켓 \(made.count)개 지움 → 남은 것 \(made.filter { store.agents[$0] != nil }.count)개")
            exit(0)
        }
    }
}
