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

    var body: some View {
        let below = layout.height - scroll - viewport
        let railX = ChatMetrics.rail / 2
        let endTop = layout.height - ChatMetrics.endHeight
        ZStack(alignment: .topLeading) {
            ForEach(layout.turns) { box in
                TurnView(
                    box: box, width: layout.width, expanded: expanded(box.turn), hovered: hovered, selected: box.id == selected,
                    toggle: { toggle(box.id) }
                )
                .offset(y: box.top - scroll)
            }
            // 선의 끝: 입력 영역 단계 전까지 지금의 마크를 둔다(시안에서는 받침과 마크가 맡는다).
            if endMark {
                Rectangle()
                    .fill(Tok.railLine)
                    .frame(width: 1.5, height: ChatMetrics.markDrop)
                    .offset(x: railX - 0.75, y: endTop - scroll)
                ApisMark(state: state)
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

    var body: some View {
        Text(text)
            .font(.system(size: ChatMetrics.textSize))
            .lineHeight(.exact(points: ChatMetrics.lineBox))
            .foregroundStyle(color)
            .fixedSize(horizontal: lines == 1, vertical: true)
            .offset(y: ChatMetrics.textDrop)
            .frame(width: width, height: Double(lines) * ChatMetrics.lineBox, alignment: .topLeading)
    }
}

/// 요청과 사람이 답한 말의 말풍선(`.user`): 오른쪽 아래 모서리만 5, 나머지 17.
struct Bubble: View {
    let text: String
    let lines: Int
    let rect: CGRect

    var body: some View {
        let shape = UnevenRoundedRectangle(topLeadingRadius: 17, bottomLeadingRadius: 17, bottomTrailingRadius: 5, topTrailingRadius: 17)
        Prose(text: text, lines: lines, width: rect.width - 2 * ChatMetrics.bubblePadX - 2)
            .frame(width: rect.width, height: rect.height)
            .background(shape.fill(Tok.bubble))
            .overlay(shape.strokeBorder(Tok.bubbleLine, lineWidth: 1))
            .offset(x: rect.minX, y: rect.minY)
    }
}

/// 턴 하나. 위에서부터 요청, 작업 줄, 과정, 답이 세로 선 하나 위에 놓인다.
struct TurnView: View {
    let box: TurnBox
    let width: Double
    let expanded: Bool
    let hovered: ChatTarget?
    let selected: Bool
    var toggle: () -> Void = {}

    private typealias M = ChatMetrics
    private var railX: Double { M.rail / 2 }
    private var messageWidth: Double { min(M.messageMax, width - M.rail) }
    /// 꺾쇠나 작업 줄에 포인터가 있다.
    private var lit: Bool { hovered?.turnID == box.id }
    private var onBracket: Bool { hovered == .bracket(box.id) }
    private var moreHover: String? { if case .more(let id) = hovered { id } else { nil } }

    var body: some View {
        ZStack(alignment: .topLeading) {
            rail

            RingNode(edge: selected ? Tok.accentText : Tok.dim).position(x: railX, y: M.ringDrop)
            Bubble(text: box.turn.request, lines: box.bubbleLines, rect: box.bubble)

            WorkStrip(turn: box.turn, strip: box.strip, expanded: expanded, workHover: hovered == .work(box.id), lit: lit, toggle: toggle)
                .offset(x: M.rail - M.stripInset, y: box.workTop + (box.workHeight - box.strip.size.height) / 2)

            if box.open > 0 { process }

            if let answer = box.turn.answer {
                DotNode().position(x: railX, y: box.answerTop + M.answerDotDrop)
                Prose(text: answer, lines: box.answerLines, width: messageWidth)
                    .offset(x: M.rail, y: box.answerTop + M.answerTop)
            }
        }
        .frame(width: width, height: box.height, alignment: .topLeading)
    }

    /// 세로 선은 첫 요청의 고리 위(24)에서 끝까지 끊기지 않는다. 과정이 접힌 턴에서는 선 왼쪽의 꺾쇠가 요청의 고리와 답의 점을 잇고, 펼치면 사라진다.
    /// 꺾쇠에 포인터를 올리면 누르는 자리 두 조각에 옅은 바탕이 깔린다.
    @ViewBuilder
    private var rail: some View {
        Rectangle()
            .fill(Tok.railLine)
            .frame(width: 1.5, height: max(0, box.height - (box.isFirst ? 24 : 0)))
            .offset(x: railX - 0.75, y: box.isFirst ? 24 : 0)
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
                switch row.content {
                case .say(let text, let lines):
                    DotNode(size: 7, color: Tok.dim).position(x: railX, y: row.top + M.dotDrop)
                    Prose(text: text, lines: lines, width: messageWidth, color: Tok.sub)
                        .offset(x: M.rail, y: row.top + M.sayTop)
                case .user(let text, let bubble, let lines):
                    RingNode().position(x: railX, y: row.top + M.ringDrop)
                    Bubble(text: text, lines: lines, rect: bubble.offsetBy(dx: 0, dy: row.top))
                case .run(let run):
                    ToolRun(run: run, spread: box.fold.spread, width: width, moreHover: moreHover)
                        .offset(y: row.top)
                }
            }
        }
        .frame(width: width, height: box.processHeight, alignment: .topLeading)
        .frame(height: box.processHeight * box.open, alignment: .top)
        .clipped()
        .opacity(box.open)
        .offset(y: box.processTop - M.foldRise * (1 - box.open))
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
                let step = card.step
                HexBadge(
                    icon: step.kind.rawValue,
                    edge: step.ok ? Tok.nodeLine : Tok.minus,
                    ink: step.ok ? step.kind.tint : Tok.minus
                )
                .offset(x: M.rail / 2 - 15, y: card.top + M.hexTop)
                ToolCard(card: card, width: width - M.rail, moreHover: card.id == moreHover)
                    .offset(x: M.rail, y: card.top + M.toolTop)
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
        let parts = ChatLayout.stripStats(turn)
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
