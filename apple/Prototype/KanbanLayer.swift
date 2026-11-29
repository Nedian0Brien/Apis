import SwiftUI

/// 칸반의 자리 계산. 티켓의 틀을 화면에서 재지 않고 식으로 구해, 채팅 층이 같은 자리에서 커지기 시작하게 한다.
struct KanbanMetrics {
    let size: CGSize
    static let side = 28.0
    static let top = 92.0
    static let gap = 16.0
    static let header = 38.0
    static let cardHeight = 118.0
    static let cardGap = 12.0

    var columnWidth: Double { (size.width - 2 * Self.side - 3 * Self.gap) / 4 }
    func columnX(_ column: Int) -> Double { Self.side + Double(column) * (columnWidth + Self.gap) }
    func cardFrame(column: Int, row: Int) -> CGRect {
        CGRect(
            x: columnX(column),
            y: Self.top + Self.header + Double(row) * (Self.cardHeight + Self.cardGap),
            width: columnWidth,
            height: Self.cardHeight
        )
    }
}

struct KanbanLayer: View {
    let model: ZoomModel
    let size: CGSize

    var body: some View {
        let metrics = KanbanMetrics(size: size)
        ZStack(alignment: .topLeading) {
            Text("전체 작업")
                .font(.system(size: 22, weight: .semibold))
                .foregroundStyle(Theme.text)
                .offset(x: KanbanMetrics.side, y: 44)

            ForEach(Array(BoardColumn.allCases.enumerated()), id: \.element) { index, column in
                let tickets = model.tickets(in: column)
                HStack(spacing: 8) {
                    Text(column.rawValue)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(Theme.secondary)
                    Text("\(tickets.count)")
                        .font(.system(size: 12).monospacedDigit())
                        .foregroundStyle(Theme.muted)
                }
                .frame(width: metrics.columnWidth, height: KanbanMetrics.header - 10, alignment: .leading)
                .offset(x: metrics.columnX(index), y: KanbanMetrics.top)

                ForEach(Array(tickets.enumerated()), id: \.element.id) { row, ticket in
                    let frame = metrics.cardFrame(column: index, row: row)
                    TicketCard(ticket: ticket)
                        .frame(width: frame.width, height: frame.height)
                        // 고른 티켓은 채팅 층이 같은 자리에 같은 모습으로 그린다.
                        .opacity(ticket.id == model.ticketID ? 0 : 1)
                        .offset(x: frame.minX, y: frame.minY)
                        .onTapGesture { model.open(ticket.id) }
                }
            }
        }
        .frame(width: size.width, height: size.height, alignment: .topLeading)
    }
}

struct TicketCard: View {
    let ticket: Ticket

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 10) {
                ApisMark(state: ticket.state)
                    .frame(width: 28, height: 28)
                VStack(alignment: .leading, spacing: 2) {
                    Text(ticket.title)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(Theme.text)
                        .lineLimit(1)
                    Text(ticket.repo)
                        .font(.system(size: 12))
                        .foregroundStyle(Theme.muted)
                }
            }
            Text(ticket.lastLine)
                .font(.system(size: 12.5))
                .foregroundStyle(Theme.secondary)
                .lineLimit(2)
                .padding(.top, 12)
        }
        .padding(14)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(Theme.card, in: RoundedRectangle(cornerRadius: 14))
        .overlay(RoundedRectangle(cornerRadius: 14).strokeBorder(Theme.line, lineWidth: 1))
        .contentShape(RoundedRectangle(cornerRadius: 14))
    }
}
