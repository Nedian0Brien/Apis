import AppKit

/// 확인용: 실제 데몬에 붙은 앱에서 받침과 판의 동작을 사람이 누르는 것과 같은 함수로 차례로 부른다.
/// `-daemon ws://127.0.0.1:6768/ws -livecheck <폴더> -livecwd <git 폴더>`. 단계마다 창을 PNG로 쓰고 로그를 남긴 뒤 끝낸다.
/// 실제 모델(Haiku)을 부른다. 포인터와 키보드는 쓰지 않는다.
@MainActor
enum LiveCheck {
    static func run(_ m: ZoomModel) {
        let d = UserDefaults.standard
        guard let dir = d.string(forKey: "livecheck"), let live = m.live else { return }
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
