import AppKit
import SwiftUI

/// 글의 크기를 화면에 그리기 전에 잰다. 재는 것과 그리는 것이 서로를 다시 부르지 않게 하려는 것이다.
@MainActor
enum TextMeasure {
    static func font(_ size: Double, mono: Bool = false) -> NSFont {
        mono ? .monospacedSystemFont(ofSize: size, weight: .regular) : .systemFont(ofSize: size)
    }

    /// 줄 간격을 더하지 않은 한 줄의 높이.
    static func natural(_ size: Double) -> Double {
        NSLayoutManager().defaultLineHeight(for: font(size))
    }

    static func width(_ text: String, size: Double, mono: Bool = false) -> Double {
        ceil((text as NSString).size(withAttributes: [.font: font(size, mono: mono)]).width)
    }

    static func lines(_ text: String, size: Double, width: Double) -> Int {
        let paragraph = NSMutableParagraphStyle()
        paragraph.lineBreakStrategy = .standard
        let rect = (text as NSString).boundingRect(
            with: CGSize(width: width, height: .greatestFiniteMagnitude),
            options: [.usesLineFragmentOrigin, .usesFontLeading],
            attributes: [.font: font(size), .paragraphStyle: paragraph]
        )
        return max(1, Int((rect.height / natural(size)).rounded()))
    }
}

/// 채팅의 치수. 펼친 턴의 값은 design 레포 `works/2026-11-apis-logo/chat-motion.html`을 렌더링해 잰 것이다.
/// 접힌 턴과 통계 줄은 그 HTML에 없어 이 프로토타입에서 정했다.
enum ChatMetrics {
    // 티켓이 창을 채웠을 때의 머리글 자리
    static let topPad = 52.0
    static let markSize = 46.0
    static let titleBlock = 50.0
    static let headerGap = 30.0
    /// 목록 아래에 입력창과 단계 표시를 위해 비워 두는 높이.
    static let bottomReserve = 150.0
    static var headerBottom: Double { topPad + max(markSize, titleBlock) + headerGap }

    // HTML에서 잰 값
    /// 채팅 기둥의 너비(.chat의 안쪽 너비).
    static let column = 738.0
    /// 세로 선이 지나는 왼쪽 띠의 너비. 선은 그 가운데에 있다.
    static let rail = 68.0
    /// 선 끝의 로고 오브젝트.
    static let mark = 54.0
    static let textSize = 15.5
    static let lineBox = 15.5 * 1.62
    static let smallSize = 13.0
    static let smallBox = 13.0 * 1.62
    /// 메시지 글의 최대 너비(58ch).
    static let messageMax = 566.25
    /// 요청 말풍선의 최대 너비 비율.
    static let bubbleShare = 0.78
    static let bubbleGap = 30.0
    static let sayTop = 13.0
    static let rowBottom = 20.0
    static let toolTop = 6.0
    static let codeHeight = 13.0 * 1.62 + 12
    /// 줄의 위쪽 끝에서 흔적의 가운데까지.
    static let dotDrop = 25.5
    static let hexDrop = 21.5

    // 이 프로토타입에서 정한 값
    static let turnGap = 30.0
    static let foldedGap = 14.0
    static let miniHex = 0.7
    static let miniDot = 0.78
    static let statsSize = 12.5

    static func columnWidth(_ size: CGSize) -> Double { min(column, size.width - 88) }
    static func columnX(_ size: CGSize) -> Double { (size.width - columnWidth(size)) / 2 }
    static func viewport(_ size: CGSize) -> Double { max(0, size.height - headerBottom - bottomReserve) }
}

/// 흔적 하나. `tool`이 없으면 메시지의 작은 원이다. `scale` 1이 세로 선 위에 놓였을 때의 크기다.
struct NodeBox: Identifiable {
    let id: String
    let tool: ToolKind?
    let center: CGPoint
    let scale: Double
}

struct TextBox: Identifiable {
    let id: String
    let text: String
    let top: Double
    let lines: Int
    let opacity: Double
}

struct ToolBox: Identifiable {
    let id: String
    let record: ToolRecord
    let top: Double
    let opacity: Double
}

/// 턴 하나의 자리. 좌표는 턴의 왼쪽 위가 원점이다.
struct TurnBox: Identifiable {
    let turn: Turn
    let top: Double
    let height: Double
    /// 메시지가 열린 정도(0 접힘, 1 열림)와 도구 기록이 열린 정도.
    let messagesOpen: Double
    let toolsOpen: Double
    /// 접고 펼치는 손잡이의 가운데. 요청 말풍선과 같은 높이의 세로 선 위에 있다.
    let handle: CGPoint
    let bubble: CGRect
    let bubbleLines: Int
    let nodes: [NodeBox]
    let summary: TextBox
    let messages: [TextBox]
    let tools: [ToolBox]
    /// 통계 줄의 왼쪽 가운데.
    let stats: CGPoint
    let railTop: Double
    let railBottom: Double
    /// 대화의 마지막 턴에만 있는 로고 오브젝트의 가운데.
    let markCenter: CGPoint?

    var id: String { turn.id }
}

/// 채팅 목록 전체의 자리. 그리는 쪽과 누른 자리의 턴을 찾는 쪽이 같은 값을 쓴다.
struct ChatLayout {
    let turns: [TurnBox]
    let height: Double

    @MainActor
    static func make(turns: [Turn], openness: [(messages: Double, tools: Double)], width: Double) -> ChatLayout {
        var boxes: [TurnBox] = []
        var top = 0.0
        for (index, turn) in turns.enumerated() {
            let box = turnBox(turn, open: openness[index], width: width, top: top, isLast: index == turns.count - 1)
            boxes.append(box)
            top += box.height + ChatMetrics.turnGap
        }
        return ChatLayout(turns: boxes, height: max(0, top - ChatMetrics.turnGap))
    }

    /// 목록 안의 한 점 아래에 있는 턴.
    func turn(at point: CGPoint, width: Double) -> TurnBox? {
        guard point.x >= 0, point.x <= width else { return nil }
        return turns.first { point.y >= $0.top && point.y < $0.top + $0.height }
    }

    /// 한 턴의 자리를 세 가지 모습(접힘, 메시지까지, 전부)으로 구한 뒤 두 값으로 잇는다.
    /// 두 값이 함께 움직이면 접힘과 전부 사이를 가운데 모습에 멈추지 않고 곧장 오간다.
    @MainActor
    private static func turnBox(
        _ turn: Turn, open: (messages: Double, tools: Double), width: Double, top: Double, isLast: Bool
    ) -> TurnBox {
        typealias M = ChatMetrics
        let m = clamp01(open.messages), t = clamp01(open.tools)
        func mix(_ a: Double, _ b: Double, _ c: Double) -> Double {
            lerp(a, lerp(b, c, t), m)
        }
        func mix(_ a: CGPoint, _ b: CGPoint, _ c: CGPoint) -> CGPoint {
            CGPoint(x: mix(a.x, b.x, c.x), y: mix(a.y, b.y, c.y))
        }

        // 요청 말풍선: 오른쪽에 붙고, 글이 짧으면 글 너비만큼만 차지한다.
        let bubbleMax = width * M.bubbleShare - 34
        let bubbleLines = TextMeasure.lines(turn.request, size: M.textSize, width: bubbleMax)
        let bubbleText = bubbleLines > 1 ? bubbleMax : min(bubbleMax, TextMeasure.width(turn.request, size: M.textSize))
        let bubble = CGRect(
            x: width - bubbleText - 34, y: 0,
            width: bubbleText + 34, height: Double(bubbleLines) * M.lineBox + 24
        )

        let steps = turn.steps
        let messageWidth = min(M.messageMax, width - M.rail)
        let final = steps.lastIndex { $0.text != nil }
        let lineCounts = steps.map { step in
            step.text.map { TextMeasure.lines($0, size: M.textSize, width: messageWidth) } ?? 1
        }
        let railX = M.rail / 2

        // 접힘: 요약 한 줄, 그 아래에 지나온 흔적을 가로로 놓은 줄.
        let summaryLines = TextMeasure.lines(turn.summary, size: M.textSize, width: messageWidth)
        let summaryTop = bubble.height + M.foldedGap
        let stripY = summaryTop + Double(summaryLines) * M.lineBox + 6 + 12
        var center0 = [CGPoint](repeating: .zero, count: steps.count)
        var scale0 = [Double](repeating: 1, count: steps.count)
        var cursor = M.rail
        for (index, step) in steps.enumerated() {
            if index == final {
                center0[index] = CGPoint(x: railX, y: summaryTop + M.dotDrop - M.sayTop)
                continue
            }
            let scale = step.tool != nil ? M.miniHex : M.miniDot
            let size = (step.tool != nil ? 30 : 9) * scale
            center0[index] = CGPoint(x: cursor + size / 2, y: stripY)
            scale0[index] = scale
            cursor += size + 8
        }
        let stats0 = CGPoint(x: cursor > M.rail ? cursor + 8 : M.rail, y: stripY)
        let bottom0 = stripY + 12 + 22

        // 펼침: grouped가 참이면 이어진 도구를 작은 육각형 한 줄로 묶고(메시지까지), 거짓이면 도구마다 한 줄을 준다(전부).
        func rows(grouped: Bool) -> (centers: [CGPoint], scales: [Double], tops: [Double], stats: CGPoint, bottom: Double) {
            var centers = center0, scales = scale0, tops = [Double](repeating: 0, count: steps.count)
            var y = bubble.height + M.bubbleGap
            var stats = CGPoint(x: M.rail, y: y)
            var inGroup = 0
            for (index, step) in steps.enumerated() {
                if step.tool != nil {
                    if grouped {
                        centers[index] = CGPoint(x: M.rail + 15 * M.miniHex + Double(inGroup) * 26, y: y + 12)
                        scales[index] = M.miniHex
                        tops[index] = y + 12 - M.codeHeight / 2
                        inGroup += 1
                    } else {
                        centers[index] = CGPoint(x: railX, y: y + M.hexDrop)
                        scales[index] = 1
                        tops[index] = y + M.toolTop
                        y += M.toolTop + M.codeHeight + M.rowBottom
                    }
                } else {
                    if inGroup > 0 {
                        y += 24 + 16
                        inGroup = 0
                    }
                    let textHeight = Double(lineCounts[index]) * M.lineBox
                    let extra = index == final ? 6 + M.smallBox : 0
                    centers[index] = CGPoint(x: railX, y: y + M.dotDrop)
                    scales[index] = 1
                    tops[index] = y + M.sayTop
                    if index == final { stats = CGPoint(x: M.rail, y: y + M.sayTop + textHeight + 6 + M.smallBox / 2) }
                    y += max(M.mark, M.sayTop + textHeight + extra + M.rowBottom)
                }
            }
            if inGroup > 0 { y += 24 + 16 }
            return (centers, scales, tops, stats, y)
        }
        let one = rows(grouped: true), two = rows(grouped: false)

        let bottom = mix(bottom0, one.bottom, two.bottom)
        var nodes: [NodeBox] = [], messages: [TextBox] = [], tools: [ToolBox] = []
        // 글은 줄 사이가 충분히 벌어진 뒤에 나타난다. 그전에는 줄들이 좁게 겹쳐 있다.
        let messageOpacity = smooth((m - 0.72) / 0.28)
        let toolOpacity = smooth((min(m, t) - 0.72) / 0.28)
        for (index, step) in steps.enumerated() {
            nodes.append(NodeBox(
                id: step.id, tool: step.tool?.kind,
                center: mix(center0[index], one.centers[index], two.centers[index]),
                scale: mix(scale0[index], one.scales[index], two.scales[index])
            ))
            if let text = step.text {
                messages.append(TextBox(
                    id: step.id, text: text, top: mix(summaryTop, one.tops[index], two.tops[index]),
                    lines: lineCounts[index], opacity: messageOpacity
                ))
            } else if let record = step.tool {
                tools.append(ToolBox(id: step.id, record: record, top: mix(one.tops[index], one.tops[index], two.tops[index]), opacity: toolOpacity))
            }
        }

        // 세로 선은 첫 흔적에서 마지막 메시지까지 잇는다. 접힌 턴에서는 길이가 0이다.
        let finalY = final.map { nodes[$0].center.y } ?? bottom
        let foldedY = final.map { center0[$0].y } ?? bottom0
        let firstY = steps.isEmpty ? finalY : mix(foldedY, one.centers[0].y, two.centers[0].y)
        let handle = CGPoint(x: railX, y: bubble.midY)
        let markCenter = isLast ? CGPoint(x: railX, y: bottom + 10) : nil
        return TurnBox(
            turn: turn, top: top, height: bottom + (isLast ? M.mark / 2 + 10 : 0),
            messagesOpen: m, toolsOpen: t, handle: handle,
            bubble: bubble, bubbleLines: bubbleLines, nodes: nodes,
            summary: TextBox(id: turn.id + "-summary", text: turn.summary, top: summaryTop, lines: summaryLines, opacity: 1 - smooth(m / 0.3)),
            messages: messages, tools: tools,
            stats: mix(stats0, one.stats, two.stats),
            railTop: handle.y, railBottom: markCenter.map { Double($0.y) } ?? finalY,
            markCenter: markCenter
        )
    }
}
