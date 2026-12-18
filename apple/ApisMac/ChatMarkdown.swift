import AppKit
import Foundation
import SwiftUI

/// 에이전트의 답에 든 마크다운을 대화 줄의 글로: 줄 안의 굵게·기울임·코드·링크, 줄 단위의 제목·목록·코드 블록·표.
/// 마크다운 기호가 없는 글은 그대로 둔다(시안의 예시 글과 줄 수가 바뀌지 않게).
/// 글 한 줄은 한 문단이고, 표는 머리 줄과 본문 줄마다 한 문단(한 줄)을 차지한다. 재는 글(`measured`)과 그리는 덩어리(`blocks`)가 이 약속을 함께 지킨다.
enum ChatMarkdown {
    /// 표 칸의 가로 정렬(`:---`, `:---:`, `---:`).
    enum Align: Sendable { case leading, center, trailing }

    /// GFM 파이프 표. 칸은 꺾지 않고, 넓으면 옆으로 민다.
    struct Table: Sendable {
        let header: [AttributedString]
        let aligns: [Align]
        let rows: [[AttributedString]]
        /// 차지하는 줄 수: 머리 줄과 본문 줄. 구분 줄(`|---|`)은 그리지 않고 머리 줄 아래의 선으로 대신한다.
        var lineCount: Int { 1 + rows.count }
    }

    /// ``` 울타리 코드 블록. 머리 줄(언어 이름, 복사 단추) 한 줄과 코드 줄마다 한 줄을 차지한다. 코드는 꺾지 않고 넓으면 옆으로 민다.
    struct Code: Sendable {
        let language: String
        let lines: [AttributedString]
        let source: String
        var lineCount: Int { 1 + lines.count }
    }

    /// 위에서부터 쌓는 덩어리.
    enum Block: Sendable {
        case prose(AttributedString)
        case table(Table)
        case code(Code)
        /// 인용 블록(`> `): 이어진 인용 줄을 한 덩어리로, 왼쪽에 세로 막대를 두고 그만큼 들여 쓴다
        case quote(AttributedString)
    }

    /// 인용 블록의 들여쓰기(막대 3 + 사이 11)
    static let quoteIndent = 14.0

    /// 나눈 결과의 한 항목: 글 한 줄, 표 하나, 코드 블록 하나, 인용 한 줄.
    private enum Item {
        case line(AttributedString)
        case table(Table)
        case code(Code)
        case quote(AttributedString)
    }

    /// 코드 블록마다 머리 줄이 글의 몇째 줄(0부터)에 놓이는지와 코드 원문. 대화 줄에서 복사 단추의 자리를 찾을 때 쓴다.
    static func codeHeads(_ text: String, size: Double, width: Double, attributes base: [NSAttributedString.Key: Any]) -> [(line: Int, code: String)] {
        guard text.contains("```") else { return [] }
        var out: [(Int, String)] = [], n = 0
        for item in parse(text) {
            switch item {
            case .line(let a): n += TextMeasure.paragraphLines(measuredLine(a, size: size, attributes: base), width: width)
            case .quote(let a): n += TextMeasure.paragraphLines(measuredLine(a, size: size, attributes: quoted(base)), width: width)
            case .table(let t): n += t.lineCount
            case .code(let c): out.append((n, c.source)); n += c.lineCount
            }
        }
        return out
    }

    static func hasMarkup(_ text: String) -> Bool {
        text.contains("`") || text.contains("**") || text.contains("](") || text.contains("\n#") || text.hasPrefix("#")
            || text.contains("\n- ") || text.hasPrefix("- ") || text.contains("\n* ") || text.contains("__")
            || text.contains("~") || text.contains("\n>") || text.hasPrefix(">")
            || (text.contains("|") && text.range(of: #"(?m)^[ \t]*\|?[ \t]*:?-+:?[ \t]*\|"#, options: .regularExpression) != nil)
    }

    nonisolated(unsafe) private static var cache: [String: AttributedString] = [:]
    nonisolated(unsafe) private static var parsed: [String: [Item]] = [:]
    nonisolated(unsafe) private static var blockCache: [String: [Block]] = [:]

    static func attributed(_ text: String) -> AttributedString {
        guard hasMarkup(text) else { return AttributedString(text) }
        if let known = cache[text] { return known }
        var out = AttributedString()
        var first = true
        for item in parse(text) {
            switch item {
            case .line(let line), .quote(let line):
                if !first { out.append(AttributedString("\n")) }
                out.append(line)
                first = false
            case .table(let table):
                // 글 한 덩어리로만 그리는 자리에서는 칸을 띄어 쓴 줄로 둔다
                for (n, row) in ([table.header] + table.rows).enumerated() {
                    if !first { out.append(AttributedString("\n")) }
                    var part = AttributedString()
                    for (k, cell) in row.enumerated() {
                        if k > 0 { part.append(AttributedString("   ")) }
                        part.append(cell)
                    }
                    if n == 0 { part.inlinePresentationIntent = .stronglyEmphasized }
                    out.append(part)
                    first = false
                }
            case .code(let code):
                // 글 한 덩어리로만 그리는 자리: 머리 줄에 언어 이름, 그 아래 코드 줄
                for (n, line) in ([AttributedString(code.language.isEmpty ? "코드" : code.language)] + code.lines).enumerated() {
                    if !first { out.append(AttributedString("\n")) }
                    var part = line
                    if n == 0 { part.inlinePresentationIntent = .code }
                    out.append(part)
                    first = false
                }
            }
        }
        cache[text] = out
        return out
    }

    /// 그리는 덩어리. 표가 없으면 `attributed`와 같은 글 하나다.
    /// 글 덩어리의 빈 줄은 띄어쓰기 하나로 채워, 표 앞뒤에서 끊어도 빈 줄이 한 줄 높이를 지키게 한다.
    static func blocks(_ text: String) -> [Block] {
        guard hasMarkup(text) else { return [.prose(AttributedString(text))] }
        if let known = blockCache[text] { return known }
        let items = parse(text)
        var out: [Block] = []
        if !items.contains(where: { if case .line = $0 { false } else { true } }) {
            out = [.prose(attributed(text))]
        } else {
            var lines: [AttributedString] = []
            var quotes: [AttributedString] = []
            func flushQuote() {
                guard !quotes.isEmpty else { return }
                var q = AttributedString()
                for (n, line) in quotes.enumerated() {
                    if n > 0 { q.append(AttributedString("\n")) }
                    q.append(line.characters.isEmpty ? AttributedString(" ") : line)
                }
                out.append(.quote(q))
                quotes = []
            }
            func flush() {
                flushQuote()
                guard !lines.isEmpty else { return }
                var prose = AttributedString()
                for (n, line) in lines.enumerated() {
                    if n > 0 { prose.append(AttributedString("\n")) }
                    prose.append(line.characters.isEmpty ? AttributedString(" ") : line)
                }
                out.append(.prose(prose))
                lines = []
            }
            for item in items {
                switch item {
                case .line(let line): flushQuote(); lines.append(line)
                case .quote(let line):
                    if !lines.isEmpty { flush() }
                    quotes.append(line)
                case .table(let table): flush(); out.append(.table(table))
                case .code(let code): flush(); out.append(.code(code))
                }
            }
            flush()
        }
        blockCache[text] = out
        return out
    }

    /// 줄 수를 잴 때 쓰는 글: 그리는 글과 같은 글꼴(코드는 고정폭, 굵게는 굵은 글꼴).
    /// 표는 꺾이지 않으므로 줄마다 짧은 글자 하나로 잰다.
    static func measured(_ text: String, size: Double, attributes base: [NSAttributedString.Key: Any]) -> NSAttributedString {
        let out = NSMutableAttributedString()
        var first = true
        func paragraph(_ part: NSAttributedString) {
            if !first { out.append(NSAttributedString(string: "\n", attributes: base)) }
            out.append(part)
            first = false
        }
        for item in parse(text) {
            switch item {
            case .line(let a):
                paragraph(measuredLine(a, size: size, attributes: base))
            case .quote(let a):
                paragraph(measuredLine(a, size: size, attributes: quoted(base)))
            case .table(let table):
                for _ in 0..<table.lineCount { paragraph(NSAttributedString(string: "·", attributes: base)) }
            case .code(let code):
                for _ in 0..<code.lineCount { paragraph(NSAttributedString(string: "·", attributes: base)) }
            }
        }
        return out
    }

    private static func measuredLine(_ a: AttributedString, size: Double, attributes base: [NSAttributedString.Key: Any]) -> NSAttributedString {
        let line = NSMutableAttributedString()
        for run in a.runs {
            var attrs = base
            let intent = run.inlinePresentationIntent ?? []
            if intent.contains(.code) { attrs[.font] = NSFont.monospacedSystemFont(ofSize: size, weight: .regular) }
            else if intent.contains(.stronglyEmphasized) { attrs[.font] = NSFont.systemFont(ofSize: size, weight: .semibold) }
            line.append(NSAttributedString(string: String(a[run.range].characters), attributes: attrs))
        }
        return line
    }

    /// 인용 줄을 재는 글: 막대만큼 들여 쓴다
    private static func quoted(_ base: [NSAttributedString.Key: Any]) -> [NSAttributedString.Key: Any] {
        let style = NSMutableParagraphStyle()
        style.firstLineHeadIndent = quoteIndent
        style.headIndent = quoteIndent
        var a = base
        a[.paragraphStyle] = style
        return a
    }

    /// 줄 수를 잴 때 쓰는 글(기호를 걷은 것)
    static func plain(_ text: String) -> String {
        guard hasMarkup(text) else { return text }
        return String(attributed(text).characters)
    }

    // MARK: - 나누기

    /// 글을 줄 단위로 나눈다. 코드 블록은 통째로 색을 입히고, 머리 줄 바로 아래에 구분 줄이 오면 표로 묶는다.
    /// 표가 든 글은 끝의 빈 줄을 버린다. 표 뒤의 글 덩어리를 따로 그리면 끝의 빈 줄을 재는 쪽과 다르게 세기 때문이다.
    /// 표가 없는 글은 예전과 똑같이 나눈다.
    private static func parse(_ text: String) -> [Item] {
        if let known = parsed[text] { return known }
        var lines = text.components(separatedBy: "\n")
        var out = items(lines)
        if out.contains(where: { if case .table = $0 { true } else { false } }),
           lines.last?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == true {
            while lines.count > 1, lines.last?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == true { lines.removeLast() }
            out = items(lines)
        }
        parsed[text] = out
        return out
    }

    private static func items(_ lines: [String]) -> [Item] {
        var out: [Item] = []
        var i = 0
        while i < lines.count {
            let raw = lines[i]
            let trimmed = raw.trimmingCharacters(in: .whitespaces)
            if trimmed.hasPrefix("```") {
                // 닫는 울타리가 없으면(답을 받는 중) 글 끝까지 코드다
                var code: [String] = []
                i += 1
                while i < lines.count, !lines[i].trimmingCharacters(in: .whitespaces).hasPrefix("```") { code.append(lines[i]); i += 1 }
                i += 1
                guard !code.isEmpty else { continue }
                let language = fenceLanguage(trimmed), source = code.joined(separator: "\n")
                let lines = CodeHighlight.lines(source, language: language).map { line -> AttributedString in
                    var part = line.characters.isEmpty ? AttributedString(" ") : line
                    part.inlinePresentationIntent = .code
                    return part
                }
                out.append(.code(Code(language: language, lines: lines, source: source)))
                continue
            }
            if raw.contains("|"), i + 1 < lines.count, let found = table(at: i, in: lines) {
                out.append(.table(found.0))
                i = found.1
                continue
            }
            if let r = raw.range(of: #"^\s{0,3}>\s?"#, options: .regularExpression) {
                // 인용: `>` 를 걷는다. 겹친 인용(`> >`)은 한 겹으로 그린다
                var body = String(raw[r.upperBound...])
                while let inner = body.range(of: #"^>\s?"#, options: .regularExpression) { body.removeSubrange(inner) }
                out.append(.quote(inline(body)))
                i += 1
                continue
            }
            out.append(.line(inline(raw)))
            i += 1
        }
        return out
    }

    /// 제목·목록 기호를 걷고 줄 안의 마크다운을 푼다.
    private static func inline(_ raw: String) -> AttributedString {
        var line = raw
        var heading = false
        if let r = line.range(of: #"^#{1,6}\s+"#, options: .regularExpression) { line.removeSubrange(r); heading = true }
        if let r = line.range(of: #"^(\s*)[-*]\s+"#, options: .regularExpression) {
            let indent = String(line[r]).prefix { $0 == " " }
            line.replaceSubrange(r, with: indent + "• ")
        }
        line = singleTildeEscaped(line)
        var part = (try? AttributedString(markdown: line, options: .init(interpretedSyntax: .inlineOnlyPreservingWhitespace))) ?? AttributedString(line)
        if heading { part.inlinePresentationIntent = .stronglyEmphasized }
        return part
    }

    /// 취소선은 `~~`만 인정한다(원본 Paseo와 같다). 코드 밖의 홀로 선 `~`는 글자로 둔다.
    static func singleTildeEscaped(_ line: String) -> String {
        guard line.contains("~") else { return line }
        var out = ""
        var inCode = false
        let chars = Array(line)
        for (i, c) in chars.enumerated() {
            if c == "`" { inCode.toggle() }
            if c == "~", !inCode {
                let prev = i > 0 ? chars[i - 1] : " ", next = i + 1 < chars.count ? chars[i + 1] : " "
                if prev != "~", next != "~", prev != "\\" { out.append("\\~"); continue }
            }
            out.append(c)
        }
        return out
    }

    /// 여는 울타리의 언어 이름(```swift → swift).
    private static func fenceLanguage(_ fence: String) -> String {
        let info = fence.drop { $0 == "`" }.trimmingCharacters(in: .whitespaces)
        return info.split(whereSeparator: { $0 == " " || $0 == "{" }).first.map { $0.lowercased() } ?? ""
    }

    private static let separatorRow = #"^[ \t]*\|?[ \t]*:?-+:?[ \t]*(\|[ \t]*:?-+:?[ \t]*)*\|?[ \t]*$"#

    /// i번째 줄이 머리 줄이고 다음 줄이 구분 줄이면 표와 표 다음 줄의 번호. 본문은 빈 줄이나 `|` 없는 줄에서 끝난다.
    private static func table(at i: Int, in lines: [String]) -> (Table, Int)? {
        let separator = lines[i + 1]
        guard separator.contains("|"), separator.range(of: separatorRow, options: .regularExpression) != nil else { return nil }
        let head = cells(lines[i]), marks = cells(separator)
        guard !head.isEmpty, head.count == marks.count else { return nil }
        let aligns = marks.map { m -> Align in
            let left = m.hasPrefix(":"), right = m.hasSuffix(":")
            return left && right ? .center : right ? .trailing : .leading
        }
        var rows: [[AttributedString]] = []
        var j = i + 2
        while j < lines.count {
            let t = lines[j].trimmingCharacters(in: .whitespaces)
            guard !t.isEmpty, t.contains("|"), !t.hasPrefix("```") else { break }
            let row = cells(lines[j])
            rows.append((0..<head.count).map { cell($0 < row.count ? row[$0] : "") })
            j += 1
        }
        return (Table(header: head.map(cell), aligns: aligns, rows: rows), j)
    }

    /// 한 줄을 칸으로 나눈다. 양 끝의 `|`는 떼고, `\|`는 칸 안의 글자로 둔다.
    private static func cells(_ line: String) -> [String] {
        var s = Substring(line.trimmingCharacters(in: .whitespacesAndNewlines))
        if s.hasPrefix("|") { s = s.dropFirst() }
        if s.hasSuffix("|"), !s.hasSuffix("\\|") { s = s.dropLast() }
        var out: [String] = []
        var current = ""
        var escaped = false
        for c in s {
            if escaped {
                if c != "|" { current.append("\\") }
                current.append(c)
                escaped = false
            } else if c == "\\" {
                escaped = true
            } else if c == "|" {
                out.append(current.trimmingCharacters(in: .whitespaces))
                current = ""
            } else {
                current.append(c)
            }
        }
        if escaped { current.append("\\") }
        out.append(current.trimmingCharacters(in: .whitespaces))
        return out
    }

    /// 칸 하나의 글. 빈 칸도 한 줄 높이를 지키도록 띄어쓰기를 둔다.
    private static func cell(_ text: String) -> AttributedString {
        guard !text.isEmpty else { return AttributedString(" ") }
        return (try? AttributedString(markdown: singleTildeEscaped(text), options: .init(interpretedSyntax: .inlineOnlyPreservingWhitespace))) ?? AttributedString(text)
    }
}
