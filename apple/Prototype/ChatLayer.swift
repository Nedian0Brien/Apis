import SwiftUI

/// 고른 티켓의 틀. 확대 값 0에서는 칸반의 티켓과 같은 자리, 같은 모습이고 1에서 창을 채운다.
struct ChatLayer: View {
    let model: ZoomModel
    let zoom: Double
    let size: CGSize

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
        let layout = model.layout(in: size)
        let viewport = ChatMetrics.viewport(size)
        let scroll = model.scroll(for: layout, viewport: viewport)

        ZStack(alignment: .topLeading) {
            RoundedRectangle(cornerRadius: radius).fill(Theme.card)
            RoundedRectangle(cornerRadius: radius)
                .fill(LinearGradient(
                    stops: [.init(color: Color(hex: 0x0e0e11), location: 0), .init(color: Theme.panel, location: 1)],
                    startPoint: .top, endPoint: UnitPoint(x: 0.5, y: 160 / max(160, frame.height))
                ))
                .opacity(grow)
            RoundedRectangle(cornerRadius: radius).stroke(Theme.line, lineWidth: 1).opacity(1 - grow)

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

            TurnList(layout: layout, width: columnWidth, viewport: viewport, scroll: scroll, state: ticket.state, hovered: model.hoveredTurn)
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

    var body: some View {
        let below = layout.height - scroll - viewport
        ZStack(alignment: .topLeading) {
            ForEach(layout.turns) { box in
                TurnView(box: box, width: width, state: state, hovered: box.id == hovered)
                    .offset(y: box.top - scroll)
            }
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

/// 턴 하나: 요청 말풍선, 세로 선과 흔적, 메시지와 도구 기록, 통계 줄.
struct TurnView: View {
    let box: TurnBox
    let width: Double
    let state: MarkState
    let hovered: Bool

    private typealias M = ChatMetrics

    var body: some View {
        let railX = M.rail / 2
        let messageWidth = min(M.messageMax, width - M.rail)
        ZStack(alignment: .topLeading) {
            // 포인터를 올리면 누를 수 있는 범위가 드러난다.
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(hovered ? 0.028 : 0))
                .frame(width: width + 28, height: box.height + 20)
                .offset(x: -14, y: -10)

            bubble

            Rectangle()
                .fill(Theme.rail)
                .frame(width: 1.5, height: max(0, box.railBottom - box.railTop))
                .offset(x: railX - 0.75, y: box.railTop)

            text(box.summary, width: messageWidth)
            ForEach(box.messages) { message in
                text(message, width: messageWidth)
            }

            ForEach(box.tools) { tool in
                HStack(spacing: 12) {
                    Text(tool.record.command)
                        .font(.system(size: M.smallSize, design: .monospaced))
                        // 브라우저는 고정폭 글꼴의 자간 보정을 하지 않는다. 그 폭에 맞춘다.
                        .tracking(-0.27)
                        .foregroundStyle(Color(hex: 0xd9dce0))
                        .lineLimit(1)
                        .frame(height: M.smallBox)
                        .padding(.horizontal, 11)
                        .padding(.vertical, 6)
                        .background(Color(hex: 0x131417), in: RoundedRectangle(cornerRadius: 9))
                        .overlay(RoundedRectangle(cornerRadius: 9).strokeBorder(Color(hex: 0x25272b), lineWidth: 1))
                    Text(tool.record.result)
                        .font(.system(size: M.smallSize))
                        .foregroundStyle(Theme.muted)
                        .lineLimit(1)
                }
                .fixedSize()
                .opacity(tool.opacity)
                .offset(x: M.rail, y: tool.top)
            }

            TurnStats(turn: box.turn)
                .frame(height: M.smallBox)
                .offset(x: box.stats.x, y: box.stats.y - M.smallBox / 2)

            ForEach(box.nodes) { node in
                Group {
                    if let kind = node.tool {
                        HexNode(kind: kind)
                    } else {
                        DotNode()
                    }
                }
                .scaleEffect(node.scale)
                .position(node.center)
            }

            FoldHandle(open: box.messagesOpen, hovered: hovered)
                .position(box.handle)
            // 포인터를 올리면 손잡이 옆에 누르면 일어나는 일을 적는다.
            Text(box.messagesOpen > 0.5 ? "접기" : "펼치기")
                .font(.system(size: M.statsSize))
                .foregroundStyle(Theme.secondary)
                .fixedSize()
                .frame(height: 20)
                .opacity(hovered ? 1 : 0)
                .offset(x: M.rail, y: box.handle.y - 10)

            if let center = box.markCenter {
                ApisMark(state: state)
                    .frame(width: M.mark, height: M.mark)
                    .background(Circle().fill(Theme.panel).padding(3))
                    .position(center)
            }
        }
        .frame(width: width, height: box.height, alignment: .topLeading)
        .accessibilityElement(children: .combine)
        .accessibilityHint(box.messagesOpen > 0.5 ? "누르면 접힙니다" : "누르면 펼쳐집니다")
    }

    private var bubble: some View {
        Text(box.turn.request)
            .font(.system(size: ChatMetrics.textSize))
            .lineSpacing(ChatMetrics.lineBox - TextMeasure.natural(ChatMetrics.textSize))
            .foregroundStyle(Theme.text)
            .fixedSize(horizontal: box.bubbleLines == 1, vertical: true)
            .frame(width: box.bubble.width - 34, alignment: .leading)
            .frame(width: box.bubble.width, height: box.bubble.height)
            .background(
                UnevenRoundedRectangle(topLeadingRadius: 17, bottomLeadingRadius: 17, bottomTrailingRadius: 5, topTrailingRadius: 17)
                    .fill(Color(hex: 0x1a1b1f))
            )
            .overlay(
                UnevenRoundedRectangle(topLeadingRadius: 17, bottomLeadingRadius: 17, bottomTrailingRadius: 5, topTrailingRadius: 17)
                    .strokeBorder(Color(hex: 0x292b30), lineWidth: 1)
            )
            .offset(x: box.bubble.minX, y: box.bubble.minY)
    }

    /// 줄 상자의 높이를 CSS의 line-height와 같게 맞춘다. 첫 줄 위와 마지막 줄 아래에도 반 줄 간격이 들어간다.
    private func text(_ item: TextBox, width: Double) -> some View {
        Text(item.text)
            .font(.system(size: ChatMetrics.textSize))
            .lineSpacing(ChatMetrics.lineBox - TextMeasure.natural(ChatMetrics.textSize))
            .foregroundStyle(Theme.text)
            .fixedSize(horizontal: item.lines == 1, vertical: true)
            .frame(width: width, height: Double(item.lines) * ChatMetrics.lineBox, alignment: .leading)
            .opacity(item.opacity)
            .offset(x: ChatMetrics.rail, y: item.top)
    }
}

/// 턴을 접고 펼치는 손잡이. Mac의 펼침 삼각형처럼 접혀 있으면 오른쪽, 펼쳐져 있으면 아래를 가리킨다.
struct FoldHandle: View {
    let open: Double
    let hovered: Bool

    var body: some View {
        Image(systemName: "chevron.right")
            .font(.system(size: 9.5, weight: .bold))
            .foregroundStyle(Color(hex: hovered ? 0xeceef1 : 0xc9cdd2))
            .rotationEffect(.degrees(90 * open))
            .frame(width: 22, height: 22)
            .background(Circle().fill(Color(hex: hovered ? 0x1c1d21 : 0x121316)))
            .overlay(Circle().strokeBorder(Color(hex: hovered ? 0x6f6a62 : 0x383b41), lineWidth: 1.5))
            .background(Circle().fill(Theme.panel).frame(width: 30, height: 30))
            .frame(width: 30, height: 30)
    }
}

/// 턴의 통계: 실행 시간, 쓴 토큰, 고친 줄 수, 도구를 쓴 횟수.
struct TurnStats: View {
    let turn: Turn

    var body: some View {
        HStack(spacing: 14) {
            Text(turn.duration)
            Text(turn.tokenCount)
            if turn.added + turn.removed > 0 {
                HStack(spacing: 5) {
                    Text("+\(turn.added)").foregroundStyle(Color(hex: 0x8fb09a))
                    Text("−\(turn.removed)").foregroundStyle(Color(hex: 0xb58f86))
                }
            }
            if !turn.tools.isEmpty { Text("도구 \(turn.tools.count)회") }
        }
        .font(.system(size: ChatMetrics.statsSize).monospacedDigit())
        .foregroundStyle(Theme.muted)
        .fixedSize()
    }
}
