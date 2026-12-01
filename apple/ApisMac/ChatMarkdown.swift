import AppKit
import Foundation
import SwiftUI

/// 에이전트의 답에 든 마크다운을 대화 줄의 글로: 줄 안의 굵게·기울임·코드·링크, 줄 단위의 제목·목록·코드 블록.
/// 마크다운 기호가 없는 글은 그대로 둔다(시안의 예시 글과 줄 수가 바뀌지 않게).
enum ChatMarkdown {
    static func hasMarkup(_ text: String) -> Bool {
        text.contains("`") || text.contains("**") || text.contains("](") || text.contains("\n#") || text.hasPrefix("#")
            || text.contains("\n- ") || text.hasPrefix("- ") || text.contains("\n* ") || text.contains("__")
    }

    nonisolated(unsafe) private static var cache: [String: AttributedString] = [:]

    static func attributed(_ text: String) -> AttributedString {
        guard hasMarkup(text) else { return AttributedString(text) }
        if let known = cache[text] { return known }
        var out = AttributedString()
        var inFence = false
        let lines = text.components(separatedBy: "\n")
        var first = true
        for raw in lines {
            if raw.trimmingCharacters(in: .whitespaces).hasPrefix("```") { inFence.toggle(); continue }
            if !first { out.append(AttributedString("\n")) }
            first = false
            if inFence {
                var code = AttributedString(raw.isEmpty ? " " : raw)
                code.inlinePresentationIntent = .code
                out.append(code)
                continue
            }
            var line = raw
            var heading = false
            if let r = line.range(of: #"^#{1,6}\s+"#, options: .regularExpression) { line.removeSubrange(r); heading = true }
            if let r = line.range(of: #"^(\s*)[-*]\s+"#, options: .regularExpression) {
                let indent = String(line[r]).prefix { $0 == " " }
                line.replaceSubrange(r, with: indent + "• ")
            }
            var part = (try? AttributedString(markdown: line, options: .init(interpretedSyntax: .inlineOnlyPreservingWhitespace))) ?? AttributedString(line)
            if heading { part.inlinePresentationIntent = .stronglyEmphasized }
            out.append(part)
        }
        cache[text] = out
        return out
    }

    /// 줄 수를 잴 때 쓰는 글: 그리는 글과 같은 글꼴(코드는 고정폭, 굵게는 굵은 글꼴)
    static func measured(_ text: String, size: Double, attributes base: [NSAttributedString.Key: Any]) -> NSAttributedString {
        let a = attributed(text)
        let out = NSMutableAttributedString()
        for run in a.runs {
            var attrs = base
            let intent = run.inlinePresentationIntent ?? []
            if intent.contains(.code) { attrs[.font] = NSFont.monospacedSystemFont(ofSize: size, weight: .regular) }
            else if intent.contains(.stronglyEmphasized) { attrs[.font] = NSFont.systemFont(ofSize: size, weight: .semibold) }
            out.append(NSAttributedString(string: String(a[run.range].characters), attributes: attrs))
        }
        return out
    }

    /// 줄 수를 잴 때 쓰는 글(기호를 걷은 것)
    static func plain(_ text: String) -> String {
        guard hasMarkup(text) else { return text }
        return String(attributed(text).characters)
    }
}
