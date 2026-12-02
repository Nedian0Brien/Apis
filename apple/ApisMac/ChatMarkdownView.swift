import SwiftUI

/// 마크다운 답을 그리는 글 덩어리. `Prose`와 같은 인자, 같은 치수를 쓴다.
/// 표가 없으면 `Prose`와 똑같이 `Text` 하나이고, 표가 있으면 글과 표를 위에서부터 쌓는다.
/// 높이는 `lines × lineBox`이다. 표는 머리 줄과 본문 줄마다 한 줄이라 `TextMeasure.lines`가 센 줄 수와 맞는다.
struct MarkdownProse: View {
    let text: String
    let lines: Int
    let width: Double
    var color: ThemeColor = Tok.fg

    var body: some View {
        content
            .font(.system(size: ChatMetrics.textSize))
            .lineHeight(.exact(points: ChatMetrics.lineBox))
            .textSelection(.enabled)
            .foregroundStyle(color)
            .fixedSize(horizontal: lines == 1, vertical: true)
            .offset(y: ChatMetrics.textDrop)
            .frame(width: width, height: Double(lines) * ChatMetrics.lineBox, alignment: .topLeading)
    }

    @ViewBuilder private var content: some View {
        let blocks = ChatMarkdown.blocks(text)
        if blocks.count == 1, case .prose(let prose) = blocks[0] {
            Text(prose)
        } else {
            VStack(alignment: .leading, spacing: 0) {
                ForEach(blocks.indices, id: \.self) { n in
                    switch blocks[n] {
                    case .prose(let prose): Text(prose)
                    case .table(let table): ChatTable(table: table, width: width)
                    }
                }
            }
        }
    }
}

/// 답 속의 표. 칸은 한 줄로 두고 줄마다 `lineBox` 높이를 차지한다. 머리 줄 아래에만 얇은 선을 긋고, 넓으면 옆으로 민다.
struct ChatTable: View {
    let table: ChatMarkdown.Table
    let width: Double

    private typealias M = ChatMetrics
    /// 칸 사이의 띄움.
    private static let gap = 20.0

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            Grid(alignment: .leading, horizontalSpacing: Self.gap, verticalSpacing: 0) {
                GridRow {
                    ForEach(table.header.indices, id: \.self) { k in
                        cell(table.header[k]).fontWeight(.semibold).gridColumnAlignment(alignment(k))
                    }
                }
                ForEach(table.rows.indices, id: \.self) { r in
                    GridRow {
                        ForEach(table.rows[r].indices, id: \.self) { k in cell(table.rows[r][k]) }
                    }
                }
            }
            // 머리 줄과 본문 사이의 선. 글이 줄 상자 안에서 내려앉은 만큼(textDrop) 올려 줄 상자의 경계에 놓는다. 높이는 더하지 않는다.
            .overlay(alignment: .topLeading) {
                Rectangle()
                    .fill(Tok.railLine)
                    .frame(height: 1)
                    .offset(y: M.lineBox - M.textDrop - 0.5)
            }
            .frame(minWidth: width, alignment: .leading)
        }
        .scrollBounceBehavior(.basedOnSize, axes: .horizontal)
        // 오른쪽에 가려진 칸이 남아 있으면 끝을 흐리게 해 옆으로 밀 수 있음을 보인다
        .onScrollGeometryChange(for: Bool.self) { g in g.contentSize.width - g.containerSize.width - g.contentOffset.x > 2 } action: { _, more in
            moreRight = more
        }
        .mask {
            HStack(spacing: 0) {
                Rectangle()
                LinearGradient(colors: [.black, .black.opacity(moreRight ? 0 : 1)], startPoint: .leading, endPoint: .trailing).frame(width: 44)
            }
        }
        .frame(width: width, height: Double(table.lineCount) * M.lineBox, alignment: .topLeading)
    }

    @State private var moreRight = false

    private func cell(_ text: AttributedString) -> some View {
        Text(text)
            .lineLimit(1)
            .fixedSize(horizontal: true, vertical: false)
            .frame(height: M.lineBox, alignment: .top)
    }

    private func alignment(_ column: Int) -> HorizontalAlignment {
        switch column < table.aligns.count ? table.aligns[column] : .leading {
        case .leading: .leading
        case .center: .center
        case .trailing: .trailing
        }
    }
}
