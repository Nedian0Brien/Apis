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

    private static var lineCounts: [String: Int] = [:]

    /// 그 너비에서 글이 차지하는 줄 수. 접고 펼치는 동안 프레임마다 묻기 때문에 한 번 잰 값을 적어 둔다.
    static func lines(_ text: String, size: Double, width: Double) -> Int {
        let key = "\(size)|\(width)|\(text)"
        if let known = lineCounts[key] { return known }
        let paragraph = NSMutableParagraphStyle()
        paragraph.lineBreakStrategy = .standard
        let rect = (text as NSString).boundingRect(
            with: CGSize(width: width, height: .greatestFiniteMagnitude),
            options: [.usesLineFragmentOrigin, .usesFontLeading],
            attributes: [.font: font(size), .paragraphStyle: paragraph]
        )
        let count = max(1, Int((rect.height / natural(size)).rounded()))
        lineCounts[key] = count
        return count
    }
}

/// 채팅의 치수. design 레포 `works/2026-11-apis-logo/chat-fold.html`을 렌더링해 잰 값이다.
enum ChatMetrics {
    // 티켓이 창을 채웠을 때의 머리글 자리. 시안에 없어 이 프로토타입에서 정했다.
    static let topPad = 52.0
    static let markSize = 46.0
    static let titleBlock = 50.0
    static let headerGap = 30.0
    /// 목록 아래에 입력창과 단계 표시를 위해 비워 두는 높이.
    static let bottomReserve = 150.0
    static var headerBottom: Double { topPad + max(markSize, titleBlock) + headerGap }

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

    // 요청 줄
    static let requestGap = 8.0
    /// 요청 줄의 위쪽 끝에서 고리의 가운데까지. 첫 턴의 선은 여기서 시작한다.
    static let ringDrop = 24.5
    // 작업 줄
    static let workHeight = 38.0
    /// 작업 줄의 바탕은 글보다 왼쪽으로 이만큼 나와 있다.
    static let stripInset = 10.0
    static let stripHeight = 13.0 * 1.62 + 10
    // 과정의 줄
    static let sayTop = 13.0
    static let sayMin = 54.0
    static let rowBottom = 20.0
    static let toolTop = 6.0
    static let codeHeight = 13.0 * 1.62 + 12
    /// 줄의 위쪽 끝에서 흔적의 가운데까지.
    static let dotDrop = 25.5
    static let hexDrop = 21.5
    // 답
    static let answerTop = 9.0
    static let answerBottom = 30.0
    static let lastAnswerBottom = 20.0
    static let answerDotDrop = 21.5
    // 선의 끝
    static let endHeight = 44.0
    static let markDrop = 17.0

    // 접고 펼치는 움직임. linear.app 문서의 접히는 메뉴에서 잰 값이다.
    static let foldDuration = 0.18
    static let foldRise = 8.0
    static let foldCurve = UnitCurve.bezier(
        startControlPoint: UnitPoint(x: 0.25, y: 0.46), endControlPoint: UnitPoint(x: 0.45, y: 0.94)
    )

    static func columnWidth(_ size: CGSize) -> Double { min(column, size.width - 88) }
    static func columnX(_ size: CGSize) -> Double { (size.width - columnWidth(size)) / 2 }
    static func viewport(_ size: CGSize) -> Double { max(0, size.height - headerBottom - bottomReserve) }
}

/// 과정 안의 한 줄. `top`은 과정 블록의 위쪽 끝이 원점이고, 다 펼쳤을 때의 자리다.
struct RowBox: Identifiable {
    enum Content {
        case say(String, lines: Int)
        case tool(ToolRecord)
    }

    let id: String
    let top: Double
    let content: Content
}

/// 턴 하나의 자리. 좌표는 턴의 왼쪽 위가 원점이다. 위에서부터 요청, 작업 줄, 과정, 답이다.
struct TurnBox: Identifiable {
    let turn: Turn
    let top: Double
    let height: Double
    let isFirst: Bool
    /// 과정이 펼쳐진 정도. 0 접힘, 1 펼침.
    let open: Double
    let bubble: CGRect
    let bubbleLines: Int
    let workTop: Double
    let rows: [RowBox]
    /// 다 펼친 과정의 높이.
    let processHeight: Double
    let answerLines: Int

    var id: String { turn.id }
    var processTop: Double { workTop + ChatMetrics.workHeight }
    var answerTop: Double { processTop + processHeight * open }
    /// 접을 과정이 있는지.
    var foldable: Bool { !rows.isEmpty }
}

/// 채팅 목록 전체의 자리. 그리는 쪽과 누른 자리를 찾는 쪽이 같은 값을 쓴다.
struct ChatLayout {
    let turns: [TurnBox]
    /// 마지막 턴 아래의 로고 자리까지 더한 높이.
    let height: Double

    /// 선의 끝에 놓이는 로고의 가운데 높이.
    var markY: Double { height - ChatMetrics.endHeight + ChatMetrics.markDrop }

    @MainActor
    static func make(turns: [Turn], openness: [Double], width: Double) -> ChatLayout {
        var boxes: [TurnBox] = []
        var top = 0.0
        for (index, turn) in turns.enumerated() {
            let box = turnBox(
                turn, open: clamp01(openness[index]), width: width, top: top,
                isFirst: index == 0, isLast: index == turns.count - 1
            )
            boxes.append(box)
            top += box.height
        }
        return ChatLayout(turns: boxes, height: top + ChatMetrics.endHeight)
    }

    /// 목록 안의 한 점 아래에 있는 턴.
    func turn(at point: CGPoint, width: Double) -> TurnBox? {
        guard point.x >= 0, point.x <= width else { return nil }
        return turns.first { point.y >= $0.top && point.y < $0.top + $0.height }
    }

    /// 목록 안의 한 점 아래에 작업 줄이 있는 턴. 접을 과정이 없는 턴은 빼놓는다.
    func workRow(at point: CGPoint, width: Double) -> TurnBox? {
        guard let box = turn(at: point, width: width), box.foldable else { return nil }
        let y = point.y - box.top
        return y >= box.workTop && y < box.processTop ? box : nil
    }

    /// 과정의 줄은 다 펼친 자리 하나만 구한다. 접고 펼칠 때는 그 블록을 보이는 높이만큼 잘라 그리고,
    /// 답은 잘린 높이만큼 통째로 오르내린다.
    @MainActor
    private static func turnBox(
        _ turn: Turn, open: Double, width: Double, top: Double, isFirst: Bool, isLast: Bool
    ) -> TurnBox {
        typealias M = ChatMetrics

        // 요청 말풍선: 오른쪽에 붙고, 글이 짧으면 글 너비만큼만 차지한다.
        let bubbleMax = width * M.bubbleShare - 34
        let bubbleLines = TextMeasure.lines(turn.request, size: M.textSize, width: bubbleMax)
        let bubbleText = bubbleLines > 1 ? bubbleMax : min(bubbleMax, TextMeasure.width(turn.request, size: M.textSize))
        let bubble = CGRect(
            x: width - bubbleText - 34, y: 0,
            width: bubbleText + 34, height: Double(bubbleLines) * M.lineBox + 24
        )

        let messageWidth = min(M.messageMax, width - M.rail)
        var rows: [RowBox] = []
        var y = 0.0
        for step in turn.process {
            switch step {
            case .message(let id, let text):
                let lines = TextMeasure.lines(text, size: M.textSize, width: messageWidth)
                rows.append(RowBox(id: id, top: y, content: .say(text, lines: lines)))
                y += max(M.sayMin, M.sayTop + Double(lines) * M.lineBox + M.rowBottom)
            case .tool(let record):
                rows.append(RowBox(id: record.id, top: y, content: .tool(record)))
                y += M.toolTop + M.codeHeight + M.rowBottom
            }
        }

        let answerLines = turn.answer.map { TextMeasure.lines($0, size: M.textSize, width: messageWidth) } ?? 0
        let answerHeight = answerLines == 0 ? 0 : max(
            M.sayMin, M.answerTop + Double(answerLines) * M.lineBox + (isLast ? M.lastAnswerBottom : M.answerBottom)
        )
        let workTop = bubble.height + M.requestGap
        return TurnBox(
            turn: turn, top: top, height: workTop + M.workHeight + y * open + answerHeight,
            isFirst: isFirst, open: open, bubble: bubble, bubbleLines: bubbleLines,
            workTop: workTop, rows: rows, processHeight: y, answerLines: answerLines
        )
    }
}
