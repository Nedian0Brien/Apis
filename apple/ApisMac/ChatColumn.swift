import SwiftUI

/// 대화 줄 기둥. 턴들의 자리는 `ChatLayout`이 정하고 여기서는 그 자리에 그리기만 한다.
/// 티켓이 커지는 껍데기(`ChatLayer`)와 떼어 두어 화면 구성과 작업대에서 같은 것을 쓴다(시안의 채팅 부품 `src/chat_kit`).
struct ChatColumn: View {
    let layout: ChatLayout
    var scroll = 0.0
    var viewport: Double
    /// 선 끝의 마크 상태. 입력 영역 단계 전까지 끝 자리에 둔다.
    var state: MarkState = .idle
    var hovered: ChatTarget?
    /// 캔버스에서 보고 있는 턴(`.sel`). 요청의 고리만 포인트 색이 된다.
    var selected: String?
    var expanded: (Turn) -> Bool = { _ in false }
    /// 손쉬운 사용에서 작업 줄을 눌렀을 때. 포인터의 누르기는 `ZoomModel`이 창 전체에서 받는다.
    var toggle: (String) -> Void = { _ in }
    var fades = true
    /// 선 끝의 마크를 그릴지. 대조 그림에서는 시안의 부품처럼 빼 둔다.
    var endMark = true
    /// 줄이 나타나는 움직임(새 턴을 재생할 때)
    var motion: ChatMotion?
    /// 레일 마크(선 끝의 마크)를 시각표로 그릴 때: 시각, 시작 시각, 밟을 일. 없으면 마크가 상태대로 스스로 산다.
    var railClock: Double?
    var railMood: Mood?
    var railStart = 0.0
    var railDrive: ((CreatureModel, Double) -> Void)?
    /// 요청 말풍선의 오른쪽 클릭 메뉴(되감기, 이 대화로 새 티켓, 복사). 턴 id와 고른 일을 넘긴다. nil이면 메뉴가 없다
    var requestMenu: ((String, RequestAction) -> Void)?
    /// 일하는 턴의 선이 끝날 높이(대화 줄 좌표, 마크의 가운데). 시안의 `.trail`은 마크까지만 내려온다. nil이면 턴 끝까지
    var trailEnd: Double?

    var body: some View {
        let _ = Perf.body("ChatColumn")
        let below = layout.height - scroll - viewport
        let railX = ChatMetrics.rail / 2
        let endTop = layout.height - ChatMetrics.endHeight
        // 보이는 자리 근처의 턴만 그린다. 화면 밖의 턴까지 두면 줄이 움직이는 동안 매 프레임 SwiftUI가 그 턴들을 모두 다시 훑는다(긴 티켓일수록 무겁다)
        let margin = 400.0
        let shown = layout.turns.filter { $0.top + $0.height >= scroll - margin && $0.top <= scroll + viewport + margin }
        ZStack(alignment: .topLeading) {
            // 일하는 턴의 선은 턴이 아니라 여기서 그린다. 마크를 따라 매 프레임 길이가 바뀌어도 턴은 다시 그리지 않는다
            ForEach(shown.filter(\.live)) { box in
                LiveTrail(box: box, end: trailEnd.map { $0 - box.top })
                    .offset(y: box.top - scroll)
            }
            ForEach(shown) { box in
                // 움직이는 턴만 움직임을 받는다. 나머지 턴은 내용이 그대로면 다시 그리지 않는다
                TurnView(
                    box: box, width: layout.width, expanded: expanded(box.turn), hovered: hovered, selected: box.id == selected,
                    toggle: { toggle(box.id) }, motion: motion.flatMap { $0.animating(box.id) ? $0 : nil },
                    requestMenu: requestMenu.map { f in { f(box.id, $0) } }
                )
                .equatable()
                .offset(y: box.top - scroll)
            }
            // 다음 요청에 함께 전해질 것: 받침 바로 위
            if !layout.pending.isEmpty {
                PendingNode(rows: layout.pending)
                    .offset(y: layout.pendingTop - scroll)
            }
            // 선의 끝: 입력 영역 단계 전까지 지금의 마크를 둔다(시안에서는 받침과 마크가 맡는다).
            if endMark {
                Rectangle()
                    .fill(Tok.railLine)
                    .frame(width: 1.5, height: ChatMetrics.markDrop)
                    .offset(x: railX - 0.75, y: endTop - scroll)
                CreatureView(mood: railMood ?? Mood.of(state), clock: railClock, drive: railDrive, driveStart: railStart)
                    .frame(width: ChatMetrics.mark, height: ChatMetrics.mark)
                    .background(Circle().fill(Tok.panel).padding(3))
                    .position(x: railX, y: layout.markY - scroll)
            }
        }
        .frame(width: layout.width, height: viewport, alignment: .topLeading)
        // 위나 아래로 넘친 쪽의 끝을 흐리게 지운다.
        .mask(EdgeFade(top: fades ? 28 * clamp01(scroll / 30) : 0, bottom: fades ? 36 * clamp01(below / 30) : 0).padding(.horizontal, -40))
    }
}

/// 일하는 턴의 선: 마크의 가운데에서 끝나고, 끝의 84pt는 위는 투명에서 아래는 --ch-trail로 은은하게 밝다(시안 `chat-motion.html`의 `.trail`).
/// 점과 육각형은 그 위에 놓인다. `end`(턴 좌표)가 없으면 턴 끝까지 내려온다.
struct LiveTrail: View {
    let box: TurnBox
    var end: Double?
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        let x = ChatMetrics.rail / 2
        let top = box.isFirst ? 24.0 : 0
        let bottom = max(top, end ?? box.height)
        let h = min(84, bottom - top), c = MotionTone.trail.color(scheme)
        ZStack(alignment: .topLeading) {
            Rectangle()
                .fill(Tok.railLine)
                .frame(width: 1.5, height: bottom - top)
                .offset(x: x - 0.75, y: top)
            Rectangle()
                .fill(LinearGradient(colors: [c.opacity(0), c], startPoint: .top, endPoint: .bottom))
                .frame(width: 2, height: h)
                .offset(x: x - 1, y: bottom - h)
        }
        .allowsHitTesting(false)
    }
}

/// 위쪽이나 아래쪽 끝을 지정한 높이만큼 서서히 지운다. 높이가 0이면 그대로 둔다.
struct EdgeFade: View {
    var top: Double = 0
    var bottom: Double = 0

    var body: some View {
        VStack(spacing: 0) {
            LinearGradient(colors: [.clear, .black], startPoint: .top, endPoint: .bottom)
                .frame(height: max(0, top))
            Rectangle().fill(.black)
            LinearGradient(colors: [.black, .clear], startPoint: .top, endPoint: .bottom)
                .frame(height: max(0, bottom))
        }
    }
}

/// 글 한 덩어리. 줄 높이를 CSS의 line-height와 같은 값으로 고정한다. 한글이 섞인 줄은 글꼴이 바뀌어 기본 줄 높이가 달라지기 때문이다.
struct Prose: View {
    let text: String
    let lines: Int
    let width: Double
    var color: ThemeColor = Tok.fg
    /// 코드 블록 복사 단추가 「복사함」을 보일 때 견주는 답 id
    var id = ""

    var body: some View {
        // 표가 없으면 Text 하나(전과 같다), 표가 있으면 글과 표를 쌓는다(ChatMarkdownView.swift)
        MarkdownProse(text: text, lines: lines, width: width, color: color, id: id)
    }
}

/// 요청과 사람이 답한 말의 말풍선(`.user`): 오른쪽 아래 모서리만 5, 나머지 17.
struct Bubble: View {
    let text: String
    let lines: Int
    let rect: CGRect
    var menu: ((RequestAction) -> Void)?
    /// 긴 요청: 보이는 줄 수(nil이면 접을 일 없음), 펼쳐져 있는지, 끝 줄 위에 포인터가 있는지
    var shown: Int? = nil
    var open = false
    var toggleHover = false

    var body: some View {
        let shape = UnevenRoundedRectangle(topLeadingRadius: 17, bottomLeadingRadius: 17, bottomTrailingRadius: 5, topTrailingRadius: 17)
        let textWidth = rect.width - 2 * ChatMetrics.bubblePadX - 2
        Group {
            if let shown {
                // 긴 요청: 보이는 줄만 남기고 아래를 흐리게 자른 뒤, 끝에 「더 보기」(「접기」) 줄
                VStack(alignment: .trailing, spacing: 0) {
                    Prose(text: text, lines: lines, width: textWidth)
                        .frame(width: textWidth, height: Double(shown) * ChatMetrics.lineBox, alignment: .top)
                        .clipped()
                        .mask(LinearGradient(stops: open ? [.init(color: .black, location: 0), .init(color: .black, location: 1)]
                                             : [.init(color: .black, location: 0.7), .init(color: .black.opacity(0), location: 1)],
                                             startPoint: .top, endPoint: .bottom))
                    HStack(spacing: 4) {
                        Text(open ? "접기" : "더 보기 · \(lines)줄")
                        Image(systemName: open ? "chevron.up" : "chevron.down").font(.system(size: 10, weight: .semibold))
                    }
                    .font(.system(size: ChatMetrics.smallSize, weight: .medium))
                    .foregroundStyle(Tok.accentText)
                    .opacity(toggleHover ? 1 : 0.85)
                    .frame(height: ChatMetrics.lineBox)
                    .accessibilityElement(children: .combine)
                    .accessibilityAddTraits(.isButton)
                }
                .frame(width: textWidth)
            } else {
                Prose(text: text, lines: lines, width: textWidth)
            }
        }
            .frame(width: rect.width, height: rect.height)
            .background(shape.fill(Tok.bubble))
            .overlay(shape.strokeBorder(Tok.bubbleLine, lineWidth: 1))
            .contentShape(shape)
            .contextMenu {
                if let menu {
                    Button("이 요청 앞으로 되감기") { menu(.rewind) }
                    Button("이 요청 앞으로 되감기(파일도)") { menu(.rewindFiles) }
                    Divider()
                    Button("이 대화를 이어받는 새 티켓…") { menu(.fork) }
                    Button("요청 복사") { menu(.copy) }
                }
            }
            .offset(x: rect.minX, y: rect.minY)
    }
}

/// 요청 말풍선 메뉴의 일
enum RequestAction { case rewind, rewindFiles, fork, copy }

/// 턴 하나. 위에서부터 요청, 작업 줄, 과정, 답이 세로 선 하나 위에 놓인다.
struct TurnView: View, Equatable {
    /// 내용·폭·펼침·이 턴에 걸린 포인터·고름이 같고 움직이지 않으면 같은 그림이다(누르기 함수는 견주지 않는다)
    nonisolated static func == (a: TurnView, b: TurnView) -> Bool {
        a.motion == nil && b.motion == nil && a.box == b.box && a.width == b.width && a.expanded == b.expanded && a.selected == b.selected
            && a.hoverHere == b.hoverHere
    }
    private nonisolated var hoverHere: ChatTarget? { hovered?.turnID == box.id ? hovered : nil }

    let box: TurnBox
    let width: Double
    let expanded: Bool
    let hovered: ChatTarget?
    let selected: Bool
    var toggle: () -> Void = {}
    var motion: ChatMotion?
    var requestMenu: ((RequestAction) -> Void)?
    @Environment(\.colorScheme) private var scheme

    private typealias M = ChatMetrics
    private var railX: Double { M.rail / 2 }
    private var messageWidth: Double { min(M.messageMax, width - M.rail) }
    /// 꺾쇠나 작업 줄에 포인터가 있다.
    private var lit: Bool { hovered?.turnID == box.id }
    private var onBracket: Bool { hovered == .bracket(box.id) }
    private var moreHover: String? { if case .more(let id) = hovered { id } else { nil } }
    private var jumpHover: String? { if case .jump(let id) = hovered { id } else { nil } }

    var body: some View {
        let _ = Perf.body("TurnView")
        ZStack(alignment: .topLeading) {
            rail

            RingNode(edge: selected ? Tok.accentText : Tok.dim).position(x: railX, y: M.ringDrop)
            let up = motion?.rise(box.id) ?? (opacity: 1, y: 0)
            Bubble(text: box.turn.request, lines: box.bubbleLines, rect: box.bubble, menu: requestMenu,
                   shown: box.bubbleShown, open: box.bubbleOpen, toggleHover: moreHover == box.id + ChatLayout.requestKey)
                .opacity(up.opacity).offset(y: up.y)
            // 요청과 함께 전해진 줄: 말풍선 아래에 오른쪽으로 붙는다
            if !box.under.isEmpty {
                VStack(alignment: .trailing, spacing: 1) {
                    ForEach(box.under, id: \.self) { CtxRowView(row: $0) }
                }
                .frame(width: width - M.rail, alignment: .trailing)
                .offset(x: M.rail, y: box.bubble.maxY + 4)
                .opacity(up.opacity)
            }

            WorkStrip(turn: box.turn, strip: box.strip, expanded: expanded, workHover: hovered == .work(box.id), lit: lit, toggle: toggle)
                .offset(x: M.rail - M.stripInset, y: box.workTop + (box.workHeight - box.strip.size.height) / 2)

            if box.open > 0 { process }

            if let answer = box.turn.answer {
                let id = box.id + "-answer"
                ZStack(alignment: .topLeading) {
                    LandingDot(size: 9, color: Tok.accent, since: motion?.landAge(id, words: answer.split(separator: " ").count))
                        .position(x: railX, y: M.answerDotDrop)
                    said(id, answer, lines: box.answerLines, color: Tok.fg)
                        .offset(x: M.rail, y: M.answerTop)
                }
                .frame(width: width, height: box.answerFull, alignment: .topLeading)
                .frame(height: box.answerHeight, alignment: .top)
                .clipIf(box.answerGrow < 1)
                .offset(y: box.answerTop)
            }

        }
        .frame(width: width, height: box.fullHeight, alignment: .topLeading)
        .frame(height: box.height, alignment: .top)
        .clipIf(box.grow < 1)
    }

    private func said(_ id: String, _ text: String, lines: Int, color: ThemeColor) -> some View {
        Said(id: id, text: text, lines: lines, width: messageWidth, color: color, motion: motion)
    }

    /// 세로 선은 첫 요청의 고리 위(24)에서 끝까지 끊기지 않는다. 과정이 접힌 턴에서는 선 왼쪽의 꺾쇠가 요청의 고리와 답의 점을 잇고, 펼치면 사라진다.
    /// 꺾쇠에 포인터를 올리면 누르는 자리 두 조각에 옅은 바탕이 깔린다.
    @ViewBuilder
    private var rail: some View {
        // 일하는 턴의 선은 `LiveTrail`이 마크까지만 그린다
        if !box.live {
            Rectangle()
                .fill(Tok.railLine)
                .frame(width: 1.5, height: max(0, box.height - (box.isFirst ? 24 : 0)))
                .offset(x: railX - 0.75, y: box.isFirst ? 24 : 0)
        }
        if box.foldable, box.open < 1 {
            if onBracket {
                UnevenRoundedRectangle(topLeadingRadius: 8, topTrailingRadius: 8)
                    .fill(Tok.hover)
                    .frame(width: box.hitUpper.width, height: box.hitUpper.height)
                    .offset(x: box.hitUpper.minX, y: box.hitUpper.minY)
                UnevenRoundedRectangle(bottomLeadingRadius: 8, bottomTrailingRadius: 8)
                    .fill(Tok.hover)
                    .frame(width: box.hitLower.width, height: box.hitLower.height)
                    .offset(x: box.hitLower.minX, y: box.hitLower.minY)
            }
            FoldBracket(top: M.ringDrop, bottom: box.answerTop + M.answerDotDrop)
                .stroke(lit ? Tok.accentText : Tok.bracket, lineWidth: 1.5)
                .animation(lit ? nil : .easeOut(duration: 0.15), value: lit)
                .opacity(1 - box.open)
        }
    }

    /// 과정. 줄은 다 보였을 때의 자리에 두고, 보이는 높이만큼만 잘라 낸다. 접혀 있을수록 흐리고 8pt 위에 있다.
    private var process: some View {
        ZStack(alignment: .topLeading) {
            ForEach(box.rows) { row in
                // 움직이는 줄만 움직임을 받는다(실행 중인 도구는 빛이 지나가므로 늘). 나머지 줄은 내용이 그대로면 다시 그리지 않는다
                ProcessRow(
                    row: row, width: width, spread: box.fold.spread,
                    moreHover: moreHover.flatMap { id in row.cardIDs.contains(id) ? id : nil },
                    jumpHover: jumpHover.flatMap { id in row.cardIDs.contains(id) ? id : nil },
                    motion: motion.flatMap { $0.moving(row.motionIDs) || row.running ? $0 : nil }
                )
                .equatable()
                .frame(height: row.height, alignment: .top)
                .clipIf(row.grow < 1)
                .offset(y: row.top)
            }
        }
        .frame(width: width, height: box.processHeight, alignment: .topLeading)
        .frame(height: box.processHeight * box.open, alignment: .top)
        .clipped()
        .opacity(box.open)
        .offset(y: box.processTop - M.foldRise * (1 - box.open))
    }
}

/// 과정 안의 한 줄(말, 사람이 답한 말, 이어서 쓴 도구). 움직이지 않고 내용·폭·펼침·포인터가 같으면 다시 그리지 않는다.
struct ProcessRow: View, Equatable {
    nonisolated static func == (a: ProcessRow, b: ProcessRow) -> Bool {
        a.motion == nil && b.motion == nil && a.row == b.row && a.width == b.width && a.spread == b.spread
            && a.moreHover == b.moreHover && a.jumpHover == b.jumpHover
    }

    let row: RowBox
    let width: Double
    let spread: Double
    let moreHover: String?
    let jumpHover: String?
    let motion: ChatMotion?

    private typealias M = ChatMetrics

    var body: some View {
        let _ = Perf.body("ProcessRow")
        let railX = M.rail / 2, messageWidth = min(M.messageMax, width - M.rail)
        switch row.content {
        case .say(let text, let lines):
            ZStack(alignment: .topLeading) {
                LandingDot(size: 7, color: Tok.dim, since: motion?.landAge(row.id, words: text.split(separator: " ").count))
                    .position(x: railX, y: M.dotDrop)
                Said(id: row.id, text: text, lines: lines, width: messageWidth, color: Tok.sub, motion: motion)
                    .offset(x: M.rail, y: M.sayTop)
            }
            .frame(width: width, height: row.fullHeight, alignment: .topLeading)
        case .user(let text, let bubble, let lines):
            let up = motion?.rise(row.id) ?? (opacity: 1, y: 0)
            ZStack(alignment: .topLeading) {
                RingNode().position(x: railX, y: M.ringDrop)
                Bubble(text: text, lines: lines, rect: bubble).opacity(up.opacity).offset(y: up.y)
            }
            .frame(width: width, height: row.fullHeight, alignment: .topLeading)
        case .run(let run):
            ToolRun(run: run, spread: spread, width: width, moreHover: moreHover, jumpHover: jumpHover, motion: motion)
        }
    }
}

/// 마크의 말: 낱말마다 나타나는 동안은 낱말을 늘어놓고, 다 나타나면 보통의 글로 둔다.
struct Said: View {
    let id: String
    let text: String
    let lines: Int
    let width: Double
    let color: ThemeColor
    let motion: ChatMotion?

    var body: some View {
        let _ = Perf.body("Said")
        if let motion, motion.revealing(id, words: text.split(separator: " ").count) {
            WordReveal(text: text, width: width, color: color) { motion.word(id, $0) }
                .frame(width: width, height: Double(lines) * ChatMetrics.lineBox, alignment: .topLeading)
        } else {
            Prose(text: text, lines: lines, width: width, color: color, id: id)
                .contextMenu { SaidMenu(text: text) }
        }
    }
}

/// 답의 오른쪽 클릭 메뉴: 마크다운 원문, 글만, 코드 블록 하나씩 복사
struct SaidMenu: View {
    let text: String

    var body: some View {
        Button("답 복사(마크다운)") { Self.copy(text) }
        Button("글만 복사") { Self.copy(Self.plain(text)) }
        let blocks = Self.codeBlocks(text)
        if !blocks.isEmpty {
            Divider()
            ForEach(blocks.indices, id: \.self) { n in
                let b = blocks[n]
                Button("코드 복사" + (blocks.count > 1 ? " \(n + 1)" : "") + (b.lang.isEmpty ? "" : " · \(b.lang)") + " — " + TimelineMapper.firstLine(b.code, limit: 32)) { Self.copy(b.code) }
            }
        }
    }

    static func copy(_ s: String) {
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(s, forType: .string)
    }

    /// ``` 울타리로 감싼 코드 블록들(언어 이름과 본문)
    static func codeBlocks(_ text: String) -> [(lang: String, code: String)] {
        var out: [(String, String)] = [], lang = "", body: [Substring] = [], open = false
        for line in text.split(separator: "\n", omittingEmptySubsequences: false) {
            let t = line.trimmingCharacters(in: .whitespaces)
            if t.hasPrefix("```") {
                if open { out.append((lang, body.joined(separator: "\n"))); body = []; open = false }
                else { lang = String(t.dropFirst(3)).trimmingCharacters(in: .whitespaces); open = true }
            } else if open { body.append(line) }
        }
        if open, !body.isEmpty { out.append((lang, body.joined(separator: "\n"))) }
        return out
    }

    /// 마크다운 표시를 벗긴 글
    static func plain(_ text: String) -> String {
        let opts = AttributedString.MarkdownParsingOptions(interpretedSyntax: .inlineOnlyPreservingWhitespace)
        return (try? AttributedString(markdown: text, options: opts)).map { String($0.characters) } ?? text
    }
}

/// 접힌 턴의 꺾쇠(`.req::after`, `.work::after`, `.answer::after`를 이어 붙인 것).
/// 선 가운데에서 16.5 왼쪽에 선다. 위 팔은 고리의 가운데 높이에서 11.5, 아래 팔은 점의 가운데 높이에서 12 뻗고, 모서리는 5다.
/// 팔의 끝은 고리와 점의 바탕색 띠(3pt)가 덮는다.
struct FoldBracket: Shape {
    let top: Double
    let bottom: Double

    func path(in rect: CGRect) -> Path {
        let left = ChatMetrics.rail / 2 - ChatMetrics.bracketLeft
        let x = left + 0.75, r = 5 - 0.75
        let yTop = top, yBottom = bottom
        var path = Path()
        path.move(to: CGPoint(x: left + 11.5, y: yTop))
        path.addArc(tangent1End: CGPoint(x: x, y: yTop), tangent2End: CGPoint(x: x, y: yTop + r), radius: r)
        path.addArc(tangent1End: CGPoint(x: x, y: yBottom), tangent2End: CGPoint(x: x + r, y: yBottom), radius: r)
        path.addLine(to: CGPoint(x: left + 12, y: yBottom))
        return path
    }
}

/// 이어서 쓴 도구들. 묶은 줄(사이에 한 말 단계)과 카드(과정 전부)가 위아래로 놓여 함께 접히고 열린다(`.fold.pk`, `.fold.ls`).
struct ToolRun: View {
    let run: RunBox
    let spread: Double
    let width: Double
    var moreHover: String?
    var jumpHover: String?
    var motion: ChatMotion?

    private typealias M = ChatMetrics

    var body: some View {
        let packShown = M.packHeight * (1 - spread)
        ZStack(alignment: .topLeading) {
            if spread < 1 {
                pack
                    .frame(width: width, height: M.packHeight, alignment: .topLeading)
                    .frame(height: packShown, alignment: .top)
                    .clipped()
                    .opacity(1 - spread)
            }
            if spread > 0 {
                list
                    .frame(width: width, height: run.listHeight, alignment: .topLeading)
                    .frame(height: run.listHeight * spread, alignment: .top)
                    .clipped()
                    .opacity(spread)
                    .offset(y: packShown)
            }
        }
        .frame(width: width, alignment: .topLeading)
    }

    /// 묶은 도구 줄(`.pack`): 작은 육각형과 결과를 한 줄에. 위 2, 아래 16.
    private var pack: some View {
        HStack(spacing: M.headGapX) {
            ForEach(Array(run.steps.enumerated()), id: \.offset) { _, step in
                HexBadge(icon: step.kind.rawValue, width: 22, height: 24, iconSize: 11)
            }
            Text(run.brief)
                .font(.system(size: M.smallSize))
                .foregroundStyle(Tok.muted)
                .lineLimit(1)
                .frame(height: M.smallBox)
        }
        .fixedSize()
        .frame(height: 24)
        .offset(x: M.rail, y: 2)
    }

    /// 도구마다 카드 하나(`[data-style="b"] .tool`). 선 위의 육각형은 그 도구의 색, 실패하면 벽돌색이다.
    private var list: some View {
        ZStack(alignment: .topLeading) {
            ForEach(run.cards) { card in
                let step = card.step, id = card.id
                let k = motion?.enter(id) ?? 1
                ZStack(alignment: .topLeading) {
                    // 선 위 육각형: 실행하는 동안 벌어져 있고(꼭짓점마다 스프링) 끝나면 닫히며 물결이 퍼진다
                    RailHex(
                        icon: step.kind.rawValue,
                        scales: motion?.hexVertices(id, running: card.running) ?? Array(repeating: card.running ? 1.14 : 1, count: 6),
                        edge: step.ok ? Tok.nodeLine : Tok.minus,
                        ink: step.ok ? step.kind.tint : Tok.minus,
                        draw: motion?.iconDraw(id) ?? 1,
                        ripple: ChatMotion.ripple(motion?.landed[id].map { motion!.now - $0 })
                    )
                    .offset(x: M.rail / 2 - 15, y: M.hexTop)
                    ToolCard(card: card, width: width - M.rail, moreHover: card.id == moreHover, jumpHover: card.id == jumpHover,
                             running: card.running, shown: card.running ? 0 : (motion?.result(id) ?? 1), now: motion?.now ?? 0)
                        .opacity(k)
                        .blur(radius: 5 * (1 - k))
                        .offset(x: M.rail - 8 * (1 - k), y: M.toolTop)
                }
                .frame(width: width, height: card.fullHeight, alignment: .topLeading)
                .frame(height: card.height, alignment: .top)
                .clipIf(card.grow < 1)
                .offset(y: card.top)
            }
        }
    }
}

/// 작업 줄: 그 턴에서 쓴 도구의 종류, 도구 횟수 · 걸린 시간 · 토큰 · 바뀐 줄, 끝의 「접기」「펼치기」.
/// 누른 자리는 `ZoomModel`이 창 전체에서 받아 찾는다. 여기서는 손쉬운 사용의 누르기만 받는다.
struct WorkStrip: View {
    let turn: Turn
    /// 띠 안의 자리. 좁으면 끝의 글자나 수치가 다음 줄로 넘어간다.
    let strip: StripBox
    let expanded: Bool
    /// 작업 줄 위에 포인터가 있다(끝의 글자가 진해진다).
    let workHover: Bool
    /// 작업 줄이나 꺾쇠 위에 포인터가 있다(바탕이 깔리고 글자가 밝아진다).
    let lit: Bool
    var toggle: () -> Void = {}

    var body: some View {
        let parts = strip.parts
        ZStack(alignment: .topLeading) {
            HStack(spacing: 8) {
                ForEach(turn.kinds, id: \.self) { kind in
                    ChatGlyph(name: kind.rawValue, size: 15).foregroundStyle(Tok.dim)
                }
            }
            .offset(x: strip.kinds.minX, y: strip.kinds.minY)
            HStack(spacing: 0) {
                ForEach(Array(parts.enumerated()), id: \.offset) { i, part in
                    if i > 0 { separator }
                    if part.hasPrefix("+"), turn.added + turn.removed > 0, i == parts.count - 1 {
                        Text("\(Text("+\(turn.added)").foregroundStyle(Tok.plus)) \(Text("−\(turn.removed)").foregroundStyle(Tok.minus))")
                    } else if i == 1, !turn.done, !turn.stopped, turn.started != nil {
                        // 걸린 시간은 초마다 다시 그린다. 자리는 잴 때의 자릿수만큼 잡혀 있다
                        TimelineView(.periodic(from: .now, by: 1)) { context in Text(turn.runningText(at: context.date)) }
                    } else {
                        Text(part)
                    }
                }
            }
            .font(.system(size: ChatMetrics.smallSize).monospacedDigit())
            .foregroundStyle(lit ? Tok.sub : Tok.muted)
            .frame(height: ChatMetrics.smallBox)
            .fixedSize()
            .offset(x: strip.stats.minX, y: strip.stats.minY)
            Text(ChatLayout.stripAct(turn, expanded: expanded))
                .foregroundStyle(Tok.accentText)
                .opacity(workHover ? 1 : 0.85)
                .frame(height: ChatMetrics.smallBox)
                .fixedSize()
                .offset(x: strip.act.minX, y: strip.act.minY)
        }
        .font(.system(size: ChatMetrics.smallSize))
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .frame(width: strip.size.width, height: strip.size.height, alignment: .topLeading)
        .background(Tok.hover.opacity(lit ? 1 : 0), in: RoundedRectangle(cornerRadius: 8))
        // 포인터를 올리면 바로 밝아지고, 떠나면 0.15초에 걸쳐 돌아간다.
        .animation(lit ? nil : .easeOut(duration: 0.15), value: lit)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
        .accessibilityValue(expanded ? "과정 펼쳐짐" : "과정 접힘")
        .accessibilityAction { toggle() }
    }

    private var separator: some View {
        Text("·").foregroundStyle(Tok.bracket).padding(.horizontal, 6)
    }
}


extension View {
    /// 새로 놓인 줄이 열리는 동안만 잘라 낸다(다 열리면 물결과 흐림이 줄 밖으로 나가도 된다).
    @ViewBuilder func clipIf(_ on: Bool) -> some View {
        if on { self.clipped() } else { self }
    }
}

/// 말을 쓴 자리에 놓이는 점. 다 쓰면 0.3배에서 커지며 놓이고 물결이 한 번 퍼진다(since: 놓인 뒤의 초, 없으면 처음부터 있던 점).
struct LandingDot: View {
    let size: Double
    let color: ThemeColor
    let since: Double?

    var body: some View {
        let land = ChatMotion.landing(since)
        ZStack {
            if let r = ChatMotion.ripple(since) {
                Circle().strokeBorder(MotionTone.wave, lineWidth: 1.5)
                    .frame(width: size + 3, height: size + 3)
                    .scaleEffect(r.scale).opacity(r.opacity)
            }
            DotNode(size: size, color: color).scaleEffect(land.scale).opacity(land.opacity)
        }
        .frame(width: size + 6, height: size + 6)
    }
}

/// 선 위 도구의 육각형(꼭짓점마다 크기가 다르다): 바탕(패널색, 지나가는 선을 끊음), 물결, 얼굴, 선으로 그려지는 도구 그림.
struct RailHex: View {
    let icon: String
    let scales: [Double]
    var edge: ThemeColor = Tok.nodeLine
    var ink: ThemeColor = Tok.nodeFg
    var draw = 1.0
    var ripple: (scale: Double, opacity: Double)?
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        Canvas { ctx, size in
            let pts = HexShape.points.enumerated().map { i, p in CGPoint(x: 15 + (p.x - 15) * scales[i], y: 16.5 + (p.y - 16.5) * scales[i]) }
            var hex = Path(); hex.addLines(pts); hex.closeSubpath()
            ctx.fill(hex, with: .color(Tok.panel.color(scheme)))
            ctx.stroke(hex, with: .color(Tok.panel.color(scheme)), style: StrokeStyle(lineWidth: 7, lineJoin: .round))
            if let r = ripple {
                // transform-box: fill-box → 육각형의 상자 가운데를 기준으로 커진다
                let b = hex.boundingRect
                var g = ctx
                g.translateBy(x: b.midX, y: b.midY); g.scaleBy(x: r.scale, y: r.scale); g.translateBy(x: -b.midX, y: -b.midY)
                g.opacity = r.opacity
                g.stroke(hex, with: .color(MotionTone.wave.color(scheme)), lineWidth: 1.5)
            }
            ctx.fill(hex, with: .color(Tok.node.color(scheme)))
            ctx.stroke(hex, with: .color(edge.color(scheme)), style: StrokeStyle(lineWidth: 1.5, lineJoin: .round))
            var c = ctx
            c.translateBy(x: 8, y: 9.5); c.scaleBy(x: 14 / 24, y: 14 / 24)
            c.stroke(SVGPath.path(ChatIcon.d(icon)).trimmedPath(from: 0, to: draw), with: .color(ink.color(scheme)),
                     style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
        }
        .frame(width: 30, height: 33)
        .allowsHitTesting(false)
    }
}
