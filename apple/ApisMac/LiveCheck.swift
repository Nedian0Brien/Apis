import AppKit

/// 확인용: 실제 데몬에 붙은 앱에서 받침과 판의 동작을 사람이 누르는 것과 같은 함수로 차례로 부른다.
/// `-daemon ws://127.0.0.1:6768/ws -livecheck <폴더> -livecwd <git 폴더>`. 단계마다 창을 PNG로 쓰고 로그를 남긴 뒤 끝낸다.
/// 실제 모델(Haiku)을 부른다. 포인터와 키보드는 쓰지 않는다.
@MainActor
enum LiveCheck {
    static func run(_ m: ZoomModel) {
        let d = UserDefaults.standard
        guard let dir = d.string(forKey: "livecheck") else { return }
        let live = m.live
        let cwd = d.string(forKey: "livecwd") ?? "/tmp/apis-git"
        var log: [String] = []
        func note(_ s: String) {
            let line = String(format: "%6.1f ", Date().timeIntervalSince(start)) + s
            print(line); log.append(line)
            try? log.joined(separator: "\n").write(toFile: dir + "/log.txt", atomically: true, encoding: .utf8)
        }
        var shotIndex = 0
        func shot(_ name: String) { shotIndex += 1; WindowShot.write(dir + String(format: "/%02d-", shotIndex) + name + ".png") }
        func status() -> String { live.store.agents[m.ticketID]?.snapshot.status ?? "-" }
        func wait(_ what: String, _ seconds: Double, _ cond: @escaping () -> Bool) async -> Bool {
            let end = Date().addingTimeInterval(seconds)
            while Date() < end {
                if cond() { note("ok  \(what)"); return true }
                try? await Task.sleep(for: .milliseconds(200))
            }
            note("FAIL \(what) (status \(status()), asking \(m.dock.asking?.question ?? "-"), working \(m.dock.working))")
            return false
        }
        let start = Date()

        Task { @MainActor in
            try? FileManager.default.createDirectory(atPath: dir, withIntermediateDirectories: true)
            _ = await wait("연결", 15) { if case .connected = live.store.connection { return true }; return false }
            m.settings["model"] = "Haiku 5.5"
            m.settings["perm"] = "매번 묻기"
            m.settings["effort"] = "낮음"
            live.addProject(cwd)
            m.snap(to: 0)
            try? await Task.sleep(for: .seconds(1))

            // 1. 판 아래의 마크에게 시켜 새 티켓
            let before = Set(live.store.tickets.map(\.id))
            m.boardDock.text = "Reply with exactly one word: ready"
            m.boardGive()
            _ = await wait("새 티켓이 생김", 30) { live.store.tickets.contains { !before.contains($0.id) } }
            guard let id = live.store.tickets.first(where: { !before.contains($0.id) })?.id else { return finish() }
            try? await Task.sleep(for: .seconds(1))
            shot("board-new")
            m.open(ticketNamed: m.ticket(id)?.title ?? "")
            m.select(ticket: id)
            _ = await wait("첫 턴이 끝남", 90) { live.store.agents[id]?.snapshot.status == "idle" && !(m.ticket.turns.last?.steps.isEmpty ?? true) }
            try? await Task.sleep(for: .seconds(1.5))
            shot("first-turn")

            // 2. 실행 허가: 허락
            m.dock.text = "Use the Bash tool to run exactly: touch apis-allow.txt . Then reply done."
            m.give()
            _ = await wait("허가 요청이 받침에 옴", 60) { m.dock.asking?.kind == "perm" }
            try? await Task.sleep(for: .seconds(1.5))
            shot("perm-ask")
            m.answerAsk("허락")
            _ = await wait("허락 뒤 턴이 끝남", 90) { status() == "idle" && m.dock.asking == nil }
            try? await Task.sleep(for: .seconds(1.5))
            shot("perm-allowed")

            // 3. 실행 허가: 받침에 글을 적어 거절
            m.dock.text = "Use the Bash tool to run exactly: touch apis-deny.txt . Then reply done."
            m.give()
            _ = await wait("두 번째 허가 요청", 60) { m.dock.asking?.kind == "perm" }
            try? await Task.sleep(for: .seconds(1.2))
            m.dock.text = "그 명령은 실행하지 마"
            m.give()
            _ = await wait("거절 뒤 턴이 끝남", 90) { status() == "idle" && m.dock.asking == nil }
            try? await Task.sleep(for: .seconds(1.5))
            shot("perm-denied")
            let denied = (live.store.timelines[id] ?? []).contains {
                if case .toolCall(let c) = $0.item, case .failed = c { return true }; return false
            }
            note(denied ? "ok  거절이 도구 실패로 남음" : "note 거절한 도구가 실패로 보이지 않음")

            // 4. 일하는 중: 덧붙이기(쌓기) → 지금 끼워 넣기 → 멈춤
            m.choose("perm", "묻지 않음")
            try? await Task.sleep(for: .seconds(1))
            m.dock.text = "Use the Bash tool to run exactly: sleep 20 . Then reply slept."
            m.give()
            _ = await wait("일하는 중", 30) { status() == "running" && m.dock.working }
            m.tapMark()
            m.dock.text = "Also mention the word apis in your reply."
            m.give()
            _ = await wait("받침 위에 쌓임", 5) { !m.dock.queue.isEmpty }
            try? await Task.sleep(for: .seconds(1))
            shot("queued")
            if let item = m.dock.queue.first { m.steer(item.id) }
            _ = await wait("끼워 넣은 말이 대화에 들어감", 30) {
                (live.store.timelines[id] ?? []).contains { if case .userMessage(let u) = $0.item { return u.text.contains("apis in your reply") }; return false }
            }
            try? await Task.sleep(for: .seconds(1))
            shot("steered")
            m.halt()
            _ = await wait("멈춤", 30) { status() != "running" }
            try? await Task.sleep(for: .seconds(1.5))
            shot("halted")

            // 5. 끝나면 쌓인 것이 다음 턴으로
            m.dock.text = "Use the Bash tool to run exactly: sleep 4 . Then reply first."
            m.give()
            _ = await wait("다시 일하는 중", 30) { status() == "running" }
            m.dock.text = "Reply with exactly: second"
            m.give()
            let turnsBefore = m.ticket.turns.count
            _ = await wait("쌓인 말이 다음 턴이 됨", 120) { m.ticket.turns.count >= turnsBefore + 1 && m.dock.queue.isEmpty && status() == "idle" }
            try? await Task.sleep(for: .seconds(1.5))
            m.snap(to: 2)
            try? await Task.sleep(for: .seconds(1))
            shot("queue-sent")
            m.snap(to: 0)
            try? await Task.sleep(for: .seconds(1.2))
            shot("board-end")
            note("턴 \(m.ticket.turns.count), 마지막 요청: \(m.ticket.turns.last?.request.prefix(40) ?? "")")
            try? await live.store.archive(id)
            finish()
        }

        func finish() {
            note("끝")
            exit(0)
        }
    }
}

/// 작업대 확인: 새 티켓이 파일을 고치면 종이가 올라오고, 사람이 적은 할 일이 다음 요청에 함께 가며,
/// 에이전트가 작업대 도구로 체크한다. `-daemon … -livebench <폴더> -livecwd <git 폴더>`
@MainActor
enum LiveBenchCheck {
    static func run(_ m: ZoomModel) {
        let d = UserDefaults.standard
        guard let dir = d.string(forKey: "livebench") else { return }
        let live = m.live
        let cwd = d.string(forKey: "livecwd") ?? "/tmp/apis-git"
        var log: [String] = []
        let start = Date()
        func note(_ s: String) {
            let line = String(format: "%6.1f ", Date().timeIntervalSince(start)) + s
            print(line); log.append(line)
            try? log.joined(separator: "\n").write(toFile: dir + "/log.txt", atomically: true, encoding: .utf8)
        }
        var n = 0
        func shot(_ name: String) { n += 1; WindowShot.write(dir + String(format: "/%02d-", n) + name + ".png") }
        func wait(_ what: String, _ seconds: Double, _ cond: @escaping () -> Bool) async -> Bool {
            let end = Date().addingTimeInterval(seconds)
            while Date() < end { if cond() { note("ok  \(what)"); return true }; try? await Task.sleep(for: .milliseconds(250)) }
            note("FAIL \(what)"); return false
        }
        func benchState() -> BenchState { m.bench.state(now: m.now, size: CGSize(width: 800, height: 600)) }

        Task { @MainActor in
            try? FileManager.default.createDirectory(atPath: dir, withIntermediateDirectories: true)
            _ = await wait("연결", 15) { if case .connected = live.store.connection { return true }; return false }
            m.settings["model"] = "Haiku 5.5"; m.settings["perm"] = "묻지 않음"; m.settings["effort"] = "낮음"
            live.addProject(cwd)
            m.rightShown = true; m.rightTab = "bench"
            let before = Set(live.store.tickets.map(\.id))
            m.snap(to: 0)
            try? await Task.sleep(for: .seconds(1))
            m.boardDock.text = "In app.py, change the greet function to return f\"hey, {name}\" using the Edit tool. Then reply done."
            m.boardGive()
            _ = await wait("새 티켓", 30) { live.store.tickets.contains { !before.contains($0.id) } }
            guard let id = live.store.tickets.first(where: { !before.contains($0.id) })?.id else { note("끝"); exit(0) }
            m.select(ticket: id)
            m.snap(to: 1)
            _ = await wait("고치고 끝남", 120) { live.store.agents[id]?.snapshot.status == "idle" && benchState().items.values.contains { $0.kind == .code } }
            try? await Task.sleep(for: .seconds(1.5))
            shot("paper")
            // 사람이 작업대에 할 일을 적는다(손으로 적는 것과 같은 편집)
            let turn = max(0, m.ticket.turns.count - 1)
            m.bench.edit(true) { s in
                var t = BenchItem(id: s.newId(), kind: .text, x: Bench.frameX + Double(turn) * Bench.frameW + Bench.sheetW + 60, y: Bench.frameY, turn: turn, made: "user")
                t.text = "README.md에 bench ok 한 줄 더하기"
                s.add(t)
            }
            try? await Task.sleep(for: .seconds(1))
            let pending = Bench.pending(benchState()).count
            note(pending > 0 ? "ok  전해질 줄 \(pending)개" : "FAIL 전해질 줄 없음")
            shot("pending")
            m.dock.text = "Do the to-do from the bench. When finished, call the bench_check tool with its id."
            m.give()
            _ = await wait("일하는 중", 30) { live.store.agents[id]?.snapshot.status == "running" }
            _ = await wait("끝남", 150) { live.store.agents[id]?.snapshot.status == "idle" }
            try? await Task.sleep(for: .seconds(2))
            let s = benchState()
            let sent = s.items.values.contains { $0.made == "user" && $0.sent != nil }
            note(sent ? "ok  할 일이 요청과 함께 전해진 것으로 표시됨" : "FAIL 전해진 표시 없음")
            let checked = s.items.values.contains { $0.made == "user" && $0.chk }
            note(checked ? "ok  에이전트가 작업대 도구로 체크함" : "note 체크 없음(에이전트가 도구를 쓰지 않음)")
            let key = LiveLink.benchKey(live.store.agents[id]!.snapshot)
            note("저장 파일: " + (FileManager.default.fileExists(atPath: LiveBench.userFile(key).path) ? "있음" : "없음")
                 + ", 도구 기록: " + ((try? String(contentsOf: LiveBench.eventsFile(key), encoding: .utf8)) ?? "없음").trimmingCharacters(in: .whitespacesAndNewlines))
            m.snap(to: 2)
            try? await Task.sleep(for: .seconds(1.5))
            shot("after")
            note("끝")
            exit(0)
        }
    }
}

/// 사이드 채팅 확인: 지금 티켓의 곁의 마크에게 묻고 답을 받는다. `-daemon … -sidecheck <폴더> -shotticket <제목 일부>`
@MainActor
enum SideChatCheck {
    static func run(_ m: ZoomModel) {
        let d = UserDefaults.standard
        guard let dir = d.string(forKey: "sidecheck") else { return }
        let live = m.live
        Task { @MainActor in
            try? FileManager.default.createDirectory(atPath: dir, withIntermediateDirectories: true)
            var log: [String] = []
            func note(_ s: String) { print(s); log.append(s); try? log.joined(separator: "\n").write(toFile: dir + "/log.txt", atomically: true, encoding: .utf8) }
            let end0 = Date().addingTimeInterval(15)
            while Date() < end0, live.store.tickets.isEmpty { try? await Task.sleep(for: .milliseconds(200)) }
            if let name = d.string(forKey: "shotticket"), let t = m.tickets.first(where: { $0.title.contains(name) }) { m.select(ticket: t.id) }
            m.snap(to: 1)
            m.rightShown = true; m.rightTab = "chat"
            try? await Task.sleep(for: .seconds(1))
            live.side.draft = "What does the greet function in app.py return now? Answer in one short sentence. Do not edit files."
            live.side.send()
            let end = Date().addingTimeInterval(120)
            try? await Task.sleep(for: .seconds(3))
            while Date() < end {
                if let id = live.side.sideId, live.store.agents[id]?.snapshot.status == "idle", live.side.turns.last?.answer != nil { break }
                try? await Task.sleep(for: .milliseconds(300))
            }
            note("곁의 에이전트: \(live.side.sideId ?? "없음"), 턴 \(live.side.turns.count), 답: \(live.side.turns.last?.answer ?? "-")")
            note("티켓 목록에 곁의 에이전트가 보이지 않음: \(!live.store.tickets.contains { $0.id == live.side.sideId })")
            try? await Task.sleep(for: .seconds(1))
            WindowShot.write(dir + "/side.png")
            exit(0)
        }
    }
}

/// 홈 레포 흐름 확인: 새 티켓 화면에서 시키면 레포를 찾는 단계 없이 홈 레포의 티켓이 생기고 곧바로 그 대화로 들어간다. `-daemon … -seekcheck <폴더>`
@MainActor
enum SeekCheck {
    static func run(_ m: ZoomModel) {
        let d = UserDefaults.standard
        guard let dir = d.string(forKey: "seekcheck") else { return }
        let live = m.live
        Task { @MainActor in
            try? FileManager.default.createDirectory(atPath: dir, withIntermediateDirectories: true)
            var log: [String] = []
            func note(_ s: String) { print(s); log.append(s); try? log.joined(separator: "\n").write(toFile: dir + "/log.txt", atomically: true, encoding: .utf8) }
            let end0 = Date().addingTimeInterval(15)
            while Date() < end0 { if case .connected = live.store.connection { break }; try? await Task.sleep(for: .milliseconds(200)) }
            m.settings["model"] = "Haiku 5.5"; m.settings["perm"] = "매번 묻기"
            m.newTicket()
            // 기존 티켓 목록이 다 들어올 때까지 기다린다(늦게 들어온 옛 티켓을 새 티켓으로 잘못 보지 않게)
            try? await Task.sleep(for: .seconds(3))
            let before = Set(live.store.tickets.map(\.id))
            m.boardDock.text = d.string(forKey: "seektext") ?? "Apis 레포의 apple/README.md 첫 줄을 그대로 답해 줘. 파일은 고치지 않는다."
            let sent = Date()
            m.boardGive()
            let end = Date().addingTimeInterval(20)
            while Date() < end, !live.store.tickets.contains(where: { !before.contains($0.id) }) { try? await Task.sleep(for: .milliseconds(50)) }
            guard let t = live.store.tickets.first(where: { !before.contains($0.id) }) else { note("FAIL 티켓이 생기지 않음"); exit(0) }
            note(String(format: "티켓 생김 %.2f초, 폴더: %@", Date().timeIntervalSince(sent), t.snapshot.cwd))
            let end1 = Date().addingTimeInterval(5)
            while Date() < end1, m.zoom < 0.999 { try? await Task.sleep(for: .milliseconds(50)) }
            note(String(format: "대화 진입 %.2f초, 확대 %.2f, 보는 티켓이 새 티켓: %@", Date().timeIntervalSince(sent), m.zoom, m.ticketID == t.id ? "예" : "아니오"))
            WindowShot.write(dir + "/1-entered.png")
            let end2 = Date().addingTimeInterval(90)
            while Date() < end2, live.store.agents[t.id]?.snapshot.status != "idle" { try? await Task.sleep(for: .milliseconds(500)) }
            try? await Task.sleep(for: .seconds(1.5))
            WindowShot.write(dir + "/2-answered.png")
            try? await Task.sleep(for: .seconds(4))
            WindowShot.write(dir + "/3-settled.png")
            exit(0)
        }
    }
}

/// 실사용 시나리오: 기능·테스트·커밋을 시키고, 이어서 고친 것을 변경 탭에서 커밋한다. `-daemon … -dogfood <폴더> -livecwd <git 폴더>`
@MainActor
enum DogfoodCheck {
    static func run(_ m: ZoomModel) {
        let d = UserDefaults.standard
        guard let dir = d.string(forKey: "dogfood") else { return }
        let live = m.live
        let cwd = d.string(forKey: "livecwd") ?? "/tmp/apis-dogfood"
        let start = Date()
        var log: [String] = []
        func note(_ s: String) {
            let line = String(format: "%6.1f ", Date().timeIntervalSince(start)) + s
            print(line); log.append(line)
            try? log.joined(separator: "\n").write(toFile: dir + "/log.txt", atomically: true, encoding: .utf8)
        }
        var n = 0
        func shot(_ name: String) { n += 1; WindowShot.write(dir + String(format: "/%02d-", n) + name + ".png") }
        func cpu() -> String {
            let p = Process(); p.executableURL = URL(fileURLWithPath: "/bin/ps")
            p.arguments = ["-o", "%cpu=", "-p", String(ProcessInfo.processInfo.processIdentifier)]
            let pipe = Pipe(); p.standardOutput = pipe; try? p.run(); p.waitUntilExit()
            return String(data: pipe.fileHandleForReading.readDataToEndOfFile(), encoding: .utf8)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? "?"
        }
        func git(_ args: [String]) -> String {
            let p = Process(); p.executableURL = URL(fileURLWithPath: "/usr/bin/git"); p.currentDirectoryURL = URL(fileURLWithPath: cwd)
            p.arguments = args
            let pipe = Pipe(); p.standardOutput = pipe; p.standardError = pipe; try? p.run(); p.waitUntilExit()
            return String(data: pipe.fileHandleForReading.readDataToEndOfFile(), encoding: .utf8)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        }
        /// 그 티켓이 쉴 때까지 기다리며, 허가가 오면 허락하고, 20초마다 찍는다
        func work(_ id: String, label: String, limit: Double) async {
            let end = Date().addingTimeInterval(limit)
            var lastShot = Date()
            var perms = 0
            try? await Task.sleep(for: .seconds(3))
            while Date() < end {
                let st = live.store.agents[id]?.snapshot.status
                if let ask = m.dock.asking, ask.kind == "perm" {
                    perms += 1
                    note("허가 \(perms): \(ask.code)")
                    try? await Task.sleep(for: .seconds(1))
                    m.answerAsk("허락")
                    try? await Task.sleep(for: .seconds(2))
                    continue
                }
                if st == "idle" && (live.store.permissions[id] ?? []).isEmpty {
                    // 허가를 막 답한 뒤에는 잠깐 쉬는 것으로 보일 수 있다: 한 번 더 본다
                    try? await Task.sleep(for: .seconds(2))
                    if live.store.agents[id]?.snapshot.status == "idle", (live.store.permissions[id] ?? []).isEmpty { break }
                    continue
                }
                if Date().timeIntervalSince(lastShot) > 20 { lastShot = Date(); note("일하는 중 · 앱 CPU \(cpu())%"); shot(label + "-working") }
                try? await Task.sleep(for: .milliseconds(500))
            }
            note("\(label) 끝: 상태 \(live.store.agents[id]?.snapshot.status ?? "?"), 허가 \(perms)회")
        }

        Task { @MainActor in
            try? FileManager.default.createDirectory(atPath: dir, withIntermediateDirectories: true)
            let end0 = Date().addingTimeInterval(15)
            while Date() < end0 { if case .connected = live.store.connection { break }; try? await Task.sleep(for: .milliseconds(200)) }
            m.settings["model"] = "Sonnet 5.5"; m.settings["perm"] = "고칠 때 묻지 않음"; m.settings["effort"] = "보통"
            live.addProject(cwd)
            m.snap(to: 0)
            try? await Task.sleep(for: .seconds(1))
            let before = Set(live.store.tickets.map(\.id))
            m.boardDock.text = """
            Add an optional `dueDate` (ISO date string) parameter to `add()` in src/todo.js, and a new `overdue(list, today)` function that returns pending items whose dueDate is before `today`. \
            Add tests for both in test/todo.test.js, run `npm test`, and when all tests pass, commit with the message "feat: due dates". Keep the change small.
            """
            m.boardGive()
            let endc = Date().addingTimeInterval(30)
            while Date() < endc, !live.store.tickets.contains(where: { !before.contains($0.id) }) { try? await Task.sleep(for: .milliseconds(300)) }
            guard let id = live.store.tickets.first(where: { !before.contains($0.id) })?.id else { note("FAIL 티켓 없음"); exit(0) }
            m.select(ticket: id)
            m.snap(to: 1)
            m.rightShown = true; m.rightTab = "bench"
            note("티켓 \(id.prefix(8)) 만듦")
            await work(id, label: "1차", limit: 480)
            let t1 = m.ticket.turns.last
            note("턴 \(m.ticket.turns.count), 도구 \(t1?.tools.count ?? 0)개(\(t1?.kinds.map(\.rawValue).joined(separator: ",") ?? "")), 실패 도구 \(t1?.tools.filter { !$0.ok }.count ?? 0), 걸린 시간 \(t1?.time ?? "-"), 토큰 \(t1?.tokens ?? "-")")
            note("git log: " + git(["log", "--oneline", "-3"]).replacingOccurrences(of: "\n", with: " | "))
            note("npm test: " + (git(["status", "--short"]).isEmpty ? "작업 트리 깨끗" : "작업 트리: " + git(["status", "--short"]).replacingOccurrences(of: "\n", with: " ")))
            if let msg = m.liveMessage { note("화면 오류: \(msg)") }
            try? await Task.sleep(for: .seconds(1.5))
            shot("1-done-chat")
            m.snap(to: 3)
            try? await Task.sleep(for: .seconds(1.2))
            shot("1-done-full")
            m.snap(to: 1)
            try? await Task.sleep(for: .seconds(1.2))
            shot("1-done-bench")

            // 2차: README를 고치게 하고, 변경 탭의 커밋 단추로 커밋한다
            m.dock.text = "README.md에 사용법 예시 두 줄(add와 overdue)을 더해 줘. 커밋은 하지 않는다."
            m.give()
            await work(id, label: "2차", limit: 240)
            m.rightTab = "changes"
            try? await Task.sleep(for: .seconds(2.5))
            note("변경 탭 파일: \(live.panes.files.map { "\($0.path) +\($0.added) −\($0.removed)" })")
            shot("2-changes")
            live.panes.message = "docs: 사용법 예시"
            await live.panes.commit()
            note("변경 탭 커밋: \(live.panes.note ?? "-") · git log: " + git(["log", "--oneline", "-1"]))
            try? await Task.sleep(for: .seconds(1.5))
            shot("2-committed")
            m.snap(to: 0)
            try? await Task.sleep(for: .seconds(1.5))
            shot("3-board")

            // 3차: 같은 레포에서 한 티켓이 일하는 동안 새 티켓을 시키면 그 티켓은 워크트리에서 일한다
            let before2 = Set(live.store.tickets.map(\.id))
            m.boardDock.text = "Run `sleep 20` in the terminal, then reply: slept."
            m.boardGive()
            var busyId: String?
            for _ in 0..<60 { busyId = live.store.tickets.first { !before2.contains($0.id) }?.id; if busyId != nil { break }; try? await Task.sleep(for: .milliseconds(300)) }
            try? await Task.sleep(for: .seconds(3))
            // 그림 한 장을 판 아래 받침에 붙여 함께 보낸다
            let img = NSImage(size: NSSize(width: 120, height: 80), flipped: false) { r in NSColor.systemTeal.setFill(); r.fill(); return true }
            m.attachImage(img, name: "teal.png")
            m.boardDock.text = "Add one line 'Concurrent edit.' to the end of README.md and commit it with message 'docs: concurrent'. Also tell me the main color of the attached image in one word."
            try? await Task.sleep(for: .seconds(0.8))
            shot("4-board-image")
            let before3 = Set(live.store.tickets.map(\.id))
            m.boardGive()
            var wtId: String?
            for _ in 0..<100 { wtId = live.store.tickets.first { !before3.contains($0.id) }?.id; if wtId != nil { break }; try? await Task.sleep(for: .milliseconds(300)) }
            if let wtId {
                let a = live.store.agents[wtId]
                note("동시 티켓: cwd \(a?.snapshot.cwd ?? "-") · 줄 \(a?.project?.projectName ?? "-") · 브랜치 \(a?.project?.checkout["currentBranch"]?.stringValue ?? "-")")
                m.select(ticket: wtId); m.snap(to: 1)
                await work(wtId, label: "3차", limit: 240)
                let ans = (live.store.timelines[wtId] ?? []).reversed().compactMap { e -> String? in if case .assistantMessage(let t) = e.item { return t.text } else { return nil } }.first ?? ""
                note("3차 답: " + TimelineMapper.firstLine(ans, limit: 120))
                note("레포 main의 git log: " + git(["log", "--oneline", "-1"]) + " · 워크트리 브랜치: " + git(["log", "--oneline", "-1", a?.project?.checkout["currentBranch"]?.stringValue ?? "HEAD"]))
                shot("5-worktree-chat")
                // 끝맺기: 마크가 받침에서 「main에 합칠까요?」를 묻는다 → 합치기 → 워크트리 폴더와 브랜치가 없어진다
                let wtCwd = a?.snapshot.cwd ?? "", wtBranch = a?.project?.checkout["currentBranch"]?.stringValue ?? ""
                let end = Date().addingTimeInterval(20)
                while Date() < end, m.dock.asking?.kind != "merge" { try? await Task.sleep(for: .milliseconds(300)) }
                if let ask = m.dock.asking, ask.kind == "merge" {
                    try? await Task.sleep(for: .seconds(1.2))
                    note("끝맺기 물음: \(ask.question) · \(ask.place) · \(ask.code)")
                    shot("5b-merge-ask")
                    // 나중에 → 같은 커밋에서는 다시 묻지 않는다 → 보관하면 한 번 더 묻는다(합치고 정리)
                    m.answerAsk("나중에")
                    try? await Task.sleep(for: .seconds(2))
                    live.offerMerge(wtId)
                    try? await Task.sleep(for: .seconds(3))
                    note("나중에 뒤 다시 묻나: " + (m.dock.asking?.kind == "merge" ? "FAIL 다시 물음" : "묻지 않음"))
                    UserDefaults.standard.set("합치고 정리", forKey: "chooseAnswer")
                    live.archiveTicket(wtId)
                    let gone = Date().addingTimeInterval(60)
                    while Date() < gone, FileManager.default.fileExists(atPath: wtCwd) { try? await Task.sleep(for: .milliseconds(500)) }
                    // 브랜치는 워크트리를 치우고 티켓을 보관한 뒤에 지운다
                    let branchGone = Date().addingTimeInterval(20)
                    while Date() < branchGone, !git(["branch", "--list", wtBranch]).isEmpty { try? await Task.sleep(for: .milliseconds(500)) }
                    try? await Task.sleep(for: .seconds(1))
                    UserDefaults.standard.removeObject(forKey: "chooseAnswer")
                    note("보관 → 합치고 정리 뒤 레포 main: " + git(["log", "--oneline", "-2", "main"]).replacingOccurrences(of: "\n", with: " | ")
                         + " · 워크트리 폴더 " + (FileManager.default.fileExists(atPath: wtCwd) ? "남음" : "없음")
                         + " · 브랜치 " + (git(["branch", "--list", wtBranch]).isEmpty ? "없음" : "남음")
                         + " · 티켓 " + (live.store.agents[wtId]?.snapshot.archivedAt != nil ? "보관됨" : "보관 안 됨"))
                    shot("5c-merged")
                } else { note("FAIL 합치기 물음이 오지 않음") }
            } else { note("FAIL 동시 티켓 없음") }
            if let busyId { m.select(ticket: busyId); m.snap(to: 1); await work(busyId, label: "sleep 티켓", limit: 120) }

            // 찾기 창
            m.snap(to: 0)
            try? await Task.sleep(for: .seconds(1))
            m.openFinder()
            let finderStart = Date()
            while m.finderSessionsLoading, Date().timeIntervalSince(finderStart) < 40 { try? await Task.sleep(for: .seconds(0.3)) }
            note(String(format: "찾기: 세션 %d개 (%.1f초)", m.finderSessions.count, Date().timeIntervalSince(finderStart))
                 + (m.finderSessionsError.map { " · 오류 " + $0 } ?? ""))
            shot("6-finder")
            m.finderQuery = "concurrent"; m.searchConversations()
            let searchStart = Date()
            try? await Task.sleep(for: .seconds(0.4))
            while m.finderSearching, Date().timeIntervalSince(searchStart) < 20 { try? await Task.sleep(for: .seconds(0.2)) }
            note("찾기 「concurrent」: 대화에 든 티켓 \(m.finderMatches.count)개")
            shot("7-finder-query")
            m.finderOpen = false
            // 쉬는 동안의 CPU: 찍기가 끝난 뒤 5초 동안 쓴 CPU 시간으로 잰다(ps의 %cpu는 앞의 찍기까지 섞인다)
            try? await Task.sleep(for: .seconds(3))
            let c0 = Perf.cpuTime(); try? await Task.sleep(for: .seconds(5))
            note(String(format: "끝 · 앱 CPU(쉬는 동안) %.1f%%", (Perf.cpuTime() - c0) / 5 * 100))
            exit(0)
        }
    }
}
