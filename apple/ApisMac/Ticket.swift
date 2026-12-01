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
