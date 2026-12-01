import Foundation

#if APIS_DEMO

/// 전부 예시 데이터다. 실제 데몬이나 채팅과 이어져 있지 않다.
enum SampleData {
    /// 칸반·사이드바와 같은 티켓 목록(design `src/tickets.js`). 「요약 API의 500 오류」는 예시 대화(Scenario), 나머지는 티켓마다의 예시 대화(TicketChats)다.
    static let tickets: [Ticket] = Tickets.list.map { row in
        let state: MarkState = [.ask: .needsInput, .run: .running, .new: .done, .done: .done, .idle: .idle][row.state] ?? .idle
        let column: BoardColumn = BoardColumn.allCases.first!
        if row.name == Tickets.current {
            return Ticket(id: "summary-api", title: row.name, repo: row.project, state: state, column: column, lastLine: row.line, turns: Scenario.turns)
        }
        let chat = TicketChats.chat(row.name)!
        return Ticket(id: chat.id, title: row.name, repo: row.project, state: state, column: column, lastLine: row.line, turns: [chat.turn])
    }
}

#endif
