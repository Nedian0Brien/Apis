import Foundation

#if APIS_DEMO

/// 탭에서 짚은 것(PANE_PICKS): 대화 줄 끝의 「다음 요청에 함께 전해짐」에 올라간다.
enum PanePicks {
    static let lines: [String: [CtxLine]] = [
        "browser": [CtxLine(icon: "web", text: "입력 상자", addr: "localhost:3000")],
        "files": [CtxLine(icon: "code", text: "12–13줄", addr: "web/hero.tsx")],
        "changes": [CtxLine(icon: "diff", text: "이 부분 다시", addr: "web/hero.tsx:14")],
        "term": [CtxLine(icon: "term", text: "경고 1줄", addr: "npm run lint")],
        // 사이드 채팅: 짚은 답과, 곁의 마크가 고친 것(사람이 짚지 않아도 본 작업에 늘 전해진다)
        "chat": [CtxLine(icon: "chat", text: "strip()은 앞뒤만 지운다", addr: "사이드 채팅"),
                 CtxLine(icon: "edit", text: "사이드 채팅에서 고침", addr: "web/hero.tsx +1 −1", fixed: true)],
    ]
}

#endif
