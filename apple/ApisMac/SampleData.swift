import Foundation

/// 칸반의 열. 열 구성은 아직 정하지 않았고, Paseo의 상태 묶음에서 가져온 가정이다.
enum BoardColumn: String, CaseIterable, Sendable {
    case needsInput = "답을 기다림"
    case working = "일하는 중"
    case attention = "끝남, 아직 안 봄"
    case done = "확인함"
}

struct Ticket: Identifiable, Sendable {
    let id: String
    let title: String
    let repo: String
    let state: MarkState
    let column: BoardColumn
    let lastLine: String
    let turns: [Turn]

    /// 티켓이 하나도 없을 때(데몬에 아직 에이전트가 없다)
    static let empty = Ticket(id: "", title: "", repo: "", state: .idle, column: .working, lastLine: "", turns: [])
}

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
