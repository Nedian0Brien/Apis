import Foundation

#if APIS_DEMO

/// 다른 티켓의 예시 대화(design `src/scenario.js`의 TICKET_CHATS). 칸반과 사이드바의 어느 티켓이든 눌러 들어갈 수 있다(사용자 결정 2026-12-01).
/// live가 있으면 끝나지 않은 턴이다: 그만큼의 걸음만 놓여 있고, ask가 있으면 받침에 그 물음이 있다.
enum TicketChats {
    struct Chat { let id: String; let branch: String; var ask: AskSpec?; var live: Int?; let turn: Turn }

    static let byName: [String: Chat] = [
        "응답 캐시 추가": Chat(id: "cache", branch: "feat/response-cache", turn:
            Turn(id: "c1", request: "요약 API 응답에 캐시를 붙여 줘. 같은 글은 다시 요약하지 않게.", time: "2분 10초", tokens: "21.4k 토큰", [
                .say("같은 본문이면 저장해 둔 요약을 돌려주도록 Redis 캐시를 붙이겠습니다."),
                .tool(ToolStep(kind: .read, name: "읽기", target: "server/summary.py", summary: "1–48줄", time: "0.1초")),
                .tool(ToolStep(kind: .edit, name: "수정", target: "server/summary.py", added: 8, removed: 1, diff: [
                    .init("h", "@@ -21,4 +21,11 @@"),
                    .init("c", " def summarize(body: str) -> Summary:"),
                    .init("a", "+    key = \"summary:\" + sha1(body)"),
                    .init("a", "+    if (hit := cache.get(key)):"),
                    .init("a", "+        return Summary.parse(hit)"),
                    .init("d", "-    return call_model(body)"),
                    .init("a", "+    result = call_model(body)"),
                    .init("a", "+    cache.set(key, result.dump(), ex=86400)"),
                    .init("a", "+    return result"),
                ])),
                .tool(ToolStep(kind: .terminal, name: "터미널", target: "pytest tests/", summary: "22개 통과", time: "1.2초", code: 0, pass: 22, fail: 0, out: [
                    .init("", "collected 22 items"),
                    .init("", "tests/test_cache.py ......  [27%]"),
                    .init("", "22 passed in 1.18s"),
                ])),
                .say("본문의 해시를 키로 Redis에 요약을 하루 동안 저장하고, 같은 본문이면 모델을 부르지 않게 했습니다. 테스트 22개가 통과했습니다."),
            ])),
        "랜딩 문구 다듬기": Chat(id: "landing", branch: "copy/landing",
            ask: AskSpec(kind: "pick", question: "첫 화면 제목을 어느 쪽으로 할까요?", options: [("긴 글을 세 줄로", "지금 문구를 그대로 다듬은 것"), ("읽기 전에 핵심만", "읽는 사람의 이득을 앞에 둔 것")]),
            live: 2, turn: Turn(id: "l1", request: "랜딩 첫 화면 문구를 더 짧게 다듬어 줘.", time: "", tokens: "", done: false, [
                .tool(ToolStep(kind: .read, name: "읽기", target: "web/hero.tsx", summary: "1–30줄", time: "0.1초")),
                .say("제목을 두 가지로 줄여 봤습니다. 첫 화면 제목을 어느 쪽으로 할까요?"),
            ])),
        "가격 페이지 정리": Chat(id: "pricing", branch: "feat/pricing-table", live: 3, turn:
            Turn(id: "p1", request: "가격 페이지를 세 칸 표로 정리해 줘.", time: "", tokens: "", done: false, [
                .tool(ToolStep(kind: .read, name: "읽기", target: "web/pricing.tsx", summary: "1–86줄", time: "0.1초")),
                .say("요금제마다 흩어진 마크업을 가격표 컴포넌트 하나로 묶겠습니다."),
                .tool(ToolStep(kind: .edit, name: "수정", target: "web/pricing.tsx", added: 24, removed: 61, diff: [
                    .init("h", "@@ -12,61 +12,24 @@"),
                    .init("a", "+  <PriceTable plans={PLANS} />"),
                ])),
            ])),
        "다크 모드 색 맞추기": Chat(id: "dark", branch: "fix/dark-tokens", turn:
            Turn(id: "d1", request: "다크 모드에서 색이 어긋난 곳을 맞춰 줘.", time: "1분 05초", tokens: "9.8k 토큰", [
                .tool(ToolStep(kind: .search, name: "검색", target: "#1a1a1a, #f5f5f5", summary: "12곳", time: "0.2초")),
                .tool(ToolStep(kind: .edit, name: "수정", target: "web/styles/*.css", added: 12, removed: 12, diff: [
                    .init("h", "@@ -4,1 +4,1 @@"),
                    .init("d", "-  background: #1a1a1a;"),
                    .init("a", "+  background: var(--panel);"),
                ])),
                .say("하드코딩된 색 12곳을 색 토큰으로 바꿨습니다. 두 테마에서 같은 토큰을 씁니다."),
            ])),
        "배포 스크립트 점검": Chat(id: "deploy", branch: "fix/deploy-exit", live: 3, turn:
            Turn(id: "s1", request: "deploy.sh가 실패해도 0으로 끝나는 문제를 봐 줘.", time: "", tokens: "", done: false, [
                .tool(ToolStep(kind: .read, name: "읽기", target: "deploy.sh", summary: "1–52줄", time: "0.1초")),
                .say("명령이 실패하면 멈추도록 set -euo pipefail을 넣고 점검 테스트를 돌리겠습니다."),
                .tool(ToolStep(kind: .terminal, name: "터미널", target: "bash tests/deploy_check.sh")),
            ])),
        "README 설치 안내": Chat(id: "readme", branch: "docs/install", turn:
            Turn(id: "r1", request: "README의 설치 안내를 지금 절차로 고쳐 줘.", time: "38초", tokens: "5.2k 토큰", [
                .tool(ToolStep(kind: .read, name: "읽기", target: "README.md", summary: "설치 절", time: "0.1초")),
                .tool(ToolStep(kind: .edit, name: "수정", target: "README.md", added: 3, removed: 3, diff: [
                    .init("h", "@@ -18,3 +18,3 @@"),
                    .init("d", "-npm install -g summary-cli"),
                    .init("a", "+brew install summary-cli"),
                ])),
                .say("설치 명령 세 줄을 brew 기준으로 고쳤습니다."),
            ])),
    ]

    static func chat(_ name: String) -> Chat? { byName[name] }
}

#endif
