import AppKit
import SwiftUI

/// 글의 높이를 화면에 그리기 전에 잰다. 재는 것과 그리는 것이 서로를 다시 부르지 않게 하려는 것이다.
@MainActor
enum TextMeasure {
    static func height(_ text: String, size: Double, width: Double, lineSpacing: Double) -> Double {
        let paragraph = NSMutableParagraphStyle()
        paragraph.lineSpacing = lineSpacing
        let attributes: [NSAttributedString.Key: Any] = [
            .font: NSFont.systemFont(ofSize: size),
            .paragraphStyle: paragraph,
        ]
        let rect = (text as NSString).boundingRect(
            with: CGSize(width: width, height: .greatestFiniteMagnitude),
            options: [.usesLineFragmentOrigin, .usesFontLeading],
            attributes: attributes
        )
        return ceil(rect.height) + 2
    }
}

/// 턴 하나의 세로 자리. 확대 값에 따라 답의 높이와 도구 기록의 높이가 달라진다.
struct TurnFrame {
    let turn: Turn
    let top: Double
    let requestHeight: Double
    let toolsTop: Double
    let toolsHeight: Double
    let answerTop: Double
    let answerHeight: Double
    let summaryHeight: Double
    let detailHeight: Double
    var bottom: Double { answerTop + answerHeight }
}

@MainActor
enum TurnLayout {
    static let gutter = 50.0
    static let requestSize = 13.0
    static let answerSize = 15.0
    static let answerSpacing = 5.0
    static let toolRow = 38.0
    static let turnGap = 30.0

    /// detail은 요약에서 상세로(0~1), tools는 도구 기록이 열린 정도(0~1).
    static func frames(_ turns: [Turn], width: Double, detail: Double, tools: Double) -> [TurnFrame] {
        let textWidth = width - gutter
        var y = 0.0
        var result: [TurnFrame] = []
        for turn in turns {
            let requestHeight = TextMeasure.height(turn.request, size: requestSize, width: textWidth, lineSpacing: 3)
            let summaryHeight = TextMeasure.height(turn.summary, size: answerSize, width: textWidth, lineSpacing: answerSpacing)
            let detailHeight = TextMeasure.height(turn.detail, size: answerSize, width: textWidth, lineSpacing: answerSpacing)
            let fullTools = turn.tools.isEmpty ? 0 : Double(turn.tools.count) * toolRow + 8
            let toolsTop = y + requestHeight + 10
            let toolsHeight = fullTools * tools
            let answerTop = toolsTop + toolsHeight
            let answerHeight = lerp(summaryHeight, detailHeight, detail)
            result.append(TurnFrame(
                turn: turn, top: y, requestHeight: requestHeight, toolsTop: toolsTop, toolsHeight: toolsHeight,
                answerTop: answerTop, answerHeight: answerHeight, summaryHeight: summaryHeight, detailHeight: detailHeight
            ))
            y = answerTop + answerHeight + turnGap
        }
        return result
    }
}

/// 티켓이 창을 채웠을 때의 자리 치수. 그리는 쪽과 포인터 아래의 턴을 찾는 쪽이 같은 값을 쓴다.
enum ChatMetrics {
    static let pad = 44.0
    static let topPad = 52.0
    static let markSize = 46.0
    static let titleBlock = 50.0
    static let headerGap = 30.0
    /// 목록 아래에 입력창과 단계 표시를 위해 비워 두는 높이.
    static let bottomReserve = 150.0
    static var headerBottom: Double { topPad + max(markSize, titleBlock) + headerGap }
    static func contentWidth(_ size: CGSize) -> Double { min(size.width - 2 * pad, 780.0) }
}

extension TurnLayout {
    /// 고른 턴의 위쪽 끝을 요약본일 때의 높이에 붙들어 두려고 목록 전체를 옮기는 거리.
    static func shift(frames: [TurnFrame], rest: [TurnFrame], focusID: String, previousID: String, blend: Double) -> Double {
        guard !frames.isEmpty else { return 0 }
        let focus = frames.firstIndex { $0.turn.id == focusID } ?? frames.count - 1
        let from = frames.firstIndex { $0.turn.id == previousID } ?? focus
        return lerp(rest[from].top - frames[from].top, rest[focus].top - frames[focus].top, smooth(blend))
    }

    /// 창 안의 한 점 아래에 있는 턴. 티켓이 창을 채운 상태(확대 값 1 이상)를 기준으로 한다.
    static func turn(
        at point: CGPoint, in size: CGSize, turns: [Turn], zoom: Double,
        focusID: String, previousID: String, blend: Double
    ) -> String? {
        let width = ChatMetrics.contentWidth(size)
        let listTop = ChatMetrics.headerBottom
        let listBottom = size.height - ChatMetrics.bottomReserve
        guard point.x >= ChatMetrics.pad, point.x <= ChatMetrics.pad + width,
              point.y >= listTop, point.y <= listBottom else { return nil }
        let now = Self.frames(turns, width: width, detail: smooth(zoom - 1), tools: smooth(zoom - 2))
        let rest = Self.frames(turns, width: width, detail: 0, tools: 0)
        let y = point.y - listTop - shift(frames: now, rest: rest, focusID: focusID, previousID: previousID, blend: blend)
        return now.first { y >= $0.top - turnGap / 2 && y < $0.bottom + turnGap / 2 }?.turn.id
    }
}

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
        let detail = smooth(zoom - 1)                 // 1~2 구간: 요약이 상세로 바뀐다
        let tools = smooth(zoom - 2)                  // 2~3 구간: 도구 기록이 열린다
        let frame = CGRect(
            x: lerp(card.minX, 0, grow), y: lerp(card.minY, 0, grow),
            width: lerp(card.width, size.width, grow), height: lerp(card.height, size.height, grow)
        )
        let pad = lerp(14, ChatMetrics.pad, grow)
        let topPad = lerp(14, ChatMetrics.topPad, grow)
        let markSize = lerp(28, ChatMetrics.markSize, grow)
        let radius = lerp(14, 0, grow)
        let titleBlock = lerp(35.5, ChatMetrics.titleBlock, grow)
        let headerHeight = max(markSize, titleBlock)
        let headerBottom = topPad + headerHeight + lerp(12, ChatMetrics.headerGap, grow)
        let contentWidth = ChatMetrics.contentWidth(size)

        ZStack(alignment: .topLeading) {
            RoundedRectangle(cornerRadius: radius).fill(Theme.card)
            RoundedRectangle(cornerRadius: radius).fill(Theme.panel).opacity(grow)
            RoundedRectangle(cornerRadius: radius).stroke(Theme.line, lineWidth: 1).opacity(1 - grow)

            HStack(spacing: lerp(10, 16, grow)) {
                ApisMark(state: ticket.state)
                    .frame(width: markSize, height: markSize)
                VStack(alignment: .leading, spacing: 2) {
                    Text(ticket.title)
                        .font(.system(size: lerp(15, 24, grow), weight: .semibold))
                        .foregroundStyle(Theme.text)
                        .lineLimit(1)
                    Text(ticket.repo)
                        .font(.system(size: lerp(12, 13.5, grow)))
                        .foregroundStyle(Theme.muted)
                }
            }
            .frame(width: max(40, frame.width - 2 * pad), height: headerHeight, alignment: .leading)
            .offset(x: pad, y: topPad)

            // 칸반에서 보이던 마지막 한 줄. 커지는 동안 먼저 사라진다.
            Text(ticket.lastLine)
                .font(.system(size: 12.5))
                .foregroundStyle(Theme.secondary)
                .lineLimit(2)
                .frame(width: card.width - 28, alignment: .leading)
                .offset(x: pad, y: topPad + headerHeight + 12)
                .opacity(1 - smooth(grow * 3))

            TurnList(model: model, ticket: ticket, width: contentWidth, height: max(0, size.height - headerBottom - ChatMetrics.bottomReserve), detail: detail, tools: tools)
                .frame(width: contentWidth, height: max(0, size.height - headerBottom - ChatMetrics.bottomReserve), alignment: .topLeading)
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

/// 턴 목록. 고른 턴의 위쪽 끝이 확대하는 동안 같은 높이에 머물도록 목록 전체를 올리거나 내린다.
struct TurnList: View {
    let model: ZoomModel
    let ticket: Ticket
    let width: Double
    let height: Double
    let detail: Double
    let tools: Double

    var body: some View {
        let frames = TurnLayout.frames(ticket.turns, width: width, detail: detail, tools: tools)
        let rest = TurnLayout.frames(ticket.turns, width: width, detail: 0, tools: 0)
        let focus = frames.firstIndex { $0.turn.id == model.turnID } ?? max(0, frames.count - 1)
        let shift = TurnLayout.shift(
            frames: frames, rest: rest, focusID: model.turnID, previousID: model.previousTurnID, blend: model.focusBlend
        )
        let railBottom = frames.last.map { $0.answerTop + 10 } ?? 0
        // 목록이 아래로 넘치면 아래쪽 끝도 흐리게 지운다.
        let overflow = (frames.last?.bottom ?? 0) + shift - height

        ZStack(alignment: .topLeading) {
            Rectangle()
                .fill(Theme.rail)
                .frame(width: 1.5, height: max(0, railBottom - 8))
                .offset(x: 22.25, y: 8)

            ForEach(Array(frames.enumerated()), id: \.element.turn.id) { index, frame in
                TurnRow(
                    frame: frame, width: width, detail: detail, tools: tools,
                    isLast: index == frames.count - 1, isFocused: index == focus, state: ticket.state
                )
                .offset(y: frame.top)
                .onTapGesture { model.focus(turn: frame.turn.id) }
                // 더블클릭은 첫 클릭의 고르기를 늦추지 않도록 따로 받는다.
                .simultaneousGesture(TapGesture(count: 2).onEnded { model.enter(turn: frame.turn.id) })
            }
        }
        .frame(width: width, alignment: .topLeading)
        .offset(y: shift)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .mask(EdgeFade(top: 28 * clamp01(-shift / 30), bottom: 36 * clamp01(overflow / 30)))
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

struct TurnRow: View {
    let frame: TurnFrame
    let width: Double
    let detail: Double
    let tools: Double
    let isLast: Bool
    let isFocused: Bool
    let state: MarkState

    var body: some View {
        let textWidth = width - TurnLayout.gutter
        let local = { (y: Double) in y - frame.top }
        ZStack(alignment: .topLeading) {
            RoundedRectangle(cornerRadius: 10)
                .fill(Color.white.opacity(isFocused ? 0.035 : 0))
                .frame(width: textWidth + 20, height: frame.bottom - frame.top + 16)
                .offset(x: TurnLayout.gutter - 10, y: -8)

            Text(frame.turn.request)
                .font(.system(size: TurnLayout.requestSize))
                .lineSpacing(3)
                .foregroundStyle(Theme.muted)
                .frame(width: textWidth, alignment: .leading)
                .offset(x: TurnLayout.gutter)
            Circle()
                .stroke(Theme.muted, lineWidth: 1.5)
                .background(Circle().fill(Theme.panel))
                .frame(width: 8, height: 8)
                .offset(x: 19, y: 5)

            // 도구 사용 기록: 요청과 답 사이에서 열린다.
            VStack(alignment: .leading, spacing: 0) {
                ForEach(frame.turn.tools) { tool in
                    HStack(spacing: 12) {
                        HexChip(symbol: tool.symbol)
                            .frame(width: TurnLayout.gutter - 12, alignment: .center)
                            .background(Theme.panel)
                        Text(tool.command)
                            .font(.system(size: 12.5, design: .monospaced))
                            .foregroundStyle(Color(hex: 0xd9dce0))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .background(Color(hex: 0x131417), in: RoundedRectangle(cornerRadius: 8))
                            .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color(hex: 0x25272b), lineWidth: 1))
                        Text(tool.result)
                            .font(.system(size: 12.5))
                            .foregroundStyle(Theme.muted)
                    }
                    .frame(height: TurnLayout.toolRow, alignment: .center)
                }
            }
            .frame(width: width, alignment: .leading)
            .frame(height: frame.toolsHeight, alignment: .top)
            .mask(EdgeFade(bottom: 22 * sin(Double.pi * clamp01(tools))))
            .opacity(smooth(tools / 0.5))
            .offset(x: 3, y: local(frame.toolsTop))

            // 답: 요약과 상세가 같은 자리에서 서로 바뀐다.
            ZStack(alignment: .topLeading) {
                answer(frame.turn.summary).opacity(1 - smooth(detail / 0.28))
                answer(frame.turn.detail).opacity(smooth((detail - 0.16) / 0.3))
            }
            .frame(width: textWidth, height: frame.answerHeight, alignment: .topLeading)
            .mask(EdgeFade(bottom: 20 * sin(Double.pi * clamp01(detail))))
            .offset(x: TurnLayout.gutter, y: local(frame.answerTop))

            Group {
                if isLast {
                    ApisMark(state: state)
                        .frame(width: 34, height: 34)
                        .background(Circle().fill(Theme.panel).padding(3))
                        .offset(x: 23 - 17, y: local(frame.answerTop) - 6)
                } else {
                    Circle()
                        .fill(Theme.accent)
                        .frame(width: 9, height: 9)
                        .background(Circle().fill(Theme.panel).padding(-3))
                        .offset(x: 23 - 4.5, y: local(frame.answerTop) + 6)
                }
            }
        }
        .frame(width: width, height: frame.bottom - frame.top, alignment: .topLeading)
        .contentShape(Rectangle())
    }

    private func answer(_ text: String) -> some View {
        Text(text)
            .font(.system(size: TurnLayout.answerSize))
            .lineSpacing(TurnLayout.answerSpacing)
            .foregroundStyle(Theme.text)
            .frame(width: width - TurnLayout.gutter, alignment: .topLeading)
            .fixedSize(horizontal: false, vertical: true)
    }
}
