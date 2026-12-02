import SwiftUI

/// 코드 블록의 글자에 색을 입힌다. 예약어·문자열·주석·숫자·대문자로 시작하는 타입만 가르는 작은 토큰 분리기다.
/// 블록 하나를 통째로 나눠야 여러 줄에 걸친 주석과 문자열이 맞게 칠해진다. 결과는 줄마다 하나씩 돌려준다.
enum CodeHighlight {
    enum Kind { case keyword, string, comment, number, type }

    /// 언어마다 다른 규칙.
    struct Language {
        var keywords: Set<String> = []
        var lineComments: [String] = []
        /// `#` 주석은 낱말의 처음에서만 연다(`$#`, `a#b`는 주석이 아니다).
        var hashComment = false
        var blockComment: (open: String, close: String)?
        var quotes: Set<Character> = ["\"", "'"]
        /// 여러 줄에 걸쳐도 되는 따옴표(JS의 `` ` ``).
        var multilineQuotes: Set<Character> = []
        /// `"""`·`'''`로 여는 여러 줄 문자열.
        var tripleQuotes = false
        /// 대문자로 시작하는 낱말을 타입으로 본다.
        var uppercaseTypes = true
        /// 낱말 앞에 붙어 예약어처럼 칠하는 기호(`@MainActor`, `#if`, `@decorator`).
        var prefixes: Set<Character> = []
        /// 셸 변수(`$HOME`, `${name}`).
        var dollarVariables = false
        /// JSON의 키(뒤에 `:`가 오는 문자열).
        var jsonKeys = false
        /// 낱말에 `$`가 들어가도 된다(JS).
        var dollarInWords = false
    }

    nonisolated(unsafe) private static var cache: [String: [AttributedString]] = [:]

    /// 코드를 줄마다 색을 입힌 글로. 같은 (언어, 코드)는 한 번만 나눈다.
    static func lines(_ code: String, language: String) -> [AttributedString] {
        let key = language + "\u{0}" + code
        if let known = cache[key] { return known }
        let out = render(code, language: rules(for: language))
        cache[key] = out
        return out
    }

    static func rules(for name: String) -> Language {
        switch name {
        case "swift": swift
        case "ts", "typescript", "tsx", "js", "javascript", "jsx", "mjs", "cjs": script
        case "py", "python", "python3": python
        case "sh", "bash", "zsh", "shell", "console", "shellsession": shell
        case "json", "jsonc", "json5": json
        default: generic
        }
    }

    static let swift = Language(
        keywords: [
            "associatedtype", "class", "deinit", "enum", "extension", "fileprivate", "func", "import", "init", "inout", "internal",
            "let", "open", "operator", "private", "protocol", "public", "rethrows", "static", "struct", "subscript", "typealias",
            "var", "break", "case", "continue", "default", "defer", "do", "else", "fallthrough", "for", "guard", "if", "in",
            "repeat", "return", "switch", "where", "while", "as", "catch", "false", "is", "nil", "super", "self", "Self", "throw",
            "throws", "true", "try", "async", "await", "actor", "some", "any", "nonisolated", "isolated", "mutating", "override",
            "final", "lazy", "weak", "unowned", "convenience", "required", "get", "set", "willSet", "didSet", "consuming",
            "borrowing", "sending", "macro", "package",
        ],
        lineComments: ["//"], blockComment: ("/*", "*/"), quotes: ["\""], tripleQuotes: true, prefixes: ["@", "#"]
    )

    static let script = Language(
        keywords: [
            "break", "case", "catch", "class", "const", "continue", "debugger", "default", "delete", "do", "else", "export",
            "extends", "finally", "for", "function", "if", "import", "in", "instanceof", "new", "return", "super", "switch", "this",
            "throw", "try", "typeof", "var", "void", "while", "with", "yield", "let", "static", "enum", "await", "async",
            "implements", "interface", "private", "protected", "public", "type", "as", "from", "of", "readonly", "declare",
            "namespace", "abstract", "keyof", "infer", "is", "never", "unknown", "any", "true", "false", "null", "undefined",
            "satisfies", "get", "set", "string", "number", "boolean", "symbol", "bigint", "object",
        ],
        lineComments: ["//"], blockComment: ("/*", "*/"), quotes: ["\"", "'", "`"], multilineQuotes: ["`"], prefixes: ["@"],
        dollarInWords: true
    )

    static let python = Language(
        keywords: [
            "False", "None", "True", "and", "as", "assert", "async", "await", "break", "class", "continue", "def", "del", "elif",
            "else", "except", "finally", "for", "from", "global", "if", "import", "in", "is", "lambda", "nonlocal", "not", "or",
            "pass", "raise", "return", "try", "while", "with", "yield", "match", "case", "self", "cls",
        ],
        hashComment: true, tripleQuotes: true, prefixes: ["@"]
    )

    static let shell = Language(
        keywords: [
            "if", "then", "else", "elif", "fi", "case", "esac", "for", "while", "until", "do", "done", "in", "function", "select",
            "return", "exit", "export", "local", "readonly", "declare", "unset", "shift", "source", "set", "trap", "eval", "exec",
        ],
        hashComment: true, uppercaseTypes: false, dollarVariables: true
    )

    static let json = Language(keywords: ["true", "false", "null"], quotes: ["\""], uppercaseTypes: false, jsonKeys: true)

    /// 모르는 언어: 문자열, 숫자, 주석만.
    static let generic = Language(lineComments: ["//"], hashComment: true, blockComment: ("/*", "*/"), uppercaseTypes: false)

    // MARK: - 나누기

    private static func render(_ code: String, language lang: Language) -> [AttributedString] {
        let s = Array(code)
        var kinds = [Kind?](repeating: nil, count: s.count)
        func mark(_ from: Int, _ to: Int, _ kind: Kind) { for k in from..<min(to, s.count) { kinds[k] = kind } }
        func at(_ i: Int, _ word: String) -> Bool {
            var k = i
            for c in word { guard k < s.count, s[k] == c else { return false }; k += 1 }
            return true
        }
        func isWord(_ c: Character) -> Bool { c.isLetter || c.isNumber || c == "_" || (lang.dollarInWords && c == "$") }
        func lineEnd(_ i: Int) -> Int { var k = i; while k < s.count, !isBreak(s[k]) { k += 1 }; return k }

        var i = 0
        while i < s.count {
            let c = s[i]
            let prev: Character? = i > 0 ? s[i - 1] : nil
            // 여러 줄 주석
            if let block = lang.blockComment, at(i, block.open) {
                var k = i + block.open.count
                while k < s.count, !at(k, block.close) { k += 1 }
                let end = min(s.count, k + block.close.count)
                mark(i, end, .comment); i = end; continue
            }
            // 한 줄 주석
            if lang.lineComments.contains(where: { at(i, $0) }) || (lang.hashComment && c == "#" && (prev == nil || prev!.isWhitespace)) {
                let end = lineEnd(i)
                mark(i, end, .comment); i = end; continue
            }
            // 여러 줄 문자열(`"""`, `'''`)
            if lang.tripleQuotes, c == "\"" || c == "'", at(i, String(repeating: c, count: 3)) {
                let fence = String(repeating: c, count: 3)
                var k = i + 3
                while k < s.count, !at(k, fence) { k += s[k] == "\\" ? 2 : 1 }
                let end = min(s.count, k + 3)
                mark(i, end, .string); i = end; continue
            }
            // 문자열. 낱말 바로 뒤의 작은따옴표(don't)는 따옴표가 아니고, 같은 줄에서 닫히지 않으면 칠하지 않는다.
            if lang.quotes.contains(c), !(c == "'" && prev.map(isWord) == true) {
                let multiline = lang.multilineQuotes.contains(c)
                var k = i + 1
                var closed = false
                while k < s.count {
                    if s[k] == "\\" { k += 2; continue }
                    if s[k] == c { closed = true; break }
                    if isBreak(s[k]), !multiline { break }
                    k += 1
                }
                if closed {
                    var kind = Kind.string
                    if lang.jsonKeys {
                        var n = k + 1
                        while n < s.count, s[n] == " " || s[n] == "\t" { n += 1 }
                        if n < s.count, s[n] == ":" { kind = .type }
                    }
                    mark(i, k + 1, kind); i = k + 1; continue
                }
                i += 1; continue
            }
            // 셸 변수
            if lang.dollarVariables, c == "$", i + 1 < s.count {
                let next = s[i + 1]
                if next == "{" {
                    var k = i + 2
                    while k < s.count, s[k] != "}", !isBreak(s[k]) { k += 1 }
                    let end = k < s.count && s[k] == "}" ? k + 1 : k
                    mark(i, end, .type); i = end; continue
                }
                if isWord(next) || "@#?*!$0123456789".contains(next) {
                    var k = i + 2
                    if isWord(next) { while k < s.count, isWord(s[k]) { k += 1 } }
                    mark(i, k, .type); i = k; continue
                }
            }
            // 숫자: 낱말 가운데의 숫자(x1, utf8)는 빼고, 0x1F·1_000·3.14·1e-9를 한 덩어리로
            if c.isASCII, c.isNumber, prev.map(isWord) != true {
                var k = i + 1
                while k < s.count {
                    let d = s[k]
                    if d.isASCII, d.isLetter || d.isNumber || d == "_" { k += 1; continue }
                    if d == ".", k + 1 < s.count, s[k + 1].isASCII, s[k + 1].isNumber { k += 1; continue }
                    if d == "-" || d == "+", s[k - 1] == "e" || s[k - 1] == "E", !(s[i] == "0" && i + 1 < s.count && (s[i + 1] == "x" || s[i + 1] == "X")) { k += 1; continue }
                    break
                }
                mark(i, k, .number); i = k; continue
            }
            // 기호를 붙인 낱말(@MainActor, #if)
            if lang.prefixes.contains(c), i + 1 < s.count, s[i + 1].isLetter || s[i + 1] == "_", prev.map(isWord) != true {
                var k = i + 1
                while k < s.count, isWord(s[k]) { k += 1 }
                mark(i, k, .keyword); i = k; continue
            }
            // 낱말
            if c.isLetter || c == "_" || (lang.dollarInWords && c == "$") {
                var k = i + 1
                while k < s.count, isWord(s[k]) { k += 1 }
                let word = String(s[i..<k])
                if lang.keywords.contains(word) { mark(i, k, .keyword) }
                else if lang.uppercaseTypes, let first = word.first, first.isUppercase, first.isASCII { mark(i, k, .type) }
                i = k; continue
            }
            i += 1
        }
        return split(s, kinds)
    }

    /// 줄바꿈 글자. `\r\n`은 Swift에서 글자 하나라서 따로 견준다.
    private static func isBreak(_ c: Character) -> Bool { c == "\n" || c == "\r\n" }

    private static let colors: [Kind: Color] = [
        .keyword: CodeColors.dynamic(CodeColors.keyword),
        .string: CodeColors.dynamic(CodeColors.string),
        .comment: CodeColors.dynamic(CodeColors.comment),
        .number: CodeColors.dynamic(CodeColors.number),
        .type: CodeColors.dynamic(CodeColors.type),
    ]

    /// 같은 종류가 이어진 글자를 한 덩어리로 묶어 줄마다 글을 만든다.
    private static func split(_ s: [Character], _ kinds: [Kind?]) -> [AttributedString] {
        var lines: [AttributedString] = []
        var line = AttributedString()
        var run = ""
        var runKind: Kind?
        func flushRun() {
            guard !run.isEmpty else { return }
            var part = AttributedString(run)
            if let runKind, let color = colors[runKind] { part[AttributeScopes.SwiftUIAttributes.ForegroundColorAttribute.self] = color }
            line.append(part)
            run = ""
        }
        for (k, c) in s.enumerated() {
            if isBreak(c) {
                flushRun(); lines.append(line); line = AttributedString(); runKind = nil
                continue
            }
            if kinds[k] != runKind { flushRun(); runKind = kinds[k] }
            run.append(c)
        }
        flushRun()
        lines.append(line)
        return lines
    }
}
