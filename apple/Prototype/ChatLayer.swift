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
            RoundedRectangle(cornerRadius: radius).fill(Tok.card)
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

            ChatColumn(
                layout: layout, scroll: scroll, viewport: viewport, state: ticket.state,
                hovered: model.hovered, expanded: { model.expanded($0) },
                toggle: { model.toggle(turn: $0, in: size) },
                motion: model.motion(at: now),
                railClock: model.railDrive == nil ? nil : now.timeIntervalSinceReferenceDate,
                // 재생이 끝나면 레일 마크는 시각표의 마지막 몸짓(깨어 있음)으로 스스로 산다
                railMood: model.liveStart == nil ? nil : .awake,
                railStart: model.liveStart ?? 0,
                railDrive: model.railDrive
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

