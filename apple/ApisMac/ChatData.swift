import Foundation

/// 도구의 종류. 선 위 육각형의 그림과 도구 카드의 색을 정한다.
/// 시안(design `src/chat_kit.css`, `chat-tools.html`)이 색을 정한 일곱 가지만 둔다.
enum ToolKind: String, Sendable, Equatable {
    case read, search, terminal, edit, git, web, canvas
}

/// 도구 카드 안의 한 줄. `kind`는 시안의 줄 종류다: "" 보통, a 더한 줄, d 뺀 줄, h 묶음 머리, c 그대로인 줄, e 오류.
struct CodeLine: Sendable, Equatable {
    var kind: String
    var text: String
    init(_ kind: String, _ text: String) { self.kind = kind; self.text = text }
}

/// 검색이 찾은 곳 하나: 파일, 줄 번호, 찾은 말 앞, 찾은 말, 뒤.
struct SearchHit: Sendable, Equatable {
    var path: String
    var line: Int
    var before: String
    var match: String
    var after: String
}

/// 도구 한 번. 이름은 시안(`scenario.js`)의 걸음 객체를 따른다.
struct ToolStep: Identifiable, Sendable, Equatable {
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
    /// 데몬이 아직 실행 중이라고 한 도구(명령 위로 빛이 지나가고 결과는 아직)
    var running = false

    /// 묶은 도구 줄에 남는 결과(chat_kit의 `briefOf`).
    var brief: String {
        if !summary.isEmpty { return summary }
        if let added, let removed { return "+\(added) −\(removed)" }
        return ""
    }
}

/// 턴 안의 한 걸음: 마크가 한 말, 과정 중에 사람이 답한 말, 도구 한 번.
enum Step: Identifiable, Sendable, Equatable {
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

/// 턴의 걸음을 짧게 쓰기 위한 것. 턴이 번호를 붙여 `Step`으로 바꾼다.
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

struct Turn: Identifiable, Sendable, Equatable {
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
    /// 일하는 중인 턴이 시작된 시각. 작업 줄의 「일하는 중」 옆에 걸린 시간이 초마다 늘어난다.
    var started: Date?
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
    /// 일하는 중에 걸린 시간(분:초, 한 시간이 넘으면 시:분:초)
    static func clock(_ seconds: Double) -> String {
        let s = max(0, Int(seconds))
        return s >= 3600 ? String(format: "%d:%02d:%02d", s / 3600, s / 60 % 60, s % 60) : String(format: "%d:%02d", s / 60, s % 60)
    }
    /// 작업 줄의 「일하는 중」 글. 시작 시각을 알면 걸린 시간을 붙인다.
    func runningText(at now: Date = Date()) -> String {
        guard let started else { return "일하는 중" }
        return "일하는 중 " + Self.clock(now.timeIntervalSince(started))
    }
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
    /// 계획 승인: 계획 마크다운 전문(받침에서 스크롤해 읽는다)
    var plan = ""
}
