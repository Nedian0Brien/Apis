import SwiftUI

/// 시안의 예시 티켓(design `src/tickets.js`). 사이드바와 (7단계부터) 칸반이 같은 목록을 쓴다.
/// 한 줄은 에이전트가 따로 쓰지 않고 상태와 도구 기록, 마지막 메시지에서 규칙으로 만든 것(예시)이다.
struct TicketRow: Identifiable, Sendable {
    /// ask 답을 기다림, new 안 본 결과, run 일하는 중, idle 쉬는 중, done 끝남
    enum State: String, Sendable, CaseIterable { case ask, new, run, idle, done }
    let name: String
    var state: State
    let project: String
    let when: String
    var line: String
    var id: String { name }
}

enum Tickets {
    static let current = "요약 API의 500 오류"
    static let list: [TicketRow] = [
        TicketRow(name: "요약 API의 500 오류", state: .idle, project: "summary-api", when: "방금", line: "단추 글자를 '요약 만들기'로 변경, 기록 화면은 그대로"),
        TicketRow(name: "응답 캐시 추가", state: .new, project: "summary-api", when: "20분 전", line: "Redis 캐시 추가, 테스트 22개 통과"),
        TicketRow(name: "랜딩 문구 다듬기", state: .ask, project: "web", when: "5분 전", line: "두 문안 중 선택 대기"),
        TicketRow(name: "가격 페이지 정리", state: .run, project: "web", when: "1분 전", line: "가격표 컴포넌트 수정"),
        TicketRow(name: "다크 모드 색 맞추기", state: .done, project: "web", when: "어제", line: "색 토큰 12개 교체"),
        TicketRow(name: "배포 스크립트 점검", state: .run, project: "infra", when: "2분 전", line: "deploy.sh 점검 테스트 실행"),
        TicketRow(name: "README 설치 안내", state: .done, project: "docs", when: "3일 전", line: "설치 명령 세 줄 수정"),
    ]
    static let projects = ["summary-api", "web", "infra", "docs"]
    /// 칸반의 열 순서: 아침에 먼저 볼 것(답을 기다림, 안 본 결과)이 왼쪽에 온다.
    static let columns: [(TicketRow.State, String)] = [(.ask, "답을 기다림"), (.new, "안 본 결과"), (.run, "일하는 중"), (.idle, "쉬는 중"), (.done, "끝남")]
    /// 지금 보는 티켓의 한 줄은 재생의 장면을 따른다(시안의 CURRENT_LINE)
    static let currentLine: [TicketRow.State: String] = [.run: "web/hero.tsx 14번째 줄 읽기", .ask: "기록 화면의 단추도 바꿀지 결정 대기", .idle: list[0].line]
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
