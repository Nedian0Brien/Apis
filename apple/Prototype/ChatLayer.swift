import SwiftUI

/// 고른 티켓의 틀. 확대 값 0에서는 칸반의 티켓과 같은 자리, 같은 모습이고 1에서 창을 채운다.
struct ChatLayer: View {
    let model: ZoomModel
    let zoom: Double
    let size: CGSize
    /// 그릴 시각. 접고 펼치는 값이 이 시각으로 정해진다.
    let now: Date
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        let ticket = model.ticket
        let metrics = KanbanMetrics(size: size)
        let place = model.position(of: ticket)
        let card = metrics.cardFrame(column: place.column, row: place.row)
        let grow = smooth(zoom)                       // 0~1 구간: 티켓이 창으로 커진다
        let frame = CGRect(
            x: lerp(card.minX, 0, grow), y: lerp(card.minY, 0, grow),
            width: lerp(card.width, size.width, grow), height: lerp(card.height, size.height, grow)
        )
        let columnWidth = ChatMetrics.columnWidth(size)
        // 머리글은 처음에는 칸반과 같은 배율로 커지다가 제 크기에 닿으면 멈춘다. 그래야 커지는 티켓이 이웃 카드와 같은 크기로 보인다.
        // 기둥 자리로 옮겨 가는 것은 칸반이 사라진 뒤에 한다.
        let scale = frame.width / card.width
        let shift = smooth((grow - 0.4) / 0.6)
        let pad = lerp(min(14 * scale, 44), ChatMetrics.columnX(size), shift)
        let topPad = min(14 * scale, ChatMetrics.topPad)
        let markSize = min(28 * scale, ChatMetrics.markSize)
        let radius = lerp(14, 0, grow)
        let titleBlock = min(35.5 * scale, ChatMetrics.titleBlock)
        let titleSize = min(15 * scale, 24)
        let repoSize = min(12 * scale, 13.5)
        let headerHeight = max(markSize, titleBlock)
        let headerBottom = topPad + headerHeight + lerp(12, ChatMetrics.headerGap, grow)
        let layout = model.layout(in: size, at: now)
        let viewport = ChatMetrics.viewport(size)
        let scroll = model.scroll(for: layout, viewport: viewport)

        ZStack(alignment: .topLeading) {
            RoundedRectangle(cornerRadius: radius).fill(Theme.card)
            RoundedRectangle(cornerRadius: radius)
                .fill(LinearGradient(
                    stops: [.init(color: Theme.panelTop.color(scheme), location: 0), .init(color: Theme.panel.color(scheme), location: 1)],
                    startPoint: .top, endPoint: UnitPoint(x: 0.5, y: 160 / max(160, frame.height))
                ))
                .opacity(grow)
            RoundedRectangle(cornerRadius: radius).strokeBorder(Theme.line, lineWidth: 1).opacity(1 - grow)

            HStack(spacing: min(10 * scale, 16)) {
                ApisMark(state: ticket.state)
                    .frame(width: markSize, height: markSize)
                VStack(alignment: .leading, spacing: 2) {
                    Text(ticket.title)
                        .font(.system(size: titleSize, weight: .semibold))
                        .foregroundStyle(Theme.text)
                        .lineLimit(1)
                    Text(ticket.repo)
                        .font(.system(size: repoSize))
                        .foregroundStyle(Theme.muted)
                }
            }
            .frame(width: max(40, frame.width - 2 * pad), height: headerHeight, alignment: .leading)
            .offset(x: pad, y: topPad)

            // 칸반에서 보이던 마지막 한 줄. 커지는 동안 먼저 사라진다.
            Text(ticket.lastLine)
                .font(.system(size: 12.5 * min(scale, 1.6)))
                .foregroundStyle(Theme.secondary)
                .lineLimit(2)
                .frame(width: (card.width - 28) * min(scale, 1.6), alignment: .leading)
                .offset(x: pad, y: topPad + headerHeight + 12 * min(scale, 1.6))
                .opacity(1 - smooth(grow * 3))

            TurnList(
                layout: layout, width: columnWidth, viewport: viewport, scroll: scroll, state: ticket.state,
                hovered: model.hoveredTurn, expanded: { model.expanded($0) }, toggle: { model.toggle(turn: $0, in: size) }
            )
                .frame(width: columnWidth, height: viewport, alignment: .topLeading)
                .offset(x: pad, y: headerBottom)
                .opacity(smooth((grow - 0.45) / 0.55))
        }
        .frame(width: frame.width, height: frame.height, alignment: .topLeading)
        .clipShape(RoundedRectangle(cornerRadius: radius))
        .contentShape(RoundedRectangle(cornerRadius: radius))
        .onTapGesture { if zoom < 0.5 { model.snap(to: 1) } }
        .offset(x: frame.minX, y: frame.minY)
    }
}

/// 턴 목록. 자리는 `ChatLayout`이 정하고 여기서는 그 자리에 그리기만 한다.
struct TurnList: View {
    let layout: ChatLayout
    let width: Double
    let viewport: Double
    let scroll: Double
    let state: MarkState
    let hovered: String?
    let expanded: (Turn) -> Bool
    let toggle: (String) -> Void

    var body: some View {
        let below = layout.height - scroll - viewport
        let railX = ChatMetrics.rail / 2
        let endTop = layout.height - ChatMetrics.endHeight
        ZStack(alignment: .topLeading) {
            ForEach(layout.turns) { box in
                TurnView(
                    box: box, width: width, expanded: expanded(box.turn), hovered: box.id == hovered,
                    toggle: { toggle(box.id) }
                )
                .offset(y: box.top - scroll)
            }
            // 선의 끝에는 언제나 로고가 있다.
            Rectangle()
                .fill(Theme.rail)
                .frame(width: 1.5, height: ChatMetrics.markDrop)
                .offset(x: railX - 0.75, y: endTop - scroll)
            ApisMark(state: state)
                .frame(width: ChatMetrics.mark, height: ChatMetrics.mark)
                .background(Circle().fill(Theme.panel).padding(3))
                .position(x: railX, y: layout.markY - scroll)
        }
        .frame(width: width, height: viewport, alignment: .topLeading)
        // 위나 아래로 넘친 쪽의 끝을 흐리게 지운다.
        .mask(EdgeFade(top: 28 * clamp01(scroll / 30), bottom: 36 * clamp01(below / 30)).padding(.horizontal, -40))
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

/// 턴 하나. 위에서부터 요청, 작업 줄, 과정, 답이 세로 선 하나 위에 놓인다.
struct TurnView: View {
    let box: TurnBox
    let width: Double
    let expanded: Bool
    let hovered: Bool
    let toggle: () -> Void

    private typealias M = ChatMetrics
    private var railX: Double { M.rail / 2 }
    private var messageWidth: Double { min(M.messageMax, width - M.rail) }

    var body: some View {
        ZStack(alignment: .topLeading) {
            rail

            RingNode().position(x: railX, y: M.ringDrop)
            bubble

            WorkStrip(turn: box.turn, expanded: expanded, hovered: hovered, foldable: box.foldable, toggle: toggle)
                .offset(x: M.rail - M.stripInset, y: box.workTop + (M.workHeight - M.stripHeight) / 2)

            if box.open > 0 { process }

            if let answer = box.turn.answer {
                DotNode().position(x: railX, y: box.answerTop + M.answerDotDrop)
                message(answer, lines: box.answerLines, color: Theme.text)
                    .offset(x: M.rail, y: box.answerTop + M.answerTop)
            }
        }
        .frame(width: width, height: box.height, alignment: .topLeading)
    }

    /// 세로 선은 첫 요청의 고리에서 끝까지 끊기지 않는다. 과정이 접힌 턴에서는 선 왼쪽의 꺾쇠가 요청의 고리와 답의 점을 잇고, 펼치면 사라진다.
    @ViewBuilder
    private var rail: some View {
        segment(from: box.isFirst ? M.ringDrop : 0, to: box.height)
        if box.foldable, box.turn.answer != nil, box.open < 1 {
            FoldBracket()
                .stroke(Theme.bracket, lineWidth: 1.5)
                .frame(width: railX, height: box.answerTop + M.answerDotDrop - M.ringDrop)
                .offset(y: M.ringDrop)
                .opacity(1 - box.open)
        }
    }

    private func segment(from top: Double, to bottom: Double) -> some View {
        Rectangle()
            .fill(Theme.rail)
            .frame(width: 1.5, height: max(0, bottom - top))
            .offset(x: railX - 0.75, y: top)
    }

    /// 과정. 줄은 다 보였을 때의 자리에 두고, 보이는 높이만큼만 잘라 낸다. 접혀 있을수록 흐리고 8pt 위에 있다.
    private var process: some View {
        ZStack(alignment: .topLeading) {
            ForEach(box.rows) { row in
                switch row.content {
                case .say(let text, let lines):
                    DotNode(size: 7, color: Theme.dim).position(x: railX, y: row.top + M.dotDrop)
                    message(text, lines: lines, color: Theme.secondary)
                        .offset(x: M.rail, y: row.top + M.sayTop)
                case .tools(let records):
                    toolRun(records, row: row)
                }
            }
        }
        .frame(width: width, height: box.processHeight, alignment: .topLeading)
        .frame(height: box.processHeight * box.open, alignment: .top)
        .clipped()
        .opacity(box.open)
        .offset(y: box.processTop - M.foldRise * (1 - box.open))
    }

    /// 이어서 쓴 도구들. 묶여 있으면 아이콘과 결과만 한 줄로, 풀리면 도구마다 명령과 결과를 한 줄씩 보인다.
    /// 두 모습을 같은 자리에 놓고 높이로 오간다. 글이 겹쳐 보이지 않게 묶은 줄이 먼저 사라진 뒤에 풀린 줄이 나타난다.
    private func toolRun(_ records: [ToolRecord], row: RowBox) -> some View {
        let spread = box.fold.spread, step = M.toolTop + M.codeHeight + M.rowBottom
        return ZStack(alignment: .topLeading) {
            if spread < 1 {
                HStack(spacing: 10) {
                    ForEach(records) { MiniHex(kind: $0.kind) }
                    Text(records.map(\.result).joined(separator: " · "))
                        .font(.system(size: M.smallSize))
                        .foregroundStyle(Theme.muted)
                        .lineLimit(1)
                }
                .fixedSize()
                .opacity(1 - smooth(spread / 0.4))
                .offset(x: M.rail, y: M.packDrop - 12)
            }
            if spread > 0 {
                ForEach(Array(records.enumerated()), id: \.element.id) { index, record in
                    HexNode(kind: record.kind).position(x: railX, y: Double(index) * step + M.hexDrop)
                    toolLine(record).offset(x: M.rail, y: Double(index) * step + M.toolTop)
                }
                .opacity(smooth((spread - 0.4) / 0.6))
            }
        }
        .frame(width: width, height: Double(records.count) * step, alignment: .topLeading)
        .frame(height: row.height, alignment: .top)
        .clipped()
        .offset(y: row.top)
    }

    private func toolLine(_ record: ToolRecord) -> some View {
        HStack(spacing: 12) {
            Text(record.command)
                .font(.system(size: M.smallSize, design: .monospaced))
                // 브라우저는 고정폭 글꼴의 자간 보정을 하지 않는다. 그 폭에 맞춘다.
                .tracking(-0.27)
                .foregroundStyle(Theme.chipText)
                .lineLimit(1)
                .frame(height: M.smallBox)
                .padding(.horizontal, 11)
                .padding(.vertical, 6)
                .background(Theme.chip, in: RoundedRectangle(cornerRadius: 9))
                .overlay(RoundedRectangle(cornerRadius: 9).strokeBorder(Theme.chipLine, lineWidth: 1))
            Text(record.result)
                .font(.system(size: M.smallSize))
                .foregroundStyle(Theme.muted)
                .lineLimit(1)
        }
        .fixedSize()
    }

    private var bubble: some View {
        Text(box.turn.request)
            .font(.system(size: M.textSize))
            .lineHeight(.exact(points: M.lineBox))
            .foregroundStyle(Theme.text)
            .fixedSize(horizontal: box.bubbleLines == 1, vertical: true)
            .offset(y: M.textDrop)
            .frame(width: box.bubble.width - 34, alignment: .leading)
            .frame(width: box.bubble.width, height: box.bubble.height)
            .background(
                UnevenRoundedRectangle(topLeadingRadius: 17, bottomLeadingRadius: 17, bottomTrailingRadius: 5, topTrailingRadius: 17)
                    .fill(Theme.bubble)
            )
            .overlay(
                UnevenRoundedRectangle(topLeadingRadius: 17, bottomLeadingRadius: 17, bottomTrailingRadius: 5, topTrailingRadius: 17)
                    .strokeBorder(Theme.bubbleLine, lineWidth: 1)
            )
            .offset(x: box.bubble.minX, y: box.bubble.minY)
    }

    /// 줄 높이를 CSS의 line-height와 같은 값으로 고정한다. 한글이 섞인 줄은 글꼴이 바뀌어 기본 줄 높이가 달라지기 때문이다.
    private func message(_ text: String, lines: Int, color: ThemeColor) -> some View {
        Text(text)
            .font(.system(size: M.textSize))
            .lineHeight(.exact(points: M.lineBox))
            .foregroundStyle(color)
            .fixedSize(horizontal: lines == 1, vertical: true)
            .offset(y: M.textDrop)
            .frame(width: messageWidth, height: Double(lines) * M.lineBox, alignment: .leading)
    }
}

/// 작업 줄: 그 턴에서 쓴 도구의 종류, 도구 횟수, 실행 시간, 토큰, 고친 줄 수. 끝의 글자가 누르면 일어나는 일이다.
/// 누른 자리는 `ZoomModel`이 창 전체에서 받아 찾는다. 여기서는 손쉬운 사용의 누르기만 받는다.
struct WorkStrip: View {
    let turn: Turn
    let expanded: Bool
    let hovered: Bool
    let foldable: Bool
    let toggle: () -> Void

    var body: some View {
        let lit = hovered && foldable
        HStack(spacing: 12) {
            if !turn.kinds.isEmpty {
                HStack(spacing: 8) {
                    ForEach(turn.kinds, id: \.self) { kind in
                        ToolIcon(kind: kind)
                            .stroke(Theme.dim, style: StrokeStyle(lineWidth: 2.0 * 15 / 24, lineCap: .round, lineJoin: .round))
                            .frame(width: 15, height: 15)
                    }
                }
            }
            HStack(spacing: 0) {
                if !turn.tools.isEmpty {
                    Text("도구 \(turn.tools.count)회")
                    separator
                }
                Text(turn.duration)
                separator
                Text(turn.tokenCount)
                if turn.added + turn.removed > 0 {
                    separator
                    Text("\(Text("+\(turn.added)").foregroundStyle(Theme.plus)) \(Text("−\(turn.removed)").foregroundStyle(Theme.minus))")
                }
            }
            .font(.system(size: ChatMetrics.smallSize).monospacedDigit())
            .foregroundStyle(lit ? Theme.secondary : Theme.muted)
            if foldable {
                Text(expanded ? "접기" : "펼치기")
                    .foregroundStyle(Theme.accentText.opacity(lit ? 1 : 0.85))
            }
        }
        .font(.system(size: ChatMetrics.smallSize))
        .frame(height: ChatMetrics.smallBox)
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background(Theme.hover.opacity(lit ? 1 : 0), in: RoundedRectangle(cornerRadius: 8))
        .fixedSize()
        // 포인터를 올리면 바로 밝아지고, 떠나면 0.15초에 걸쳐 돌아간다.
        .animation(lit ? nil : .easeOut(duration: 0.15), value: lit)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(foldable ? .isButton : [])
        .accessibilityValue(foldable ? (expanded ? "과정 펼쳐짐" : "과정 접힘") : "")
        .accessibilityAction { if foldable { toggle() } }
    }

    private var separator: some View {
        Text("·").foregroundStyle(Theme.separator).padding(.horizontal, 6)
    }
}
