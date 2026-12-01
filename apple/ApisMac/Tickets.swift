import SwiftUI

/// 사이드바와 칸반의 티켓 한 줄. 한 줄은 상태와 도구 기록, 마지막 메시지에서 규칙으로 만든다.
struct TicketRow: Identifiable, Sendable {
    /// ask 답을 기다림, new 안 본 결과, run 일하는 중, idle 쉬는 중, done 끝남
    enum State: String, Sendable, CaseIterable { case ask, new, run, idle, done }
    let name: String
    var state: State
    var project: String
    var when: String
    var line: String
    var id: String { name }
}

enum Tickets {
    /// 칸반의 열 순서: 아침에 먼저 볼 것(답을 기다림, 안 본 결과)이 왼쪽에 온다.
    static let columns: [(TicketRow.State, String)] = [(.ask, "답을 기다림"), (.new, "안 본 결과"), (.run, "일하는 중"), (.idle, "쉬는 중"), (.done, "끝남")]
}

extension TicketRow.State {
    /// 상태 색(window.css의 .st-*): 쉬는 중은 포인트 색, 일하는 중은 마크의 빛(라이트 #5c88c1, 다크 #f1f2f4), 묻는 중은 모래색, 새 결과는 초록, 끝남은 옅은 회색.
    var tint: ThemeColor {
        switch self {
        case .idle: Tok.accent
        case .run: ThemeColor(light: 0x5c88c1, dark: 0xf1f2f4)
        case .ask: Tok.sand
        case .new: Tok.plus
        case .done: Tok.dim
        }
    }
}
