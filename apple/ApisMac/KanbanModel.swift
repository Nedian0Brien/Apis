import SwiftUI

// 칸반의 동작(design `src/board.js`): 에이전트가 상태를 바꾸면 카드가 새 열로 미끄러지고(.5초) 그 마크가 한 번 몸짓한다.
// 사람은 들어가기와 끝내기를 한다. 판 아래의 마크에게 시키면 빛이 새 카드로 간다.

extension ZoomModel {
    var boardBusy: Bool { boardBusyUntil > 0 }

    func boardBusy(_ seconds: Double) {
        boardBusyUntil = max(boardBusyUntil, now + seconds)
        let mine = boardRun, until = boardBusyUntil
        Task { [weak self] in
            try? await Task.sleep(for: .seconds(seconds + 0.05))
            guard let self, self.boardRun == mine, self.boardBusyUntil == until else { return }
            self.boardBusyUntil = 0
        }
    }
    func boardLater(_ seconds: Double, _ fn: @escaping @MainActor (ZoomModel) -> Void) {
        let mine = boardRun
        Task { [weak self] in
            try? await Task.sleep(for: .seconds(seconds))
            guard let self, self.boardRun == mine else { return }
            fn(self)
        }
    }

    /// 상태가 바뀌기 전의 카드 자리를 적어 두고, 그리는 쪽이 새 자리와의 차이만큼 미끄러지게 한다.
    func boardRemember() {
        let before = KanbanLayout(tickets: ticketRows, saved: savedProjects, size: boardSize)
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

    /// 끝내기: 결과를 봤거나 쉬는 티켓을 끝남으로 보낸다.
    func boardFinish(_ name: String) {
        guard let i = boardTickets.firstIndex(where: { $0.name == name }) else { return }
        if let t = tickets.first(where: { $0.title == name }) { live.finish(t.id) }
        boardRemember()
        boardTickets[i].state = .done; boardTickets[i].when = "방금"
    }

    /// 새 카드의 임시 이름: 시키는 말의 끝(…넣어 줘, …해 줘)을 걷어 명사구로 줄인다.
    static func titleOf(_ text: String) -> String {
        var t = text.replacingOccurrences(of: #"[.!?。]+$"#, with: "", options: .regularExpression)
        t = t.replacingOccurrences(of: #"\s*(을|를)?\s*(넣어|맞춰|만들어|고쳐|바꿔|달아|붙여)\s?줘$"#, with: "", options: .regularExpression)
        t = t.replacingOccurrences(of: #"\s*해\s?줘$"#, with: "", options: .regularExpression)
        t = t.replacingOccurrences(of: #"\s*줘$"#, with: "", options: .regularExpression)
        return t.count > 22 ? String(t.prefix(21)) + "…" : t
    }
    /// 판 아래의 마크에게 시킨다: 마크가 폴짝하고, 받침의 빛이 마크에 감겨 들어간 뒤(.54초) 마크에서 새 카드로 간다.
    func boardGive() {
        let text = boardDock.text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty, boardDock.reelAt == nil else { return }
        // 일할 폴더를 아직 고르지 않았으면 먼저 고른다(`@이름`이 아는 프로젝트와 맞으면 그대로 간다)
        let matchedAt: Bool = {
            guard text.hasPrefix("@"), let space = text.firstIndex(of: " ") else { return false }
            let name = String(text[text.index(after: text.startIndex)..<space])
            return live.knownProjects.contains { URL(fileURLWithPath: $0).lastPathComponent == name }
        }()
        if live.targetProject == nil, !matchedAt {
            addProject(openNewTicket: false)
            guard live.targetProject != nil else { return }
        }
        boardAppHops += 1
        homeSending = !boardShown
        boardDock.reelAt = now
        boardBusy(1.2)
        boardLater(0.54) { m in
            m.boardDock.text = ""; m.boardDock.reelAt = nil
            // 새 티켓 화면에서는 티켓이 만들어져 대화로 들어갈 때까지 받침을 다시 내밀지 않는다(마크만 채비한다)
            if m.homeSending { m.boardDock.trayShown = false } else { m.boardDock.drawAt = m.now }
            m.live.create(text)
        }
    }
}
