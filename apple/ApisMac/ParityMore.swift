import ApisProtocol
import ApisSync
import Foundation

/// ParityCheck의 나머지 단계(대화, git, 예약 등)
extension ParityCheck {
    static func more(_ m: ZoomModel, cwd: String, wants: (String) -> Bool, note: (String) -> Void, shot: (String) -> Void,
                     sh: ([String], String) -> String, work: (String, Double) async -> Int, give: (String) async -> String?) async {
        let live = m.live
        let store = live.store
        func pause(_ s: Double) async { try? await Task.sleep(for: .seconds(s)) }
        /// 어시스턴트 답을 이어 붙인 글
        func answers(_ entries: [TimelineEntry]) -> String {
            entries.compactMap { if case .assistantMessage(let a) = $0.item { return a.text }; return nil }.joined(separator: "\n")
        }
        func users(_ id: String) -> [TimelineItemUserMessage] {
            (store.timelines[id] ?? []).compactMap { if case .userMessage(let u) = $0.item { return u }; return nil }
        }
        /// 대화에서 이어 시키고 끝날 때까지 기다린다
        func say(_ text: String, to id: String, files: [String] = [], limit: Double = 240) async {
            live.send(text, to: id, files: files)
            _ = await work(id, limit)
        }
        var main: String?
        /// 이름을 콕 집어 부른 단계만(모두 돌릴 때는 빠진다)
        func only(_ step: String) -> Bool { (UserDefaults.standard.string(forKey: "parityonly") ?? "").split(separator: ",").contains { $0 == step } }

        // 3a: 글자 단위 스트리밍. 긴 답(코드 블록·표)을 받는 동안 다시 받지 않고 붙인 조각 수와, 끝난 뒤 새로 받은 것과의 일치
        if wants("stream") {
            m.snap(to: 0)
            m.choose("provider", "Claude Code"); m.choose("model", "Sonnet 5.5")
            let prompt = "Do not use any tools. Reply with: a short paragraph about binary search, a Swift code block implementing it (about 25 lines), and a markdown table with 4 rows comparing linear and binary search (columns: aspect, linear, binary)."
            if let id = await give(prompt) {
                main = id
                m.select(ticket: id); m.snap(to: 1)
                let applied0 = store.streamApplied, fetch0 = store.fetchCount
                var mid = false
                let end = Date().addingTimeInterval(180)
                await pause(3)
                while Date() < end {
                    let st = store.agents[id]?.snapshot.status
                    if !mid, st == "running", answers(store.timelines[id] ?? []).count > 300 { shot("stream-mid"); mid = true }
                    if st == "idle" || st == "error" { await pause(2); if store.agents[id]?.snapshot.status != "running" { break } }
                    await pause(0.3)
                }
                let localText = answers(store.timelines[id] ?? [])
                let fresh = try? await store.conn.request({ rid in
                    FetchAgentTimelineRequestMessage(wholeTurns: true, agentId: id, requestId: rid, direction: "tail", limit: 400, projection: "projected")
                }, as: FetchAgentTimelineResponseMessage.self)
                let freshText = answers(fresh?.payload.entries ?? [])
                note("스트리밍: 붙인 조각 \(store.streamApplied - applied0)개 · 다시 받기 \(store.fetchCount - fetch0)번 · 답 \(localText.count)자 · 새로 받은 것과 \(localText == freshText ? "같음" : "다름(\(freshText.count)자)") · 중간 캡처 \(mid ? "있음" : "없음")")
                shot("stream-done")
            } else { note("FAIL 스트리밍 티켓을 만들지 못함") }
        }

        // 3a: 대화 줄임(/compact)이 타임라인에 한 줄로 보인다
        if wants("compact"), let id = main {
            await say("/compact", to: id, limit: 180)
            let has = (store.timelines[id] ?? []).contains { if case .compaction = $0.item { return true }; return false }
            note("대화 줄임: 타임라인에 \(has ? "있음" : "없음") · 면의 단계 \(m.ticket.turns.last.map { "\($0.id)" } ?? "-")")
            shot("compact")
        }

        // 3b: @파일 목록(데몬의 경로 제안)과 고르기
        if wants("mention"), let id = main {
            m.select(ticket: id); m.snap(to: 1)
            m.dock.text = "look at @READ"
            m.updateMention()
            await pause(1.5)
            note("@ 목록: \(m.mention?.results.prefix(5).joined(separator: ", ") ?? "없음")")
            shot("mention")
            if m.mention?.results.isEmpty == false { m.pickMention(0) }
            note("고른 뒤 입력: \(m.dock.text)")
            m.dock.text = ""
            m.mention = nil
        }

        // 3b: 파일 첨부(업로드 → 에이전트가 읽음)
        if wants("attach"), let id = main {
            let path = NSTemporaryDirectory() + "apis-parity-note.txt"
            try? "the secret word is periwinkle".write(toFile: path, atomically: true, encoding: .utf8)
            m.select(ticket: id); m.snap(to: 1)
            m.attachFile(URL(fileURLWithPath: path))
            await pause(0.5)
            note("붙인 파일 칩: \(m.dock.files)")
            shot("attach-chip")
            let files = m.dock.files
            m.dock.files = []
            await say("What is the secret word in the attached file? Reply with the word only.", to: id, files: files)
            let last = answers(store.timelines[id] ?? []).split(separator: "\n").last.map(String.init) ?? ""
            note("첨부 답: \(last.prefix(80)) → \(last.lowercased().contains("periwinkle") ? "읽음" : "FAIL 못 읽음")")
        }

        // 3c: 되감기(대화). 두 번째 요청 앞으로 되감으면 그 요청부터 사라진다
        if wants("rewind"), let id = main {
            let caps = store.agents[id]?.snapshot.capabilities
            let before = users(id)
            note("되감기 가능: 대화 \(caps?.supportsRewindConversation ?? false) · 파일 \(caps?.supportsRewindFiles ?? false) · 둘 다 \(caps?.supportsRewindBoth ?? false) · 요청 \(before.count)개")
            if before.count >= 2, let mid = before[1].messageId, caps?.supportsRewindConversation == true {
                do {
                    try await store.rewind(id, messageId: mid, mode: "conversation")
                    await pause(3)
                    note("되감은 뒤 요청 \(users(id).count)개(앞 \(before.count)개)")
                    shot("rewind")
                } catch { note("FAIL 되감기: \(error.localizedDescription)") }
            }
            // 이어받기: 대화를 첨부로 받는다
            let fork = try? await store.forkContext(id)
            note("이어받기 첨부: \(fork == nil ? "FAIL 없음" : "받음")")
        }

        // 4: 새 브랜치, 고른 파일만 커밋, 브랜치 되돌리기
        if wants("git") {
            if let id = main ?? store.tickets.first(where: { store.agents[$0.id]?.snapshot.cwd == cwd })?.id { m.select(ticket: id); m.snap(to: 1) }
            let panes = live.panes
            panes.use(cwd: cwd)
            let start = sh(["git", "branch", "--show-current"], cwd)
            try? "x\n".write(toFile: cwd + "/parity-x.txt", atomically: true, encoding: .utf8)
            try? "y\n".write(toFile: cwd + "/parity-y.txt", atomically: true, encoding: .utf8)
            await panes.loadDiff(); await panes.loadBranches()
            note("변경 \(panes.files.map(\.path)) · 브랜치 \(panes.branches.prefix(4))")
            await panes.newBranch("parity-branch")
            note("새 브랜치 뒤: \(sh(["git", "branch", "--show-current"], cwd)) · \(panes.note ?? "")")
            panes.excluded = ["parity-y.txt"]
            panes.message = "parity: x only"
            m.rightTab = "changes"
            await pause(1)
            shot("changes-picked")
            await panes.commitPicked()
            note("고른 파일 커밋: \(sh(["git", "log", "-1", "--name-only", "--format=%s"], cwd).replacingOccurrences(of: "\n", with: " | ")) · 남은 것 \(sh(["git", "status", "--short"], cwd).replacingOccurrences(of: "\n", with: ", "))")
            // 데몬은 커밋하지 않은 변경이 있으면 브랜치를 바꾸지 않는다: 그 안내를 확인한 뒤 치우고 바꾼다
            await panes.switchBranch(start)
            note("변경이 남은 채 바꾸기: \(panes.note ?? "")")
            try? FileManager.default.removeItem(atPath: cwd + "/parity-y.txt")
            await pause(3) // 데몬의 git 상태는 파일 감시로 늦게 갱신된다
            await panes.switchBranch(start)
            note("되돌린 브랜치: \(sh(["git", "branch", "--show-current"], cwd)) · \(panes.note ?? "") · 브랜치 목록 \(panes.branches.prefix(4))")
            m.rightTab = "bench"
        }

        // 5: 예약 작업 만들기·멈춤·다시·지우기
        if wants("schedule") {
            let data = live.schedules
            await data.load()
            let before = data.items.count
            let q = ScheduleCreateRequest(requestId: "", prompt: "Say hello in one word.", name: "parity 인사",
                                          cadence: ScheduleData.presets[0].1,
                                          target: .newAgent(.init(config: .init(provider: "claude", cwd: cwd, title: "parity 인사"))))
            let ok = await data.create(q)
            let made = data.items.first { $0.name == "parity 인사" }
            note("예약 만들기: \(ok ? "됨" : "FAIL \(data.error ?? "")") · \(before) → \(data.items.count)개 · 다음 \(made?.nextRunAt ?? "-")")
            m.schedulesOpen = true
            await pause(1)
            shot("schedules")
            if let s = made {
                // 지금 한 번: 예약이 새 티켓을 만든다
                let before = Set(store.tickets.map(\.id))
                await data.act(s.id, "run")
                let end = Date().addingTimeInterval(40)
                var ran: String?
                while Date() < end, ran == nil {
                    ran = store.tickets.first { !before.contains($0.id) && ($0.snapshot.title ?? "").hasPrefix("parity 인사") }?.id
                    await pause(0.5)
                }
                note("지금 한 번: \(ran == nil ? "FAIL 티켓 없음 \(data.error ?? "")" : "새 티켓 생김(\(store.agents[ran!]?.snapshot.cwd ?? "-"))")")
                await data.act(s.id, "pause"); await data.load()
                note("멈춤 뒤 상태: \(data.items.first { $0.id == s.id }?.status ?? "-") \(data.error ?? "")")
                await data.act(s.id, "resume"); await data.load()
                note("다시 뒤 상태: \(data.items.first { $0.id == s.id }?.status ?? "-") \(data.error ?? "")")
                await data.act(s.id, "delete"); await data.load()
                note("지운 뒤: \(data.items.contains { $0.id == s.id } ? "FAIL 남음" : "없음")")
            }
            m.schedulesOpen = false
            // 예약이 만든 티켓(앞선 시험에서 남은 것 포함)을 치운다
            let stray = store.tickets.filter { ($0.snapshot.title ?? "").hasPrefix("parity 인사") }.map(\.id)
            for id in stray { try? await store.deleteTicket(id) }
            note("예약이 만든 티켓 \(stray.count)개 치움")
        }

        // 5: 오른쪽 칸 「+」 새 탭
        if wants("launcher") {
            if let id = main { m.select(ticket: id) }
            m.snap(to: 1)
            m.splitPane(m.focusedPaneGroup.id, axis: .h, moving: nil)
            await pause(1)
            shot("launcher")
            m.closeGroup(m.focusedGroup)
        }

        // 정리: 시험 레포(/tmp/apis-parity, /tmp/apis-dogfood)에서 만든 티켓만. cleanup-list는 보기만 한다
        if only("cleanup-list") || only("cleanup") {
            let tests = ["/tmp/apis-parity", "/private/tmp/apis-parity", "/tmp/apis-dogfood", "/private/tmp/apis-dogfood"]
            let picked = store.tickets.filter { t in
                let cwd = t.snapshot.cwd
                return tests.contains { cwd == $0 || cwd.hasPrefix($0 + "/") } || ["apis-parity", "apis-dogfood"].contains(t.project?.projectName ?? "")
            }
            for t in picked { note("  시험 티켓: \(t.project?.projectName ?? "-") · \(t.snapshot.title ?? "-") · \(t.snapshot.cwd)") }
            note("시험 티켓 \(picked.count)개 / 전체 \(store.tickets.count)개")
            if only("cleanup") {
                for t in picked { try? await store.deleteTicket(t.id) }
                await pause(2)
                note("지운 뒤 남은 시험 티켓: \(picked.filter { store.agents[$0.id] != nil }.count)개")
            }
            await live.schedules.load()
            note("예약 \(live.schedules.items.count)개")
        }

        // 4: 티켓 지우기(데몬에서 지움)
        if wants("delete"), let id = main {
            do {
                try await store.deleteTicket(id)
                await pause(1.5)
                note("티켓 지우기: \(store.agents[id] == nil ? "지워짐" : "FAIL 남음")")
            } catch { note("FAIL 티켓 지우기: \(error.localizedDescription)") }
        }
    }
}
