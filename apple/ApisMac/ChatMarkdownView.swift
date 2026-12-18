import SwiftUI

/// 마크다운 답을 그리는 글 덩어리. `Prose`와 같은 인자, 같은 치수를 쓴다.
/// 표가 없으면 `Prose`와 똑같이 `Text` 하나이고, 표가 있으면 글과 표를 위에서부터 쌓는다.
/// 높이는 `lines × lineBox`이다. 표는 머리 줄과 본문 줄마다 한 줄이라 `TextMeasure.lines`가 센 줄 수와 맞는다.
struct MarkdownProse: View {
    let text: String
    let lines: Int
    let width: Double
    var color: ThemeColor = Tok.fg
    var id = ""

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
                    case .code(let code): CodeBox(code: code, width: width, key: id + "#\(codeIndex(blocks, n))")
                    case .quote(let quote):
                        HStack(alignment: .top, spacing: 0) {
                            RoundedRectangle(cornerRadius: 1.5).fill(Tok.muted.opacity(0.5)).frame(width: 3)
                            Text(quote).foregroundStyle(Tok.sub).padding(.leading, ChatMarkdown.quoteIndent - 3)
                        }
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(width: width, alignment: .leading)
                    }
                }
            }
        }
    }

    private func codeIndex(_ blocks: [ChatMarkdown.Block], _ n: Int) -> Int {
        blocks[..<n].filter { if case .code = $0 { true } else { false } }.count
    }
}

/// 코드 블록을 복사한 자리를 잠깐 기억한다(단추가 「복사함」을 보인다)
@MainActor @Observable
final class CodeCopyFlash {
    static let shared = CodeCopyFlash()
    var key: String?
    func flash(_ k: String) {
        key = k
        Task { @MainActor in
            try? await Task.sleep(for: .seconds(1.6))
            if self.key == k { self.key = nil }
        }
    }
}

/// 답 속의 코드 블록. 바탕 상자 안 머리 줄에 언어 이름과 복사 단추, 그 아래 코드 줄. 줄마다 `lineBox` 높이를 차지하고, 넓으면 옆으로 민다.
/// 복사 단추의 누르기는 대화 줄의 누르기 처리(`ChatLayout.target`의 `.copyCode`)가 받는다.
struct CodeBox: View {
    let code: ChatMarkdown.Code
    let width: Double
    let key: String
    static let copyWidth = 64.0

    private typealias M = ChatMetrics
    private var copied: Bool { CodeCopyFlash.shared.key == key }

    var body: some View {
        let height = Double(code.lineCount) * M.lineBox
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 0) {
                Text(code.language.isEmpty ? "코드" : code.language)
                    .font(.system(size: 12, weight: .medium, design: .monospaced))
                    .foregroundStyle(Tok.dim)
                Spacer(minLength: 8)
                HStack(spacing: 4) {
                    Image(systemName: copied ? "checkmark" : "doc.on.doc").font(.system(size: 11, weight: .medium))
                    Text(copied ? "복사함" : "복사").font(.system(size: 12, weight: .medium))
                }
                .foregroundStyle(copied ? Tok.accentText : Tok.sub)
                .frame(width: Self.copyWidth - 12, alignment: .trailing)
            }
            .lineHeight(.exact(points: 16))
            .padding(.horizontal, 12)
            .frame(height: M.lineBox, alignment: .center)
            .offset(y: 2 - M.textDrop)
            ScrollView(.horizontal, showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(code.lines.indices, id: \.self) { n in
                        Text(code.lines[n])
                            .lineLimit(1)
                            .fixedSize(horizontal: true, vertical: false)
                            .frame(height: M.lineBox, alignment: .top)
                    }
                }
                .padding(.horizontal, 12)
                .frame(minWidth: width, alignment: .leading)
            }
            .scrollBounceBehavior(.basedOnSize, axes: .horizontal)
        }
        .background(alignment: .topLeading) {
            RoundedRectangle(cornerRadius: 8)
                .fill(Tok.bubble)
                .overlay(RoundedRectangle(cornerRadius: 8).strokeBorder(Tok.bubbleLine, lineWidth: 1))
                .frame(width: width, height: height - 4)
                .offset(y: 2)
        }
        .frame(width: width, height: height, alignment: .topLeading)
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
