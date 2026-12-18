import AppKit
import SwiftUI

/// 글의 크기를 화면에 그리기 전에 잰다. 재는 것과 그리는 것이 서로를 다시 부르지 않게 하려는 것이다.
@MainActor
enum TextMeasure {
    static func font(_ size: Double, mono: Bool = false, weight: NSFont.Weight = .regular, digits: Bool = false) -> NSFont {
        if mono { return .monospacedSystemFont(ofSize: size, weight: weight) }
        return digits ? .monospacedDigitSystemFont(ofSize: size, weight: weight) : .systemFont(ofSize: size, weight: weight)
    }

    /// 숫자를 같은 폭으로 쓰는 글(`font-variant-numeric:tabular-nums`)의 너비.
    static func digitsWidth(_ text: String, size: Double) -> Double {
        let key = "d|\(size)|\(text)"
        if let known = widths[key] { return known }
        let w = (text as NSString).size(withAttributes: [.font: font(size, digits: true)]).width
        widths[key] = w
        return w
    }

    /// 고정폭 글꼴의 자간. Chrome의 SF Mono는 글자 폭이 CoreText보다 크기의 1.61%만큼 좁다(12.5에서 7.526 대 7.727).
    /// 그 폭에 맞춰야 긴 출력 줄이 시안과 같은 자리에서 꺾인다.
    nonisolated static func monoTracking(_ size: Double) -> Double { -0.0161 * size }

    private static func attributes(_ size: Double, mono: Bool, weight: NSFont.Weight) -> [NSAttributedString.Key: Any] {
        var a: [NSAttributedString.Key: Any] = [.font: font(size, mono: mono, weight: weight)]
        if mono { a[.kern] = monoTracking(size) }
        return a
    }

    private static var widths: [String: Double] = [:]
    /// 본문 글(15.5)의 띄어쓰기 폭. 낱말마다 나타나는 글을 꺾을 때 줄 끝의 띄어쓰기를 빼고 잰다.
    static var spaceWidth: Double { width(" ", size: ChatMetrics.textSize) }

    static func width(_ text: String, size: Double, mono: Bool = false, weight: NSFont.Weight = .regular) -> Double {
        let key = "\(size)|\(mono)|\(weight.rawValue)|\(text)"
        if let known = widths[key] { return known }
        let w = (text as NSString).size(withAttributes: attributes(size, mono: mono, weight: weight)).width
        widths[key] = w
        return w
    }

    /// 문단 하나가 그 너비에서 차지하는 줄 수(빈 문단도 한 줄)
    nonisolated static func paragraphLines(_ string: NSAttributedString, width: Double) -> Int {
        guard string.length > 0 else { return 1 }
        let setter = CTFramesetterCreateWithAttributedString(string)
        let path = CGPath(rect: CGRect(x: 0, y: 0, width: width, height: 100_000), transform: nil)
        let frame = CTFramesetterCreateFrame(setter, CFRange(location: 0, length: 0), path, nil)
        return max(1, CFArrayGetCount(CTFrameGetLines(frame)))
    }

    /// 본문 글의 재는 글꼴
    static func baseAttributes(_ size: Double) -> [NSAttributedString.Key: Any] { attributes(size, mono: false, weight: .regular) }

    private static var lineCounts: [String: Int] = [:]

    /// 그 너비에서 글이 차지하는 줄 수. 접고 펼치는 동안 프레임마다 묻기 때문에 한 번 잰 값을 적어 둔다.
    static func lines(_ text: String, size: Double, width: Double, mono: Bool = false) -> Int {
        if text.isEmpty { return 1 }
        let key = "\(size)|\(width)|\(mono)|\(text)"
        if let known = lineCounts[key] { return known }
        // 줄을 실제로 나눠 센다. 높이를 줄 높이로 나누면 한글이 섞인 줄의 높이가 달라 여러 줄에서 어긋난다.
        // 마크다운은 그리는 글과 같은 모양(기호를 걷고, 코드는 고정폭)으로 잰다.
        let base = attributes(size, mono: mono, weight: .regular)
        let string = !mono && ChatMarkdown.hasMarkup(text) ? ChatMarkdown.measured(text, size: size, attributes: base) : NSAttributedString(string: text, attributes: base)
        let setter = CTFramesetterCreateWithAttributedString(string)
        let path = CGPath(rect: CGRect(x: 0, y: 0, width: width, height: 100_000), transform: nil)
        let frame = CTFramesetterCreateFrame(setter, CFRange(location: 0, length: 0), path, nil)
        let count = max(1, CFArrayGetCount(CTFrameGetLines(frame)))
        lineCounts[key] = count
        return count
    }
}

/// 대화 줄의 치수. 시안의 채팅 부품(design `src/chat_kit`, 원본 `chat-levels.html`·`chat-tools.html`)의 CSS 값이다.
/// 시안을 화면 밖 Chrome으로 그려 줄마다 위치를 뜬 값(`apple/parity/capture/chatref.py`)과 견줘 맞췄다.
enum ChatMetrics {
    // 티켓이 창을 채웠을 때의 머리글 자리. 시안에 없어 이 프로토타입에서 정했다(화면 구성 단계에서 시안의 창 틀로 바뀐다).
    static let topPad = 52.0
    static let markSize = 46.0
    static let titleBlock = 50.0
    static let headerGap = 30.0
    /// 목록 아래에 입력창과 단계 표시를 위해 비워 두는 높이.
    static let bottomReserve = 150.0
    static var headerBottom: Double { topPad + max(markSize, titleBlock) + headerGap }

    /// 채팅 기둥의 너비.
    static let column = 738.0
    /// 세로 선이 지나는 왼쪽 띠의 너비(`--rail`). 선은 그 가운데에 있다.
    static let rail = 68.0
    /// 선 끝의 마크(`--mk`).
    static let mark = 54.0

    // 글
    static let textSize = 15.5
    static let lineBox = 15.5 * 1.62
    /// 줄 높이를 고정하면 글자가 줄 상자의 위쪽에 붙는다. 브라우저처럼 가운데에 오도록 내리는 값이고, 시안과 겹쳐 놓고 쟀다.
    static let textDrop = 2.75
    static let smallSize = 13.0
    static let smallBox = 13.0 * 1.62
    /// 말의 최대 너비(`max-width:58ch`).
    static let messageMax = 566.25

    // 요청(`.req`, `.user`): 말풍선의 안쪽 여백 11/16과 테두리 1, 최대 너비 78%, 아래 여백 8.
    static let bubbleShare = 0.78
    static let bubblePadX = 16.0
    static let bubblePadY = 11.0
    static let requestGap = 8.0
    /// 과정 중에 사람이 답한 말(`.reply`)의 위 여백.
    static let replyTop = 6.0
    /// 줄의 위쪽 끝에서 고리의 가운데까지(`--ring-y`).
    static let ringDrop = 24.5
    // 작업 줄(`.work`, `.strip`)
    static let workHeight = 38.0
    static let stripInset = 10.0
    static let stripHeight = 13.0 * 1.62 + 10
    // 과정의 말(`.say`): 위 13, 아래 20, 최소 54. 점(7pt)의 가운데는 25.5
    static let sayTop = 13.0
    static let sayMin = 54.0
    static let rowBottom = 20.0
    static let dotDrop = 25.5
    // 답(`.answer`): 위 9, 아래 30(마지막 턴 20). 점(9pt)의 가운데는 21.5(`--dot-y`)
    static let answerTop = 9.0
    static let answerBottom = 30.0
    static let lastAnswerBottom = 20.0
    static let answerDotDrop = 21.5
    // 묶은 도구 줄(`.pack`): 위 2, 아래 16, 작은 육각형 22×24
    static let packHeight = 42.0
    // 도구 카드(`.tool`, `[data-style="b"]`): 위 4, 아래 12, 육각형(30×33)은 줄 위쪽에서 5
    static let toolTop = 4.0
    static let toolBottom = 12.0
    static let hexTop = 5.0
    static let cardRadius = 12.0
    static let headMin = 35.0
    static let headPad = 12.0
    static let headGapX = 10.0
    static let headGapY = 4.0
    // 카드의 내용(`.tb`): 위아래 8, 고정폭 12.5, 줄 높이 1.65
    static let codeSize = 12.5
    static let codeBox = 12.5 * 1.65
    static let blockPad = 8.0
    /// 「더 보기」: 위 2, 안쪽 여백 3, 글 12에 줄 높이 1.65.
    static let moreHeight = 2 + 3 + 12 * 1.65 + 3
    // 꺾쇠(`.req::after` 등): 선 가운데에서 16.5 왼쪽, 위 팔 11.5, 아래 팔 12, 모서리 5, 선 1.5
    static let bracketLeft = 16.5
    // 선의 끝: 지금은 자리만 둔다. 입력 영역 단계에서 받침과 마크가 맡는다
    static let endHeight = 0.0
    /// 받침 아래의 여백(18)과 단계 표시의 자리
    static let dockBottom = 18.0 + 54
    static let markDrop = 17.0

    // 접고 펼치는 움직임: 0.18초, cubic-bezier(.25,.46,.45,.94), 과정은 8pt 위에서 내려온다(`.fold`, `.body`).
    static let foldDuration = 0.18
    static let foldRise = 8.0
    static let foldCurve = UnitCurve.bezier(
        startControlPoint: UnitPoint(x: 0.25, y: 0.46), endControlPoint: UnitPoint(x: 0.45, y: 0.94)
    )

    static func columnWidth(_ size: CGSize) -> Double { min(column, size.width - 88) }
    static func columnX(_ size: CGSize) -> Double { (size.width - columnWidth(size)) / 2 }
    static func viewport(_ size: CGSize) -> Double { max(0, size.height - headerBottom - bottomReserve) }
}

/// 턴의 과정이 펼쳐진 정도. `open`은 과정이 보이는 정도(0 접힘, 1 보임)이고,
/// `spread`는 이어서 쓴 도구가 묶은 줄에서 카드로 풀린 정도(0 묶음, 1 풀림)다.
struct Fold: Equatable, Sendable {
    var open: Double
    var spread: Double

    /// 과정이 접힌 모습. 접힌 동안에도 카드 쪽이 켜져 있다(시안: 「사이에 한 말」이 아니면 카드).
    static let folded = Fold(open: 0, spread: 1)
    /// 사이에 한 말과 묶은 도구가 보이는 모습.
    static let packed = Fold(open: 1, spread: 0)
    /// 과정이 전부 펼쳐진 모습.
    static let full = Fold(open: 1, spread: 1)

    func near(_ other: Fold) -> Bool {
        // 접혀 있으면 도구가 묶였는지 풀렸는지는 보이지 않는다.
        if open < 0.001, other.open < 0.001 { return true }
        return abs(open - other.open) < 0.001 && abs(spread - other.spread) < 0.001
    }
}

/// 작업 줄의 띠(`.strip`): 종류 그림, 수치, 끝의 글자가 넘치면 다음 줄로 넘어간다(flex-wrap, 사이 12/6).
/// 자리는 띠의 안쪽(여백 10/5 안) 왼쪽 위가 원점이다.
struct StripBox: Equatable {
    /// 수치: 도구 횟수, 걸린 시간, 토큰, 바꾼 줄 수. 좁은 창(시안 `.tight`)에서는 토큰과 줄 수를 뺀다.
    var parts: [String] = []
    let kinds: CGRect
    let stats: CGRect
    let act: CGRect
    let size: CGSize
}

/// 도구 카드 머리 줄에 놓이는 것 하나. 자리는 머리 줄의 왼쪽 위가 원점이다.
struct HeadItem: Equatable {
    enum Kind: Equatable { case name, target, result, meta }
    let kind: Kind
    let frame: CGRect
}

/// 도구 카드 하나의 자리. `top`은 묶음(풀린 쪽)의 위쪽 끝이 원점이고, 높이는 줄 여백(위 4, 아래 12)까지 더한 것이다.
struct CardBox: Identifiable, Equatable {
    let step: ToolStep
    let top: Double
    let height: Double
    let cardHeight: Double
    let headHeight: Double
    let head: [HeadItem]
    /// 보이는 내용 줄: 원래 줄 번호와 줄 수(줄바꿈 포함).
    let lines: [(index: Int, rows: Int)]
    /// 「더 보기」의 글. 접어 둔 줄이 없으면 nil.
    let more: String?
    /// 실행 중(명령 위로 빛이 지나가고 결과와 육각형은 아직)
    var running = false
    /// 새로 놓여 열리는 정도와 다 열렸을 때의 높이
    var grow = 1.0
    var fullHeight = 0.0
    var id: String { step.id }

    static func == (a: CardBox, b: CardBox) -> Bool {
        a.step == b.step && a.top == b.top && a.height == b.height && a.cardHeight == b.cardHeight && a.headHeight == b.headHeight
            && a.head == b.head && a.lines.elementsEqual(b.lines) { $0.index == $1.index && $0.rows == $1.rows }
            && a.more == b.more && a.running == b.running && a.grow == b.grow && a.fullHeight == b.fullHeight
    }
}

/// 이어서 쓴 도구들: 묶은 줄 하나와 카드 여럿. 두 블록은 같은 자리에서 함께 접히고 열린다.
struct RunBox: Equatable {
    let steps: [ToolStep]
    let cards: [CardBox]
    let listHeight: Double
    let brief: String
}

/// 과정 안의 한 줄. `top`은 과정 블록의 위쪽 끝이 원점이다.
struct RowBox: Identifiable, Equatable {
    enum Content: Equatable {
        case say(String, lines: Int)
        case user(String, bubble: CGRect, lines: Int)
        case run(RunBox)
    }

    let id: String
    let top: Double
    let height: Double
    let content: Content
    /// 새로 놓여 열리는 정도(1이면 다 열림)와 다 열렸을 때의 높이
    var grow = 1.0
    var fullHeight = 0.0

    /// 이 줄의 카드 id(포인터가 이 줄에 있는지 볼 때)
    var cardIDs: [String] { if case .run(let r) = content { r.cards.map(\.id) } else { [] } }
    /// 이 줄이 움직이는지 볼 id: 줄 자신과 그 안의 카드
    var motionIDs: [String] { [id] + cardIDs }
    /// 실행 중인 카드가 있는지(빛이 지나간다)
    var running: Bool { if case .run(let r) = content { r.cards.contains(where: \.running) } else { false } }
}

/// 턴 하나의 자리. 좌표는 턴의 왼쪽 위가 원점이다. 위에서부터 요청, 작업 줄, 과정, 답이다.
struct TurnBox: Identifiable, Equatable {
    let turn: Turn
    var top: Double
    let height: Double
    let isFirst: Bool
    let isLast: Bool
    let fold: Fold
    let bubble: CGRect
    let bubbleLines: Int
    let workTop: Double
    let strip: StripBox
    let rows: [RowBox]
    /// 지금의 `spread`에서 다 보였을 때의 과정 높이.
    let processHeight: Double
    let answerLines: Int
    let answerHeight: Double
    /// 새 턴과 답이 열리는 정도
    var grow = 1.0
    var answerGrow = 1.0
    var answerFull = 0.0
    var fullHeight = 0.0
    /// 요청과 함께 전해진 줄(말풍선 아래 4, 오른쪽 맞춤)
    var under: [CtxRowBox] = []
    /// 긴 요청을 접어 보이는 줄 수(접을 일이 없으면 nil). 접힌 말풍선은 이 줄 수만큼과 「더 보기」 한 줄이다.
    var bubbleShown: Int? = nil
    /// 긴 요청이 펼쳐져 있다(끝의 줄이 「접기」)
    var bubbleOpen = false
    /// 지금 일하는 턴(끝나지 않음): 선 끝이 밝다
    var live: Bool { turn.answer == nil && !turn.stopped }

    var id: String { turn.id }
    /// 과정이 보이는 정도. 0 접힘, 1 보임.
    var open: Double { fold.open }
    /// 작업 줄의 높이: 38, 띠가 꺾여 두 줄이 되면 그만큼.
    var workHeight: Double { max(ChatMetrics.workHeight, strip.size.height) }
    var processTop: Double { workTop + workHeight }
    var answerTop: Double { processTop + processHeight * open }

    /// 접을 과정이 있는지.
    var foldable: Bool { !rows.isEmpty && turn.answer != nil }
    /// 꺾쇠를 누르는 자리 두 조각: 요청과 작업 줄(과정 포함) 쪽, 답 쪽. 접힌 턴에만 있다.
    var hitUpper: CGRect {
        CGRect(x: ChatMetrics.rail / 2 - 25, y: ChatMetrics.ringDrop - 9, width: 19, height: answerTop - (ChatMetrics.ringDrop - 9))
    }
    var hitLower: CGRect {
        CGRect(x: ChatMetrics.rail / 2 - 25, y: answerTop, width: 19, height: ChatMetrics.answerDotDrop + 9)
    }
}

/// 대화 줄에서 누르거나 포인터를 올리는 자리.
enum ChatTarget: Equatable {
    /// 작업 줄
    case work(String)
    /// 꺾쇠
    case bracket(String)
    /// 카드의 「더 보기」
    case more(String)
    /// 누르면 작업대의 그것으로 가는 도구 줄(마크가 사람의 글에 체크한 흔적, .ch-tool.jump)
    case jump(String)
    /// 답 속 코드 블록의 복사 단추(답 id#번째, 코드 원문)
    case copyCode(String, String)

    var turnID: String? {
        switch self {
        case .work(let id), .bracket(let id): id
        case .more, .jump, .copyCode: nil
        }
    }
}

/// 전해지는 줄 하나의 자리: 줄인 글, 글·주소·없을 때의 말의 폭, 줄 전체의 폭.
struct CtxRowBox: Hashable {
    let line: CtxLine
    let text: String
    let ct: Double
    let ca: Double
    let cn: Double
    let width: Double
}

/// 채팅 목록 전체의 자리. 그리는 쪽과 누른 자리를 찾는 쪽이 같은 값을 쓴다.
struct ChatLayout {
    let turns: [TurnBox]
    /// 마지막 턴 아래의 「다음 요청에 함께 전해짐」(받침 바로 위)
    var pending: [CtxRowBox] = []
    var pendingTop = 0.0
    /// 마지막 턴 아래의 끝 자리까지 더한 높이.
    let height: Double
    let width: Double

    /// 선의 끝에 놓이는 마크의 가운데 높이.
    var markY: Double { height - ChatMetrics.endHeight + ChatMetrics.markDrop }

    @MainActor
    static func make(turns: [Turn], folds: [Fold], width: Double, full: Set<String> = [], expanded: [Bool]? = nil, motion: ChatMotion? = nil, tight: Bool = false, pending: [CtxLine] = []) -> ChatLayout {
        var boxes: [TurnBox] = []
        var top = 0.0
        var kept: [String: (key: BoxKey, box: TurnBox)] = [:]
        defer { boxCache = kept }
        for (index, turn) in turns.enumerated() {
            var fold = Fold(open: clamp01(folds[index].open), spread: clamp01(folds[index].spread))
            // 끝나지 않은 턴은 과정이 다 펼쳐져 있다.
            if turn.answer == nil { fold = .full }
            let open = expanded?[index] ?? fold.near(.full)
            let key = BoxKey(turn: turn, fold: fold, width: width, isFirst: index == 0, isLast: index == turns.count - 1, full: full, expanded: open, tight: tight)
            var box: TurnBox
            if !noCache, let hit = boxCache[turn.id], hit.key == key {
                // 바뀌지 않은 턴은 지난 자리를 그대로 쓴다. 줄 배열의 저장소가 같아 SwiftUI의 비교도 바로 끝난다
                box = hit.box
                box.top = top
                kept[turn.id] = hit
            } else {
                box = turnBox(turn, fold: fold, width: width, top: top, isFirst: index == 0, isLast: index == turns.count - 1, full: full, expanded: open, motion: motion, tight: tight)
                // 열리는 중인 줄이 있는 턴은 시각마다 높이가 달라 담아 두지 않는다
                if !(motion.map { growing(turn, $0) } ?? false) { kept[turn.id] = (key, box) }
            }
            boxes.append(box)
            top += box.height
        }
        let rows = pending.map { ctxRow($0, avail: width - ChatMetrics.rail - 6, sent: false) }
        return ChatLayout(turns: boxes, pending: rows, pendingTop: top, height: top + pendingHeight(rows.count) + ChatMetrics.endHeight, width: width)
    }

    /// 턴의 자리를 정하는 값. 같으면(열리는 줄이 없을 때) 지난 자리를 그대로 쓴다.
    struct BoxKey: Equatable {
        let turn: Turn
        let fold: Fold
        let width: Double
        let isFirst: Bool
        let isLast: Bool
        let full: Set<String>
        let expanded: Bool
        let tight: Bool
    }
    /// 지난번에 구한 턴의 자리(턴 id별). 일하는 동안 매 프레임 모든 턴을 다시 재지 않게 한다
    /// 확인용 `-nolayoutcache YES`: 재사용 없이 잰다(전후 비교)
    private static let noCache = UserDefaults.standard.bool(forKey: "nolayoutcache")
    @MainActor private static var boxCache: [String: (key: BoxKey, box: TurnBox)] = [:]

    /// 그 턴에 아직 열리는 중인 줄(놓인 지 0.2초 안)이 있는지. `grow`가 1이 되기 전이다
    private static func growing(_ turn: Turn, _ motion: ChatMotion) -> Bool {
        func young(_ id: String) -> Bool { motion.age(id).map { $0 < 0.2 } ?? false }
        if young(turn.id) || young(turn.id + "-answer") { return true }
        return turn.process.contains { step in
            switch step {
            case .say(let id, _), .user(let id, _): young(id)
            case .tool(let t): young(t.id)
            }
        }
    }

    /// 목록 안의 한 점 아래에 있는 턴.
    func turn(at point: CGPoint) -> TurnBox? {
        guard point.x >= -30, point.x <= width else { return nil }
        return turns.first { point.y >= $0.top && point.y < $0.top + $0.height }
    }

    /// 카드의 「더 보기」 단추 자리(턴의 왼쪽 위가 원점).
    @MainActor
    static func moreFrame(_ card: CardBox, listTop: Double) -> CGRect {
        let y = listTop + card.top + ChatMetrics.toolTop + card.cardHeight - 1 - ChatMetrics.blockPad - (ChatMetrics.moreHeight - 2)
        let w = TextMeasure.width(card.more ?? "", size: 12) + 24
        return CGRect(x: ChatMetrics.rail + 1, y: y, width: w, height: ChatMetrics.moreHeight - 2)
    }

    /// 목록 안의 한 점 아래에서 누를 수 있는 것.
    @MainActor
    func target(at point: CGPoint) -> ChatTarget? {
        guard let box = turn(at: point) else { return nil }
        let p = CGPoint(x: point.x, y: point.y - box.top)
        if let r = Self.requestToggleFrame(box), r.contains(p) { return .more(box.id + Self.requestKey) }
        if box.foldable, box.open < 0.5, box.hitUpper.contains(p) || box.hitLower.contains(p) { return .bracket(box.id) }
        if box.foldable, p.y >= box.workTop, p.y < box.processTop, p.x >= ChatMetrics.rail - ChatMetrics.stripInset {
            return .work(box.id)
        }
        // 답 속 코드 블록의 복사 단추(머리 줄 오른쪽 끝)
        let messageWidth = min(ChatMetrics.messageMax, width - ChatMetrics.rail)
        func copyHit(_ id: String, _ text: String, top: Double) -> ChatTarget? {
            let heads = ChatMarkdown.codeHeads(text, size: ChatMetrics.textSize, width: messageWidth, attributes: TextMeasure.baseAttributes(ChatMetrics.textSize))
            for (n, head) in heads.enumerated() {
                let y = top + Double(head.line) * ChatMetrics.lineBox
                let r = CGRect(x: ChatMetrics.rail + messageWidth - CodeBox.copyWidth, y: y, width: CodeBox.copyWidth, height: ChatMetrics.lineBox)
                if r.contains(p) { return .copyCode(id + "#\(n)", head.code) }
            }
            return nil
        }
        if let answer = box.turn.answer, p.y >= box.answerTop, let hit = copyHit(box.id + "-answer", answer, top: box.answerTop + ChatMetrics.answerTop) { return hit }
        if box.open > 0.5 {
            for row in box.rows {
                if case .say(let text, _) = row.content, let hit = copyHit(row.id, text, top: box.processTop + row.top + ChatMetrics.sayTop) { return hit }
            }
        }
        // 카드의 「더 보기」: 과정이 보이고 카드가 풀린 때만
        guard box.open > 0.5, box.fold.spread > 0.5 else { return nil }
        for row in box.rows {
            guard case .run(let run) = row.content else { continue }
            let listTop = box.processTop + row.top + ChatMetrics.packHeight * (1 - box.fold.spread)
            for card in run.cards where card.more != nil {
                if Self.moreFrame(card, listTop: listTop).contains(p) { return .more(card.id) }
            }
            for card in run.cards where card.step.key == "check" {
                let top = listTop + card.top + ChatMetrics.toolTop
                if p.x >= ChatMetrics.rail, p.x <= width, p.y >= top, p.y < top + card.cardHeight { return .jump(card.id) }
            }
        }
        return nil
    }

    /// 과정의 줄은 다 보였을 때의 자리로 구한다. 접고 펼칠 때는 그 블록을 보이는 높이만큼 잘라 그리고,
    /// 답은 잘린 높이만큼 통째로 오르내린다. 이어서 쓴 도구는 묶은 줄(42)과 카드들이 `spread`에 따라 함께 접히고 열린다.
    @MainActor
    private static func turnBox(
        _ turn: Turn, fold: Fold, width: Double, top: Double, isFirst: Bool, isLast: Bool, full: Set<String>, expanded: Bool, motion: ChatMotion?, tight: Bool = false
    ) -> TurnBox {
        func grow(_ id: String) -> Double { motion?.grow(id) ?? 1 }
        // 실행 중인 도구: 데몬이 아직 실행 중이라고 한 도구(끝난 턴과 멈춘 턴에는 없다)
        let open = turn.answer == nil && !turn.stopped
        let runningIDs = Set(open ? turn.tools.filter(\.running).map(\.id) : [])
        func running(_ id: String) -> Bool { runningIDs.contains(id) }
        typealias M = ChatMetrics

        let requestOpen = full.contains(turn.id + Self.requestKey)
        let (bubble, bubbleLines, bubbleShown) = requestBox(turn.request, width: width, open: requestOpen)
        let messageWidth = min(M.messageMax, width - M.rail)
        var rows: [RowBox] = []
        var y = 0.0
        var run: [ToolStep] = []
        func flush() {
            guard let first = run.first else { return }
            let box = runBox(run, width: width, full: full, grow: grow, running: running)
            let height = M.packHeight * (1 - fold.spread) + box.listHeight * fold.spread
            rows.append(RowBox(id: first.id + "-run", top: y, height: height, content: .run(box)))
            y += height
            run = []
        }
        for step in turn.process {
            switch step {
            case .say(let id, let text):
                flush()
                let lines = TextMeasure.lines(text, size: M.textSize, width: messageWidth)
                let full = max(M.sayMin, M.sayTop + Double(lines) * M.lineBox + M.rowBottom), g = grow(id)
                rows.append(RowBox(id: id, top: y, height: full * g, content: .say(text, lines: lines), grow: g, fullHeight: full))
                y += full * g
            case .user(let id, let text):
                flush()
                let (b, lines) = bubbleBox(text, width: width)
                let full = M.replyTop + b.height + M.requestGap, g = grow(id)
                rows.append(RowBox(id: id, top: y, height: full * g, content: .user(text, bubble: b.offsetBy(dx: 0, dy: M.replyTop), lines: lines), grow: g, fullHeight: full))
                y += full * g
            case .tool(let step):
                run.append(step)
            }
        }
        flush()

        let answerLines = turn.answer.map { TextMeasure.lines($0, size: M.textSize, width: messageWidth) } ?? 0
        let answerGrow = grow(turn.id + "-answer")
        let answerFull = answerLines == 0 ? 0 : max(
            M.sayMin, M.answerTop + Double(answerLines) * M.lineBox + (isLast ? M.lastAnswerBottom : M.answerBottom)
        )
        let answerHeight = answerFull * answerGrow
        let under = turn.att.map { ctxRow($0, avail: width - M.rail, sent: true) }
        let workTop = bubble.height + ctxRowsHeight(under.count, lead: 4) + M.requestGap
        let strip = stripBox(turn, expanded: expanded, width: width, tight: tight)
        let full = workTop + max(M.workHeight, strip.size.height) + y * fold.open + answerHeight, g = grow(turn.id)
        return TurnBox(
            turn: turn, top: top, height: full * g,
            isFirst: isFirst, isLast: isLast, fold: fold, bubble: bubble, bubbleLines: bubbleLines,
            workTop: workTop, strip: strip, rows: rows, processHeight: y, answerLines: answerLines, answerHeight: answerHeight,
            grow: g, answerGrow: answerGrow, answerFull: answerFull, fullHeight: full, under: under,
            bubbleShown: bubbleShown, bubbleOpen: requestOpen
        )
    }

    /// 전해지는 줄 묶음의 높이: 줄 26, 사이 1, 앞의 여백.
    nonisolated static func ctxRowsHeight(_ n: Int, lead: Double) -> Double { n == 0 ? 0 : lead + Double(n) * 26 + Double(n - 1) }
    /// 「다음 요청에 함께 전해짐」 묶음(.scroll .cv-ctx): 위 4, 글귀(위 4, 18.4, 아래 3), 줄들, 아래 12.
    nonisolated static func pendingHeight(_ n: Int) -> Double { n == 0 ? 0 : 4 + 4 + 18.4 + 3 + ctxRowsHeight(n, lead: 0) + 12 }

    /// 전해지는 줄 하나의 폭(.cv-cx): 그림 22, 사이 5, 글(12.5, 앞 29자), 주소(고정폭 11.5, 안쪽 5), 없을 때의 말(11.5).
    /// 줄이 칸보다 넓으면 글과 주소가 1:2의 비율로 줄어든다(flex-shrink 1, 2. 최소 3em, 2em).
    @MainActor
    static func ctxRow(_ line: CtxLine, avail: Double, sent: Bool) -> CtxRowBox {
        let text = line.text.count > 30 ? String(line.text.prefix(29)) + "…" : line.text
        var ct = TextMeasure.width(text, size: 12.5)
        var ca = line.addr.isEmpty ? 0 : TextMeasure.width(line.addr, size: 11.5, mono: true) + 10
        let cn = line.none.isEmpty ? 0 : TextMeasure.width(line.none, size: 11.5)
        let fixed = 22 + 5 + (ca > 0 ? 5 : 0) + (cn > 0 ? 5 + cn : 0)
        let over = fixed + ct + ca - avail
        if over > 0 {
            let w = ct + 2 * ca
            ct = max(12.5 * 3, ct - over * ct / w)
            if ca > 0 { ca = max(11.5 * 2, ca - over * 2 * ca / w) }
        }
        return CtxRowBox(line: line, text: text, ct: ct, ca: ca, cn: cn, width: fixed + ct + ca)
    }

    /// 작업 줄의 글(`WorkStrip`과 같은 것).
    static func stripStats(_ turn: Turn, tight: Bool = false) -> [String] {
        var parts = ["도구 \(turn.tools.count)회", turn.done ? turn.time : turn.stopped ? "멈춤" : turn.runningText()]
        if tight { return parts }
        if turn.done { parts.append(turn.tokens) }
        if turn.added + turn.removed > 0 { parts.append("+\(turn.added) −\(turn.removed)") }
        return parts
    }

    static func stripAct(_ turn: Turn, expanded: Bool) -> String { expanded || !turn.done ? "접기" : "펼치기" }

    /// 작업 줄의 띠: 종류 그림(15, 사이 8), 수치(가운뎃점 둘레 6), 끝의 글자를 사이 12로 늘어놓고, 띠의 너비(줄 너비 − 58 − 여백 20)를 넘으면 꺾는다.
    @MainActor
    static func stripBox(_ turn: Turn, expanded: Bool, width: Double, tight: Bool = false) -> StripBox {
        let n = Double(turn.kinds.count)
        let kindsW = n > 0 ? n * 15 + (n - 1) * 8 : 0
        let parts = stripStats(turn, tight: tight)
        let dot = TextMeasure.width("·", size: 13) + 12
        let statsW = parts.map { TextMeasure.digitsWidth($0, size: 13) }.reduce(0, +) + Double(parts.count - 1) * dot
        let actW = TextMeasure.width(stripAct(turn, expanded: expanded), size: 13)
        let limit = width - (ChatMetrics.rail - ChatMetrics.stripInset) - 20
        let items: [(Double, Double)] = [(kindsW, n > 0 ? 15 : 0), (statsW, ChatMetrics.smallBox), (actW, ChatMetrics.smallBox)]
        var frames: [CGRect] = []
        var lines: [[Int]] = [[]]
        var used = 0.0
        for (i, item) in items.enumerated() {
            let need = (lines[lines.count - 1].isEmpty ? 0 : 12) + item.0
            if !lines[lines.count - 1].isEmpty, used + need > limit + 0.5 { lines.append([i]); used = item.0 }
            else { lines[lines.count - 1].append(i); used += need }
        }
        frames = Array(repeating: .zero, count: 3)
        var y = 0.0, maxW = 0.0
        for line in lines {
            let h = line.map { items[$0].1 }.max() ?? 0
            var x = 0.0
            for i in line {
                frames[i] = CGRect(x: x, y: y + (h - items[i].1) / 2, width: items[i].0, height: items[i].1)
                x += items[i].0 + 12
            }
            maxW = max(maxW, x - 12)
            y += h + 6
        }
        return StripBox(parts: parts, kinds: frames[0], stats: frames[1], act: frames[2], size: CGSize(width: maxW + 20, height: y - 6 + 10))
    }

    /// 긴 요청의 펼침을 `full`에 적는 이름(턴 id 뒤에 붙인다)
    static let requestKey = "-request"
    /// 요청이 이 줄 수를 넘으면 접는다. 접으면 `requestPreview`줄과 「더 보기」 한 줄이 보인다(원본 `PREVIEW_HEIGHT` 240pt ≈ 본문 9.5줄).
    static let requestFoldAt = 10
    static let requestPreview = 8

    /// 요청 말풍선. 길면 접은 높이(보이는 줄 + 「더 보기」 줄), 펼치면 전부와 「접기」 줄. 셋째 값은 끝에 접기 줄이 붙을 때 보이는 줄 수.
    @MainActor
    static func requestBox(_ text: String, width: Double, open: Bool) -> (CGRect, Int, Int?) {
        let (rect, lines) = bubbleBox(text, width: width)
        guard lines > requestFoldAt else { return (rect, lines, nil) }
        let shown = open ? lines : requestPreview
        var r = rect
        r.size.height = Double(shown + 1) * ChatMetrics.lineBox + 2 * ChatMetrics.bubblePadY + 2
        return (r, lines, shown)
    }

    /// 접힌(펼친) 요청의 끝 줄 「더 보기」(「접기」) 자리. 턴의 왼쪽 위가 원점.
    static func requestToggleFrame(_ box: TurnBox) -> CGRect? {
        guard let shown = box.bubbleShown else { return nil }
        let y = box.bubble.minY + 1 + ChatMetrics.bubblePadY + Double(shown) * ChatMetrics.lineBox
        return CGRect(x: box.bubble.minX, y: y, width: box.bubble.width, height: ChatMetrics.lineBox + ChatMetrics.bubblePadY)
    }

    /// 말풍선: 오른쪽에 붙고, 글이 짧으면 글 너비만큼만 차지한다(최대 너비는 줄 너비의 78%).
    @MainActor
    static func bubbleBox(_ text: String, width: Double) -> (CGRect, Int) {
        typealias M = ChatMetrics
        let inset = 2 * M.bubblePadX + 2
        let textMax = width * M.bubbleShare - inset
        let lines = TextMeasure.lines(text, size: M.textSize, width: textMax)
        let textWidth = lines > 1 ? textMax : min(textMax, ceil(TextMeasure.width(text, size: M.textSize)))
        let rect = CGRect(x: width - textWidth - inset, y: 0, width: textWidth + inset, height: Double(lines) * M.lineBox + 2 * M.bubblePadY + 2)
        return (rect, lines)
    }

    @MainActor
    private static func runBox(_ steps: [ToolStep], width: Double, full: Set<String>, grow: (String) -> Double, running: (String) -> Bool) -> RunBox {
        var cards: [CardBox] = []
        var y = 0.0
        for step in steps {
            var card = cardBox(step, width: width - ChatMetrics.rail, top: y, full: full.contains(step.id))
            card.running = running(step.id)
            card.grow = grow(step.id)
            card.fullHeight = card.height
            card = CardBox(step: card.step, top: card.top, height: card.height * card.grow, cardHeight: card.cardHeight, headHeight: card.headHeight,
                           head: card.head, lines: card.lines, more: card.more, running: card.running, grow: card.grow, fullHeight: card.fullHeight)
            cards.append(card)
            y += card.height
        }
        return RunBox(steps: steps, cards: cards, listHeight: y, brief: steps.map(\.brief).filter { !$0.isEmpty }.joined(separator: " · "))
    }

    /// 카드 머리 줄 한 칸의 너비. 그리는 쪽(`ToolCard`)과 같은 글과 글꼴로 잰다.
    @MainActor
    static func headWidths(_ step: ToolStep) -> (name: Double, target: Double, result: Double, meta: Double) {
        let name = TextMeasure.width(step.name, size: 12, weight: .semibold)
        var target = 13 + 6 + 15.0
        for part in ToolCard.targetParts(step) {
            target += TextMeasure.width(part.text, size: 13, mono: true, weight: part.bold ? .semibold : .regular)
        }
        var result: Double
        if let added = step.added, let removed = step.removed {
            result = TextMeasure.width("+\(added) −\(removed)", size: 13) + 6 + 5 * 7 + 4 * 2
        } else {
            result = step.summary.isEmpty ? 0 : TextMeasure.width(step.summary, size: 13)
        }
        var meta = 15.0
        if step.pass != nil { meta += 84 + 8 }
        let bits = ToolCard.metaText(step)
        if !bits.isEmpty { meta += TextMeasure.width(bits, size: 12) + 8 }
        return (name, target, result, meta)
    }

    @MainActor
    private static func cardBox(_ step: ToolStep, width: Double, top: Double, full: Bool) -> CardBox {
        typealias M = ChatMetrics
        // 머리 줄: 이름, 대상, 결과, 오른쪽 끝의 시간과 표시. 넘치면 다음 줄로 넘긴다(flex-wrap, 사이 10/4).
        let inner = width - 2 - 2 * M.headPad
        let w = headWidths(step)
        var items: [(HeadItem.Kind, Double, Double)] = [(.name, w.name, 12 * 1.62), (.target, min(w.target, inner), 13 * 1.62 + 4)]
        // 결과 칸은 비어 있어도 자리를 차지한다(빈 span에도 사이 10이 붙는다).
        items.append((.result, w.result, 13 * 1.62))
        // 시간 글자가 없으면 이 칸의 높이는 표시(15)다.
        items.append((.meta, w.meta, ToolCard.metaText(step).isEmpty ? 15 : 12 * 1.62))
        var lines: [[(HeadItem.Kind, Double, Double)]] = [[]]
        var used = 0.0
        for item in items {
            let need = (lines[lines.count - 1].isEmpty ? 0 : M.headGapX) + item.1
            if !lines[lines.count - 1].isEmpty, used + need > inner + 0.5 {
                lines.append([item]); used = item.1
            } else {
                lines[lines.count - 1].append(item); used += need
            }
        }
        let lineHeights = lines.map { $0.map(\.2).max() ?? 0 }
        let content = lineHeights.reduce(0, +) + M.headGapY * Double(lines.count - 1)
        let headHeight = max(M.headMin, content)
        var head: [HeadItem] = []
        var ly = (headHeight - content) / 2
        for (i, line) in lines.enumerated() {
            var x = M.headPad
            for item in line {
                // 시간과 표시(meta)는 margin-left:auto로 줄의 오른쪽 끝에 붙는다.
                if item.0 == .meta { x = max(x, M.headPad + inner - item.1) }
                head.append(HeadItem(kind: item.0, frame: CGRect(x: x, y: ly + (lineHeights[i] - item.2) / 2, width: item.1, height: item.2)))
                x += item.1 + M.headGapX
            }
            ly += lineHeights[i] + M.headGapY
        }

        // 내용: 터미널은 내용이 있는 마지막 세 줄, 수정은 앞의 일곱 줄, 찾은 곳은 전부, 메모는 한 줄.
        let textWidth = width - 2 - 2 * M.headPad
        var shown: [(Int, Int)] = []
        var more: String?
        func measure(_ text: String) -> Int { TextMeasure.lines(text, size: M.codeSize, width: textWidth, mono: true) }
        if let out = step.out {
            let filled = Set(out.indices.filter { !out[$0].text.isEmpty }.suffix(3))
            for i in out.indices where full || filled.contains(i) { shown.append((i, measure(out[i].text))) }
            if filled.count < out.count { more = full ? "줄이기" : "전체 출력 보기 (\(out.count)줄)" }
        } else if let diff = step.diff {
            for i in diff.indices where full || i < 7 { shown.append((i, measure(diff[i].text))) }
            if diff.count > 7 { more = full ? "줄이기" : "나머지 \(diff.count - 7)줄 보기" }
        } else if let hits = step.hits {
            for (i, hit) in hits.enumerated() { shown.append((i, measure(ToolCard.hitText(hit)))) }
        } else if step.note != nil {
            shown.append((0, 1))
        }
        var body = 0.0
        if !shown.isEmpty {
            body = 1 + 2 * M.blockPad + Double(shown.map(\.1).reduce(0, +)) * M.codeBox + (more == nil ? 0 : M.moreHeight)
        }
        let cardHeight = 2 + headHeight + body
        return CardBox(
            step: step, top: top, height: M.toolTop + cardHeight + M.toolBottom, cardHeight: cardHeight,
            headHeight: headHeight, head: head, lines: shown.map { (index: $0.0, rows: $0.1) }, more: more
        )
    }
}
