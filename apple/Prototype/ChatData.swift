import Foundation

/// 도구의 종류. 선 위 육각형의 그림과 도구 카드의 색을 정한다.
/// 시안(design `src/chat_kit.css`, `chat-tools.html`)이 색을 정한 일곱 가지만 둔다.
enum ToolKind: String, Sendable {
    case read, search, terminal, edit, git, web, canvas
}

/// 도구 카드 안의 한 줄. `kind`는 시안의 줄 종류다: "" 보통, a 더한 줄, d 뺀 줄, h 묶음 머리, c 그대로인 줄, e 오류.
struct CodeLine: Sendable {
    var kind: String
    var text: String
    init(_ kind: String, _ text: String) { self.kind = kind; self.text = text }
}

/// 검색이 찾은 곳 하나: 파일, 줄 번호, 찾은 말 앞, 찾은 말, 뒤.
struct SearchHit: Sendable {
    var path: String
    var line: Int
    var before: String
    var match: String
    var after: String
}

/// 도구 한 번. 이름은 시안(`scenario.js`)의 걸음 객체를 따른다.
struct ToolStep: Identifiable, Sendable {
    var id = ""
    /// 작업대 장면이 걸음을 이름으로 찾을 때 쓴다.
    var key: String?
    var kind: ToolKind
    /// 꼬리표 앞의 작은 그림. 없으면 종류에서 정한다.
    var glyph: ToolKind?
    var name: String
    var target: String
    var summary = ""
    var added: Int?
    var removed: Int?
    var time = ""
    var ok = true
    /// 종료 코드. 0이 아닐 때만 보인다.
    var code: Int?
    var pass: Int?
    var fail: Int?
    var out: [CodeLine]?
    var diff: [CodeLine]?
    var hits: [SearchHit]?
    var note: String?

    /// 묶은 도구 줄에 남는 결과(chat_kit의 `briefOf`).
    var brief: String {
        if !summary.isEmpty { return summary }
        if let added, let removed { return "+\(added) −\(removed)" }
        return ""
    }
}

/// 턴 안의 한 걸음: 마크가 한 말, 과정 중에 사람이 답한 말, 도구 한 번.
enum Step: Identifiable, Sendable {
    case say(id: String, text: String)
    case user(id: String, text: String)
    case tool(ToolStep)

    var id: String {
        switch self {
        case .say(let id, _), .user(let id, _): id
        case .tool(let step): step.id
        }
    }
    var tool: ToolStep? { if case .tool(let step) = self { step } else { nil } }
    var said: String? { if case .say(_, let text) = self { text } else { nil } }
}

/// 예시 데이터를 짧게 쓰기 위한 걸음. 턴이 번호를 붙여 `Step`으로 바꾼다.
enum Draft: Sendable {
    case say(String)
    case user(String)
    case tool(ToolStep)
}

/// 다음 요청에 함께 전해지는(또는 전해진) 줄 하나: 그림, 글, 주소, 없을 때의 말, 늘 전해지는 것인지.
/// 시안 작업대의 `pendingLines`가 캔버스의 표시를 주소로 풀어 낸 것과, 오른쪽 칸에서 짚은 것(`PANE_PICKS`)이 같은 꼴이다.
struct CtxLine: Hashable, Sendable {
    let icon: String
    let text: String
    var addr = ""
    var none = ""
    var fixed = false
    /// 전하지 않기로 뺀 줄(그림과 글이 옅어지고 글에 줄이 그어진다)
    var off = false
}

struct Turn: Identifiable, Sendable {
    let id: String
    let request: String
    /// 작업 줄에 서는 걸린 시간과 토큰. 시안처럼 글 그대로 둔다.
    let time: String
    let tokens: String
    var steps: [Step]
    /// 답을 붙여 끝난 턴인지. 끝나지 않은 턴은 과정이 다 펼쳐지고 작업 줄에 「일하는 중」이 선다(chat_kit의 `end`).
    var done: Bool
    /// 멈춤으로 그친 턴(작업 줄에 「멈춤」)
    var stopped = false
    /// 요청과 함께 전해진 줄(작업대의 표시, 탭에서 짚은 것). 요청 말풍선 아래에 오른쪽으로 붙는다(시안 `.cv-cxs.cv-sent`).
    var att: [CtxLine] = []

    init(id: String, request: String, time: String, tokens: String, done: Bool = true, _ drafts: [Draft]) {
        self.id = id
        self.request = request
        self.time = time
        self.tokens = tokens
        self.done = done
        steps = drafts.enumerated().map { index, draft in
            let stepID = "\(id)-\(index)"
            switch draft {
            case .say(let text): return .say(id: stepID, text: text)
            case .user(let text): return .user(id: stepID, text: text)
            case .tool(var step): step.id = stepID; return .tool(step)
            }
        }
    }

    /// 턴을 끝내는 답: 끝난 턴의 마지막 말. 항상 보인다.
    var answer: String? { done ? steps.last?.said : nil }
    /// 답까지 간 과정. 접히는 부분이다.
    var process: [Step] { answer == nil ? steps : Array(steps.dropLast()) }
    var tools: [ToolStep] { process.compactMap(\.tool) }
    /// 쓴 도구의 종류. 처음 쓴 순서대로 한 번씩.
    var kinds: [ToolKind] {
        var seen: [ToolKind] = []
        for tool in tools where !seen.contains(tool.kind) { seen.append(tool.kind) }
        return seen
    }
    var added: Int { tools.reduce(0) { $0 + ($1.added ?? 0) } }
    var removed: Int { tools.reduce(0) { $0 + ($1.removed ?? 0) } }
}

/// 답 받기: 마크가 받침에 올려 내미는 물음(입력 영역 단계에서 쓴다).
struct AskSpec: Sendable {
    /// "perm" 실행 허가, "pick" 결정 요청
    var kind: String
    var question: String
    var options: [(String, String)] = []
    /// 실행 허가: 작업 폴더, 명령, 늘 허락의 말
    var place = ""
    var code = ""
    var always = ""
    /// 결정 요청: 여러 개 고르기, 맨 위가 권장
    var multi = false
    var recommend = false
}

/// 시안의 예시 대화(`src/scenario.js`). 대화 줄과 캔버스가 같은 이야기를 한다.
enum Scenario {
    static let look = "미리보기에서 단추가 어디에 있는지 먼저 보겠습니다."
    static let ask = "기록 화면에도 같은 '요약' 단추가 있습니다. 같이 바꿀까요?"

    static let turns: [Turn] = attach(plainTurns)
    private static let plainTurns: [Turn] = [
        Turn(id: "t1", request: "서버에서 요약 API가 500 오류를 내. 고쳐 줘.", time: "1분 42초", tokens: "18.2k 토큰", [
            .say("요약 API의 코드를 살펴보겠습니다."),
            .tool(ToolStep(kind: .read, name: "읽기", target: "server/summary.py", summary: "1–40줄", time: "0.1초")),
            .say("본문이 비어 있는 글을 요약할 때 예외가 납니다. 빈 본문을 먼저 걸러 내도록 고치겠습니다."),
            .tool(ToolStep(kind: .edit, name: "수정", target: "server/summary.py", added: 3, removed: 1, diff: [
                .init("h", "@@ -21,2 +21,4 @@"),
                .init("c", " def summarize(body: str) -> Summary:"),
                .init("d", "-    return call_model(body)"),
                .init("a", "+    if not body:"),
                .init("a", "+        return Summary.empty()"),
                .init("a", "+    return call_model(body)"),
            ])),
            .tool(ToolStep(kind: .terminal, name: "터미널", target: "pytest tests/test_summary.py", summary: "14개 통과", time: "0.4초", code: 0, pass: 14, fail: 0, out: [
                .init("", "collected 14 items"),
                .init("", "tests/test_summary.py ..............  [100%]"),
                .init("", "14 passed in 0.41s"),
            ])),
            .say("빈 본문은 요약을 건너뛰고 빈 결과를 돌려주게 했습니다. 테스트 14개가 통과했습니다."),
        ]),
        Turn(id: "t2", request: "공백만 있는 본문도 같이 처리해 줘.", time: "41초", tokens: "6.9k 토큰", [
            .tool(ToolStep(kind: .read, glyph: .canvas, name: "읽기", target: "캔버스", summary: "표시 1개")),
            .say("본문의 앞뒤 공백을 걷어 낸 뒤에 비었는지 검사하도록 바꾸겠습니다."),
            .tool(ToolStep(kind: .edit, name: "수정", target: "server/summary.py", added: 1, removed: 1, diff: [
                .init("h", "@@ -21,4 +21,4 @@"),
                .init("c", " def summarize(body: str) -> Summary:"),
                .init("d", "-    if not body:"),
                .init("a", "+    if not body.strip():"),
                .init("c", "         return Summary.empty()"),
                .init("c", "     return call_model(body)"),
            ])),
            .tool(ToolStep(kind: .terminal, name: "터미널", target: "pytest tests/test_summary.py", summary: "16개 통과", time: "0.4초", code: 0, pass: 16, fail: 0, out: [
                .init("", "collected 16 items"),
                .init("", "tests/test_summary.py ................  [100%]"),
                .init("", "16 passed in 0.44s"),
            ])),
            .say("공백과 줄바꿈만 있는 글, 탭만 있는 글 두 경우를 테스트에 더했고 16개가 모두 통과했습니다."),
        ]),
        Turn(id: "t3", request: "단추 글자를 '요약 만들기'로 바꿔 줘.", time: "14초", tokens: "4.2k 토큰", [
            .tool(ToolStep(key: "canvas", kind: .read, glyph: .canvas, name: "읽기", target: "캔버스", summary: "표시 2개")),
            .say(look),
            .tool(ToolStep(key: "web1", kind: .web, name: "브라우저", target: "localhost:3000", time: "0.8초")),
            .tool(ToolStep(key: "read", kind: .read, name: "읽기", target: "web/hero.tsx", summary: "14번째 줄", time: "0.1초")),
            .tool(ToolStep(key: "edit", kind: .edit, name: "수정", target: "web/hero.tsx", added: 1, removed: 1, diff: [
                .init("h", "@@ -12,3 +12,3 @@"),
                .init("c", "     <h1>긴 글을 세 줄로</h1>"),
                .init("c", "     <p>글을 붙여 넣으면 핵심만 남깁니다.</p>"),
                .init("d", "-    <Button>요약</Button>"),
                .init("a", "+    <Button>요약 만들기</Button>"),
            ])),
            .tool(ToolStep(key: "web2", kind: .web, name: "브라우저", target: "localhost:3000", summary: "단추 글자 바뀜", time: "0.6초")),
            .say(ask),
            .user("이 화면만"),
            .tool(ToolStep(key: "check", kind: .canvas, name: "표시", target: "다음은 화면의 단추 글자", summary: "끝냄")),
            .say("단추 글자를 '요약 만들기'로 바꿨습니다. 기록 화면은 그대로 두었습니다."),
        ]),
    ]

    /// 셋째 턴의 물음에 「같이 바꾸기」로 답했을 때 달라지는 걸음(`SCENARIO_BOTH`, 작업대 장면에서 쓴다).
    static let both = (
        reply: "같이 바꾸기",
        step: ToolStep(key: "edit2", kind: .edit, name: "수정", target: "web/history.tsx", added: 1, removed: 1, diff: [
            .init("h", "@@ -31,2 +31,2 @@"),
            .init("c", "     <li>{item.title}</li>"),
            .init("d", "-    <Button>요약</Button>"),
            .init("a", "+    <Button>요약 만들기</Button>"),
        ]),
        answer: "두 화면의 단추 글자를 '요약 만들기'로 바꿨습니다. 미리보기에서 바뀐 것을 확인했습니다."
    )

    /// 셋째 턴의 물음을 선 끝의 받침에 올릴 때(`SCENARIO_ASK_PICK`). 받침의 물음은 선 위 한 줄에 들도록 줄인 말이다.
    static let askPick = AskSpec(kind: "pick", question: "기록 화면의 '요약' 단추도 같이 바꿀까요?", options: [
        ("같이 바꾸기", "기록 화면의 단추도 '요약 만들기'로"), ("이 화면만", "기록 화면은 그대로"),
    ])

    /// 걸음을 이름으로 찾는다(`scenarioStep`).
    /// 둘째와 셋째 턴의 요청과 함께 전해진 줄(시안 작업대 「끝난 뒤」 상태의 `att`).
    private static func attach(_ turns: [Turn]) -> [Turn] {
        let att: [[CtxLine]] = [
            [],
            [CtxLine(icon: "comment", text: "빈 문자열만 걸러도 될까? 공백만 있는 글도 들어올 텐데", addr: "server/summary.py:22+")],
            [CtxLine(icon: "shape", text: "서버 쪽은 여기까지", addr: "summary.py, 터미널"), CtxLine(icon: "text", text: "다음은 화면의 단추 글자")],
        ]
        return turns.enumerated().map { i, t in var t = t; if i < att.count { t.att = att[i] }; return t }
    }

    static func step(_ turn: Turn, _ key: String) -> ToolStep? {
        turn.steps.lazy.compactMap(\.tool).first { $0.key == key }
    }

    /// 도구 기록 시안(`chat-tools.html`)의 한 턴. 실패한 테스트, 종료 코드, 찾은 곳, 메모, 「나머지 n줄 보기」를 다 가진 예시라 대조에 쓴다.
    static let toolsTurn = Turn(id: "tools", request: "서버에서 요약 API가 500 오류를 내. 고쳐 줘.", time: "1분 42초", tokens: "18.2k 토큰", [
        .say("요약 API의 코드를 살펴보겠습니다."),
        .tool(ToolStep(kind: .read, name: "읽기", target: "server/api/summary.py", summary: "1–84줄", time: "0.1초")),
        .tool(ToolStep(kind: .search, name: "검색", target: "len(body)", summary: "3곳 · 파일 2개", time: "0.2초", hits: [
            SearchHit(path: "server/api/summary.py", line: 41, before: "    ratio = limit / ", match: "len(body)", after: ""),
            SearchHit(path: "server/api/summary.py", line: 57, before: "    if ", match: "len(body)", after: " > limit:"),
            SearchHit(path: "server/utils/text.py", line: 12, before: "    return ", match: "len(body)", after: ".bit_length()"),
        ])),
        .say("본문이 비어 있는 글을 요약할 때 0으로 나누는 예외가 납니다. 먼저 테스트로 재현하겠습니다."),
        .tool(ToolStep(kind: .terminal, name: "터미널", target: "pytest tests/test_summary.py", summary: "1개 실패", time: "2.4초", ok: false, code: 1, pass: 13, fail: 1, out: [
            .init("", "collected 14 items"),
            .init("", ""),
            .init("", "tests/test_summary.py .............F                                [100%]"),
            .init("", ""),
            .init("", "______________________________ test_empty_body ______________________________"),
            .init("", "    def summarize(post):"),
            .init("", ">       ratio = limit / len(body)"),
            .init("e", "E       ZeroDivisionError: division by zero"),
            .init("", ""),
            .init("e", "FAILED tests/test_summary.py::test_empty_body - ZeroDivisionError"),
            .init("", "1 failed, 13 passed in 2.31s"),
        ])),
        .say("빈 본문을 먼저 걸러 내도록 고치겠습니다."),
        .tool(ToolStep(kind: .edit, name: "수정", target: "server/api/summary.py", added: 9, removed: 2, diff: [
            .init("h", "@@ -38,7 +38,14 @@ def summarize(post):"),
            .init("c", "     limit = settings.SUMMARY_LIMIT"),
            .init("d", "-    body = post.body"),
            .init("d", "-    ratio = limit / len(body)"),
            .init("a", "+    body = post.body.strip()"),
            .init("a", "+    if not body:"),
            .init("a", "+        # 빈 본문은 요약하지 않는다"),
            .init("a", "+        return Summary.empty(post.id)"),
            .init("a", "+    ratio = limit / len(body)"),
            .init("c", "     return Summary(post.id, clip(body, ratio))"),
            .init("h", "@@ -71,3 +78,7 @@ class Summary:"),
            .init("a", "+    @classmethod"),
            .init("a", "+    def empty(cls, post_id):"),
            .init("a", "+        return cls(post_id, \"\")"),
            .init("a", "+"),
        ])),
        .tool(ToolStep(kind: .terminal, name: "터미널", target: "pytest tests/test_summary.py", summary: "14개 통과", time: "2.6초", code: 0, pass: 14, fail: 0, out: [
            .init("", "collected 14 items"),
            .init("", ""),
            .init("", "tests/test_summary.py ..............                                [100%]"),
            .init("", ""),
            .init("", "14 passed in 2.52s"),
        ])),
        .tool(ToolStep(kind: .git, name: "Git", target: "git commit -m \"빈 본문 요약 시 예외 수정\"", summary: "3f2a91c", time: "0.3초", note: "fix/empty-summary · 파일 1개 변경, 9줄 추가, 2줄 삭제")),
        .say("원인은 본문이 비어 있는 글이었습니다. 요약 길이를 구할 때 본문 길이로 나누는데, 길이가 0이라 예외가 났습니다. 빈 본문은 요약을 건너뛰고 빈 결과를 돌려주게 했고, 테스트 14개가 통과했습니다."),
    ])
}
