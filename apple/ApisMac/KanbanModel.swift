import SwiftUI

// 칸반의 동작(design `src/board.js`): 에이전트가 상태를 바꾸면 카드가 새 열로 미끄러지고(.5초) 그 마크가 한 번 몸짓한다.
// 사람은 들어가기와 끝내기를 한다. 판 아래의 마크에게 시키면 빛이 새 카드로 가고, 레포를 찾은 뒤 그 프로젝트의 줄로 옮겨 간다.

extension ZoomModel {
    var boardBusy: Bool { boardBusyUntil > 0 }

    private func boardBusy(_ seconds: Double) {
        boardBusyUntil = max(boardBusyUntil, now + seconds)
        let mine = boardRun, until = boardBusyUntil
        Task { [weak self] in
            try? await Task.sleep(for: .seconds(seconds + 0.05))
            guard let self, self.boardRun == mine, self.boardBusyUntil == until else { return }
            self.boardBusyUntil = 0
        }
    }
    private func boardLater(_ seconds: Double, _ fn: @escaping @MainActor (ZoomModel) -> Void) {
        let mine = boardRun
        Task { [weak self] in
            try? await Task.sleep(for: .seconds(seconds))
            guard let self, self.boardRun == mine else { return }
            fn(self)
        }
    }

    /// 상태가 바뀌기 전의 카드 자리를 적어 두고, 그리는 쪽이 새 자리와의 차이만큼 미끄러지게 한다.
    private func boardRemember() {
        let before = KanbanLayout(tickets: ticketRows, size: boardSize)
        let t = now
        for c in before.cards { boardMoves[c.ticket.name] = (c.rect, t) }
        boardBusy(0.6)
    }
    /// 카드가 옮겨 가는 동안의 어긋남(.5초, cubic-bezier(.22,1,.36,1)).
    func boardMove(_ name: String, to rect: CGRect, at t: Double) -> CGSize {
        guard let m = boardMoves[name] else { return .zero }
        let p = min(1, max(0, (t - m.at) / 0.5))
        guard p < 1 else { return .zero }
        let k = 1 - Bench.glide.value(at: p)
        let dx = m.from.minX - rect.minX, dy = m.from.minY - rect.minY
        guard abs(dx) >= 1 || abs(dy) >= 1 else { return .zero }
        return CGSize(width: dx * k, height: dy * k)
    }

    /// 에이전트가 티켓의 상태를 바꾼다.
    func boardChange(_ name: String, to state: TicketRow.State, line: String) {
        guard let i = boardTickets.firstIndex(where: { $0.name == name }) else { return }
        boardRemember()
        boardTickets[i].state = state; boardTickets[i].line = line; boardTickets[i].when = "방금"
        boardHops[name, default: 0] += 1
    }
    /// 끝내기: 결과를 봤거나 쉬는 티켓을 끝남으로 보낸다.
    func boardFinish(_ name: String) {
        guard let i = boardTickets.firstIndex(where: { $0.name == name }) else { return }
        if let live, let t = tickets.first(where: { $0.title == name }) { live.finish(t.id) }
        boardRemember()
        boardTickets[i].state = .done; boardTickets[i].when = "방금"
    }

    static let boardSample = "검색 결과에 정렬 옵션을 넣어 줘."
    /// 제목은 작은 모델이 짓는다(기획서). 시안처럼 시키는 말의 끝(…넣어 줘, …해 줘)을 걷어 명사구로 줄인다.
    static func titleOf(_ text: String) -> String {
        if text == boardSample { return "검색 결과 정렬 옵션" }
        var t = text.replacingOccurrences(of: #"[.!?。]+$"#, with: "", options: .regularExpression)
        t = t.replacingOccurrences(of: #"\s*(을|를)?\s*(넣어|맞춰|만들어|고쳐|바꿔|달아|붙여)\s?줘$"#, with: "", options: .regularExpression)
        t = t.replacingOccurrences(of: #"\s*해\s?줘$"#, with: "", options: .regularExpression)
        t = t.replacingOccurrences(of: #"\s*줘$"#, with: "", options: .regularExpression)
        return t.count > 22 ? String(t.prefix(21)) + "…" : t
    }
    static func projectOf(_ text: String) -> String {
        if text.range(of: "랜딩|화면|페이지|단추|버튼|색상|다크 모드|문구", options: .regularExpression) != nil { return "web" }
        if text.range(of: "배포|deploy|서버 설정|인프라", options: .regularExpression) != nil { return "infra" }
        if text.range(of: "README|문서|안내", options: .regularExpression) != nil { return "docs" }
        return "summary-api"
    }

    /// 판 아래의 마크에게 시킨다: 마크가 폴짝하고, 받침의 빛이 마크에 감겨 들어간 뒤(.54초) 마크에서 새 카드로 간다.
    func boardGive() {
        let text = boardDock.text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty, boardDock.reelAt == nil else { return }
        // 실제 데몬: 일할 폴더를 아직 고르지 않았으면 먼저 고른다
        if let live, live.targetProject == nil, !text.hasPrefix("@"), LiveLink.homeRepo == nil {
            addProject()
            guard live.targetProject != nil else { return }
        }
        boardAppHops += 1
        boardDock.reelAt = now
        boardBusy(1.2)
        boardLater(0.54) { m in
            m.boardDock.text = ""; m.boardDock.reelAt = nil; m.boardDock.drawAt = m.now
            if let live = m.live { live.create(text) } else { m.boardSpawn(text) }
        }
    }
    private func boardSpawn(_ text: String) {
        var name = Self.titleOf(text)
        while boardTickets.contains(where: { $0.name == name }) { name += " " }
        boardRemember()
        boardTickets.insert(TicketRow(name: name, state: .run, project: "", when: "방금", line: "홈 레포의 포인터 확인"), at: 0)
        // 들어가면 시킨 말이 첫 요청인 일하는 중의 대화가 열린다
        let id = "new-\(tickets.count)"
        tickets.append(Ticket(id: id, title: name, repo: "", state: .running, column: BoardColumn.allCases.first!, lastLine: "",
                              turns: [Turn(id: id + "-t1", request: text, time: "", tokens: "", done: false, [])]))
        let b = BenchModel(); b.labels = [text]; benches[id] = b
        // 카드의 자리는 먼저 잡아 두고 비워 둔다. 빛이 거기에 닿으면 카드가 생긴다
        boardSpark = (name, now)
        boardBorn[name] = now + 0.62
        boardBusy(1.2)
        boardLater(2.4) { m in
            guard let i = m.boardTickets.firstIndex(where: { $0.name == name }) else { return }
            m.boardRemember()
            m.boardTickets[i].project = Self.projectOf(text); m.boardTickets[i].line = "워크트리 만들기"
        }
        boardLater(4.2) { m in
            guard let i = m.boardTickets.firstIndex(where: { $0.name == name }) else { return }
            m.boardTickets[i].line = "의도 문서 작성"
        }
    }

    func boardReset() {
        boardRun += 1
        boardTickets = Tickets.list
        tickets = SampleData.tickets
        if !tickets.contains(where: { $0.id == ticketID }) { select(ticket: "summary-api") }
        boardBorn = [:]; boardHops = [:]; boardSpark = nil; boardMoves = [:]
        boardDock = DockState(); boardDock.question = "무엇을 할까요?"; boardDock.drawAt = now
        boardBusy(0.8)
    }
    /// 보기: 두 티켓의 상태가 차례로 바뀌고, 판 아래의 마크에게 새 일을 시킨다.
    func boardDemo() {
        snap(to: 0)
        boardReset()
        boardLater(0.9) { $0.boardChange("배포 스크립트 점검", to: .ask, line: "프로덕션 배포 명령의 실행 허가 대기") }
        boardLater(3.9) { $0.boardChange("가격 페이지 정리", to: .new, line: "가격표 세 칸 구성, 화면 확인 완료") }
        boardLater(6.9) { m in
            let text = Self.boardSample
            for i in 0...text.count {
                m.boardLater(Double(i) * 0.046) { $0.boardDock.text = String(text.prefix(i)) }
            }
            m.boardLater(Double(text.count) * 0.046 + 0.5) { $0.boardGive() }
        }
    }
}
