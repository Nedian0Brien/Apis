import Foundation
import ApisProtocol
import ApisSync

/// 데몬의 타임라인을 화면의 턴(Turn, ToolStep)으로 옮긴다. Mac 앱과 iPhone·iPad 앱이 함께 쓴다.
enum TimelineMapper {
    static func firstLine(_ text: String, limit: Int = 80) -> String {
        let line = text.split(whereSeparator: \.isNewline).first.map(String.init) ?? text
        let t = line.trimmingCharacters(in: .whitespaces)
        return t.count > limit ? String(t.prefix(limit - 1)) + "…" : t
    }

    static func title(of a: AgentStore.Agent, timeline: [TimelineEntry]?) -> String {
        if let t = a.snapshot.title?.trimmingCharacters(in: .whitespacesAndNewlines), !t.isEmpty { return firstLine(t, limit: 40) }
        for e in timeline ?? [] { if case .userMessage(let m) = e.item { return firstLine(m.text, limit: 40) } }
        return "새 티켓"
    }

    static func when(_ iso: String) -> String {
        let f = ISO8601DateFormatter()
        f.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        guard let d = f.date(from: iso) ?? ISO8601DateFormatter().date(from: iso) else { return "" }
        let s = Date().timeIntervalSince(d)
        if s < 60 { return "방금" }
        if s < 3600 { return "\(Int(s / 60))분 전" }
        if s < 86400 { return "\(Int(s / 3600))시간 전" }
        if s < 172800 { return "어제" }
        return "\(Int(s / 86400))일 전"
    }


    static func turns(from entries: [TimelineEntry], agent: AgentSnapshot, cwd: String) -> [Turn] {
        var turns: [Turn] = []
        var drafts: [Draft] = []
        var request: String?
        var turnId = ""
        var metrics: [AgentSnapshotSessionMetric] = []
        var first: Date?, last: Date?
        /// 마지막으로 계획 파일(`~/.claude/plans/…`)에 쓴 글. 빈 값으로 온 계획 제출(ExitPlanMode)에 쓴다
        var lastPlan: String?
        func close(done: Bool) {
            guard let req = request else { return }
            var (time, tokens) = Self.metricText(metrics)
            // 끝난 턴의 걸린 시간이 아직 안 왔으면 처음과 마지막 기록의 시각으로 잰다
            if done, time.isEmpty, let a = first, let b = last, b > a { time = koreanDuration(String(format: "%.1fs", b.timeIntervalSince(a))) }
            var turn = Turn(id: turnId, request: req, time: time, tokens: tokens, done: done, drafts)
            if !done { turn.started = first }
            turns.append(turn)
            drafts = []; metrics = []; request = nil; first = nil; last = nil
        }
        for e in entries {
            if let m = e.turnMetrics { metrics = m }
            let at = parseDate(e.timestamp)
            switch e.item {
            case .userMessage(let m):
                // 일하는 중에 끼워 넣은 말은 같은 턴의 사람의 말이다
                if request != nil, e.turnId != nil, e.turnId == currentTurnId(entries, before: e) {
                    drafts.append(.user(m.text))
                    continue
                }
                close(done: true)
                request = m.text.components(separatedBy: "\n\n[작업대에서 함께 전한 것]").first?.components(separatedBy: "\n\n[오른쪽 칸에서 함께 전한 것]").first ?? m.text
                turnId = "t" + (m.messageId ?? String(e.seqStart))
            case .assistantMessage(let m):
                if request == nil { request = ""; turnId = "t\(e.seqStart)" }
                let text = m.text.trimmingCharacters(in: .whitespacesAndNewlines)
                if !text.isEmpty { drafts.append(.say(text)) }
            case .toolCall(let call):
                if request == nil { request = ""; turnId = "t\(e.seqStart)" }
                if let text = planFileText(call) { lastPlan = text }
                if var step = planStep(call, fallback: lastPlan) ?? toolStep(call, cwd: cwd) {
                    if case .running = call { step.running = true }
                    drafts.append(.tool(step))
                }
            case .reasoning(let r):
                // 생각: 이어진 생각은 한 장으로 모은다
                if request == nil { request = ""; turnId = "t\(e.seqStart)" }
                let text = r.text.trimmingCharacters(in: .whitespacesAndNewlines)
                guard !text.isEmpty else { break }
                if case .tool(var last)? = drafts.last, last.key == "reasoning" {
                    last.out = (last.out ?? []) + [CodeLine("", "")] + text.split(separator: "\n").map { CodeLine("", String($0)) }
                    last.out = Array(last.out!.prefix(60))
                    drafts[drafts.count - 1] = .tool(last)
                } else {
                    var step = ToolStep(kind: .read, glyph: .canvas, name: "생각", target: firstLine(text, limit: 80))
                    step.key = "reasoning"
                    step.out = text.split(separator: "\n").prefix(60).map { CodeLine("", String($0)) }
                    drafts.append(.tool(step))
                }
            case .todo(let t):
                // 할 일 목록: 한 턴에는 마지막 모습 하나만 둔다
                if request == nil { request = ""; turnId = "t\(e.seqStart)" }
                drafts.removeAll { if case .tool(let x) = $0 { return x.key == "todo" }; return false }
                let done = t.items.filter(\.completed).count
                var step = ToolStep(kind: .read, glyph: .canvas, name: "할 일", target: "\(done)/\(t.items.count) 끝")
                step.key = "todo"
                step.out = t.items.map { i in
                    let mark = i.completed ? "☑" : i.status == "in_progress" ? "▸" : "☐"
                    return CodeLine(i.completed ? "c" : "", mark + " " + (i.status == "in_progress" ? (i.activeForm ?? i.text) : i.text))
                }
                drafts.append(.tool(step))
            case .error(let err):
                if request == nil { request = ""; turnId = "t\(e.seqStart)" }
                drafts.append(.say("오류: " + err.message))
            case .compaction(let c):
                // 대화 줄임: 에이전트가 앞 대화를 요약해 컨텍스트를 비웠다. 같은 자리의 시작·끝은 한 줄로 둔다
                if request == nil { request = ""; turnId = "t\(e.seqStart)" }
                let done = c.status != "loading"
                let size = c.preTokens.map { " · " + Self.tokenWords(Int($0)) + "에서" } ?? ""
                let why = c.trigger == "manual" ? "요청으로 " : ""
                var step = ToolStep(kind: .read, glyph: .canvas, name: "대화 줄임", target: done ? why + "앞 대화를 요약했다" + size : "앞 대화를 요약하는 중")
                step.key = "compaction"
                step.running = !done
                if case .tool(let prev)? = drafts.last, prev.key == "compaction", prev.running { drafts[drafts.count - 1] = .tool(step) }
                else { drafts.append(.tool(step)) }
            case .notification(let n):
                // 데몬·프로바이더의 알림(정보·주의·오류)
                if request == nil { request = ""; turnId = "t\(e.seqStart)" }
                let head = n.level == "error" ? "오류: " : n.level == "warning" ? "주의: " : ""
                drafts.append(.say(head + n.message))
            case .providerSwitch(let sw):
                // 다른 프로바이더로 넘겨 이어 간 자리
                if request == nil { request = ""; turnId = "t\(e.seqStart)" }
                let from = sw.fromModel.map { "\(sw.fromProvider) \($0)" } ?? sw.fromProvider
                let to = sw.toModel.map { "\(sw.toProvider) \($0)" } ?? sw.toProvider
                var step = ToolStep(kind: .read, glyph: .canvas, name: "프로바이더 바꿈", target: from + " → " + to)
                step.key = "provider-switch"
                drafts.append(.tool(step))
            default:
                break
            }
            if request != nil, let at {
                if first == nil { first = at }
                last = at
            }
        }
        let running = agent.status == "running" || agent.status == "initializing"
        close(done: !running)
        return turns
    }

    private static func currentTurnId(_ entries: [TimelineEntry], before e: TimelineEntry) -> String? {
        var last: String?
        for x in entries {
            if x.seqStart >= e.seqStart { break }
            if case .userMessage = x.item { continue }
            if let t = x.turnId { last = t }
        }
        return last
    }

    /// 토큰 수를 읽기 쉬운 말로(12.3만, 8,400)
    static func tokenWords(_ n: Int) -> String {
        n >= 10_000 ? String(format: "%.1f만 토큰", Double(n) / 10_000).replacingOccurrences(of: ".0만", with: "만") : "\(n.formatted()) 토큰"
    }

    static func metricText(_ metrics: [AgentSnapshotSessionMetric]) -> (String, String) {
        var time = "", tokens = ""
        for m in metrics {
            let label = m.label.lowercased()
            if label == "elapsed" { time = koreanDuration(m.value) }
            if label == "tokens" {
                let nums = m.value.split(whereSeparator: { !$0.isNumber && $0 != "." && $0 != "k" && $0 != "K" && $0 != "M" }).compactMap { parseCount(String($0)) }
                let total = nums.reduce(0, +)
                if total > 0 { tokens = (total >= 1000 ? String(format: "%.1fk", Double(total) / 1000) : "\(total)") + " 토큰" }
            }
        }
        return (time, tokens)
    }

    private static func parseCount(_ s: String) -> Int? {
        let lower = s.lowercased()
        if lower.hasSuffix("k"), let v = Double(lower.dropLast()) { return Int(v * 1000) }
        if lower.hasSuffix("m"), let v = Double(lower.dropLast()) { return Int(v * 1_000_000) }
        return Int(lower) ?? Double(lower).map { Int($0) }
    }

    nonisolated(unsafe) private static let isoFrac: ISO8601DateFormatter = {
        let f = ISO8601DateFormatter(); f.formatOptions = [.withInternetDateTime, .withFractionalSeconds]; return f
    }()
    nonisolated(unsafe) private static let isoPlain = ISO8601DateFormatter()
    static func parseDate(_ s: String) -> Date? { isoFrac.date(from: s) ?? isoPlain.date(from: s) }

    static func koreanDuration(_ v: String) -> String {
        // "3.8s", "1m 05s", "2m 10s", "1h 2m"
        var out = v
        out = out.replacingOccurrences(of: #"(\d+)h"#, with: "$1시간", options: .regularExpression)
        out = out.replacingOccurrences(of: #"(\d+)m(?!s)"#, with: "$1분", options: .regularExpression)
        out = out.replacingOccurrences(of: #"([\d.]+)ms"#, with: "$1밀리초", options: .regularExpression)
        out = out.replacingOccurrences(of: #"([\d.]+)s"#, with: "$1초", options: .regularExpression)
        return out
    }

    nonisolated(unsafe) private static var lineCache: [String: Int] = [:]

    /// 바뀐 글이 지금 파일의 몇째 줄에서 시작하는지(이 기기에 그 파일이 있을 때만). 찾지 못하면 nil.
    static func editLine(path: String?, cwd: String, newString: String?) -> Int? {
        guard let path, let new = newString, !new.isEmpty else { return nil }
        let full = path.hasPrefix("/") ? path : (cwd as NSString).appendingPathComponent(path)
        let key = full + "\u{0}" + new
        if let hit = lineCache[key] { return hit }
        var found: Int?
        if let text = try? String(contentsOfFile: full, encoding: .utf8), let r = text.range(of: new) {
            found = text[..<r.lowerBound].reduce(1) { $1 == "\n" ? $0 + 1 : $0 }
        }
        if lineCache.count > 2000 { lineCache.removeAll() }
        if let found { lineCache[key] = found }   // 못 찾으면 다음에 다시 본다(파일이 아직 안 써졌을 수 있다)
        return found
    }

    static func relative(_ path: String, cwd: String) -> String {
        // macOS의 /tmp는 /private/tmp다. 같은 자리로 본다
        func norm(_ p: String) -> String { p.hasPrefix("/private/") ? String(p.dropFirst(8)) : p }
        let path = norm(path), cwd = norm(cwd)
        if !cwd.isEmpty, path.hasPrefix(cwd + "/") { return String(path.dropFirst(cwd.count + 1)) }
        let home = NSHomeDirectory()
        if path.hasPrefix(home) { return "~" + path.dropFirst(home.count) }
        return path
    }

    /// 긴 글을 카드의 줄로. 넘치면 끝에 몇 줄 더 있는지 적는다.
    static func textLines(_ text: String, limit: Int) -> [CodeLine] {
        let lines = text.split(separator: "\n", omittingEmptySubsequences: false)
        var out = lines.prefix(limit).map { CodeLine("", String($0)) }
        if lines.count > limit { out.append(CodeLine("", "… \(lines.count - limit)줄 더")) }
        return out
    }

    static func prettyJSON(_ v: JSONValue) -> String {
        if case .string(let s) = v { return s }
        let e = JSONEncoder(); e.outputFormatting = [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes]
        return (try? e.encode(v)).flatMap { String(data: $0, encoding: .utf8) } ?? ""
    }

    static func inlineJSON(_ v: JSONValue) -> String {
        if case .string(let s) = v { return s }
        if case .object(let o) = v, o.count == 1, let only = o.values.first, case .string(let s) = only { return s }
        let e = JSONEncoder(); e.outputFormatting = [.sortedKeys, .withoutEscapingSlashes]
        return (try? e.encode(v)).flatMap { String(data: $0, encoding: .utf8) } ?? ""
    }

    /// 도구 호출이 계획 파일(`/.claude/plans/`)을 통째로 쓴 것이면 그 글
    static func planFileText(_ call: ToolCall) -> String? {
        let detail: ToolDetail
        switch call {
        case .running(let c): detail = c.detail
        case .completed(let c): detail = c.detail
        default: return nil
        }
        guard case .write(let d) = detail, d.filePath.contains("/.claude/plans/"), let text = d.content, !text.isEmpty else { return nil }
        return text
    }

    /// 계획의 첫 줄에서 제목 기호(`# `)를 걷은 것
    static func planTitle(_ text: String) -> String {
        let line = firstLine(text, limit: 200)
        return line.replacingOccurrences(of: #"^#{1,6}\s+"#, with: "", options: .regularExpression)
    }

    /// 계획 파일의 글을 마지막 쓰기에서 찾는다(계획 승인 받침이 계획 전문을 보이는 데 쓴다)
    static func latestPlanText(_ entries: [TimelineEntry]) -> String? {
        var found: String?
        for e in entries { if case .toolCall(let call) = e.item, let text = planFileText(call) { found = text } }
        return found
    }

    /// 계획 제출(ExitPlanMode)이 계획 글 없이 왔을 때(요즘 Claude Code는 계획을 파일로 쓰고 빈 값으로 제출한다): 마지막 계획 파일 글로 계획 카드를 만든다
    static func planStep(_ call: ToolCall, fallback: String?) -> ToolStep? {
        let name: String, detail: ToolDetail, status: String, metadata: [String: JSONValue]?
        switch call {
        case .running(let c): (name, detail, status, metadata) = (c.name, c.detail, "running", c.metadata)
        case .completed(let c): (name, detail, status, metadata) = (c.name, c.detail, "completed", c.metadata)
        case .failed(let c): (name, detail, status, metadata) = (c.name, c.detail, "failed", c.metadata)
        case .canceled(let c): (name, detail, status, metadata) = (c.name, c.detail, "canceled", c.metadata)
        case .unrecognized: return nil
        }
        guard name == "ExitPlanMode" || name == "plan_approval", let text = fallback else { return nil }
        if case .plan = detail { return nil }
        // 원본 매퍼처럼 끝남은 승인, 실패는 거절로 본다
        let approved: Bool? = metadata?["approved"]?.boolValue ?? (status == "completed" ? true : status == "failed" ? false : nil)
        let title = status == "canceled" ? "취소한 계획" : approved == false ? "거절한 계획" : approved == true ? "승인한 계획" : "계획"
        var step = ToolStep(kind: .read, glyph: .canvas, name: title, target: firstLine(planTitle(text), limit: 80))
        step.key = "plan"
        if approved == false || status == "canceled" { step.ok = false }
        step.out = textLines(text, limit: 200)
        return step
    }

    static func toolStep(_ call: ToolCall, cwd: String) -> ToolStep? {
        let base: (name: String, detail: ToolDetail, status: String, error: JSONValue?, metadata: [String: JSONValue]?)
        switch call {
        case .running(let c): base = (c.name, c.detail, "running", nil, c.metadata)
        case .completed(let c): base = (c.name, c.detail, "completed", nil, c.metadata)
        case .failed(let c): base = (c.name, c.detail, "failed", c.error, c.metadata)
        case .canceled(let c): base = (c.name, c.detail, "canceled", nil, c.metadata)
        case .unrecognized: return nil
        }
        var step: ToolStep
        // 작업대 도구(apis-bench): 시안의 「작업대」 카드로
        if base.name.hasPrefix("mcp__apis-bench__") {
            let action = String(base.name.dropFirst("mcp__apis-bench__".count))
            var input: JSONValue?
            if case .unknown(let u) = base.detail { input = u.input }
            let id = input?["id"]?.stringValue ?? ""
            switch action {
            case "bench_check": step = ToolStep(kind: .canvas, name: "작업대", target: "할 일 체크", summary: id)
            case "bench_reply": step = ToolStep(kind: .canvas, name: "작업대", target: "댓글에 답", summary: firstLine(input?["text"]?.stringValue ?? id, limit: 40))
            default: step = ToolStep(kind: .canvas, name: "작업대", target: "메모", summary: firstLine(input?["text"]?.stringValue ?? "", limit: 40))
            }
            if base.status == "failed" { step.ok = false }
            return step
        }
        switch base.detail {
        case .shell(let d):
            let cmd = d.command.trimmingCharacters(in: .whitespacesAndNewlines)
            let isGit = cmd.hasPrefix("git ") || cmd.hasPrefix("gh ")
            step = ToolStep(kind: isGit ? .git : .terminal, name: isGit ? "git" : "터미널", target: firstLine(cmd, limit: 120))
            if let out = d.output, !out.isEmpty {
                let lines = out.split(separator: "\n", omittingEmptySubsequences: false).suffix(60)
                step.out = lines.map { CodeLine("", String($0)) }
                step.summary = firstLine(String(lines.last(where: { !$0.trimmingCharacters(in: .whitespaces).isEmpty }) ?? ""), limit: 40)
            }
            if let code = d.exitCode { step.code = Int(code); step.ok = code == 0 }
        case .read(let d):
            step = ToolStep(kind: .read, name: "읽기", target: relative(d.filePath, cwd: cwd))
            if let off = d.offset, let lim = d.limit { step.summary = "\(Int(off))–\(Int(off + lim))줄" }
            else if let content = d.content { step.summary = "\(content.split(separator: "\n").count)줄" }
            // 읽은 내용: 펼치면 보인다
            if let content = d.content, !content.isEmpty { step.out = textLines(content, limit: 200) }
        case .edit(let d):
            step = ToolStep(kind: .edit, name: "수정", target: relative(d.filePath, cwd: cwd))
            var diff: [CodeLine] = []
            if let u = d.unifiedDiff, !u.isEmpty {
                for l in u.split(separator: "\n", omittingEmptySubsequences: false) {
                    let s = String(l)
                    if s.hasPrefix("+++") || s.hasPrefix("---") || s.hasPrefix("diff ") || s.hasPrefix("index ") { continue }
                    diff.append(CodeLine(s.hasPrefix("@@") ? "h" : s.hasPrefix("+") ? "a" : s.hasPrefix("-") ? "d" : "c", s))
                }
            } else {
                // 데몬이 줄 번호 없이 바뀐 글만 줄 때: 지금 파일에서 새 글이 놓인 줄을 찾아 머리줄을 만든다
                if let line = editLine(path: d.filePath, cwd: cwd, newString: d.newString) {
                    diff.append(CodeLine("h", "@@ -\(line) +\(line) @@"))
                }
                for l in (d.oldString ?? "").split(separator: "\n", omittingEmptySubsequences: false) where d.oldString != nil { diff.append(CodeLine("d", "-" + l)) }
                for l in (d.newString ?? "").split(separator: "\n", omittingEmptySubsequences: false) where d.newString != nil { diff.append(CodeLine("a", "+" + l)) }
            }
            step.added = diff.filter { $0.kind == "a" }.count
            step.removed = diff.filter { $0.kind == "d" }.count
            step.diff = Array(diff.prefix(400))
        case .write(let d):
            step = ToolStep(kind: .edit, name: "쓰기", target: relative(d.filePath, cwd: cwd))
            let lines = (d.content ?? "").split(separator: "\n", omittingEmptySubsequences: false)
            step.added = d.content == nil ? nil : lines.count
            step.removed = d.content == nil ? nil : 0
            step.diff = lines.prefix(200).map { CodeLine("a", "+" + $0) }
        case .search(let d):
            let web = d.webResults != nil || (d.toolName ?? "").lowercased().contains("web")
            step = ToolStep(kind: web ? .web : .search, name: web ? "웹 검색" : "검색", target: firstLine(d.query, limit: 80))
            if let n = d.numMatches { step.summary = "\(Int(n))곳" } else if let n = d.numFiles { step.summary = "파일 \(Int(n))개" }
            if let files = d.filePaths, !files.isEmpty { step.out = files.prefix(40).map { CodeLine("", relative($0, cwd: cwd)) } }
            else if let content = d.content, !content.isEmpty {
                step.out = content.split(separator: "\n").prefix(40).map { CodeLine("", String($0)) }
            }
        case .fetch(let d):
            step = ToolStep(kind: .web, name: "웹", target: d.url)
            if let code = d.code { step.summary = "\(Int(code))" + (d.codeText.map { " " + $0 } ?? "") }
            var out: [CodeLine] = []
            if let prompt = d.prompt, !prompt.isEmpty { out.append(CodeLine("h", "물음: " + firstLine(prompt, limit: 200))) }
            if let result = d.result, !result.isEmpty { out += textLines(result, limit: 200) }
            if !out.isEmpty { step.out = out }
        case .subAgent(let d):
            step = ToolStep(kind: .search, glyph: .canvas, name: "하위 에이전트", target: firstLine(d.description ?? d.subAgentType ?? "", limit: 80))
            if let type = d.subAgentType, d.description != nil { step.summary = type }
            // 하위 에이전트가 한 일: 도구 하나씩, 그다음 기록
            var out: [CodeLine] = (d.actions ?? []).map { CodeLine("", "▸ " + $0.toolName + ($0.summary.map { "  " + firstLine($0, limit: 120) } ?? "")) }
            if let log = d.log, !log.isEmpty { if !out.isEmpty { out.append(CodeLine("", "")) }; out += textLines(log, limit: 120) }
            if !out.isEmpty { step.out = out }
        case .plainText(let d):
            step = ToolStep(kind: .read, name: d.label ?? base.name, target: firstLine(d.text ?? "", limit: 80))
            if let text = d.text, text.contains("\n") { step.out = textLines(text, limit: 200) }
        case .plan(let d):
            // 계획의 결말(원본 `resolvePlanOutcome`): 취소, 거절(metadata.approved false), 승인, 기다림
            let approved = base.metadata?["approved"]?.boolValue
            let name = base.status == "canceled" ? "취소한 계획" : approved == false ? "거절한 계획" : approved == true ? "승인한 계획" : "계획"
            step = ToolStep(kind: .read, glyph: .canvas, name: name, target: firstLine(planTitle(d.text), limit: 80))
            step.key = "plan"
            if approved == false || base.status == "canceled" { step.ok = false }
            step.out = textLines(d.text, limit: 200)
        case .worktreeSetup(let d):
            step = ToolStep(kind: .git, name: "워크트리", target: d.branchName)
            step.summary = relative(d.worktreePath, cwd: cwd)
            var out: [CodeLine] = []
            for c in d.commands {
                let mark = c.status == "failed" || (c.exitCode ?? 0) != 0 ? "✕" : c.status == "running" ? "▸" : "✓"
                out.append(CodeLine("h", mark + " $ " + c.command))
                if let log = c.log, !log.isEmpty { out += textLines(log, limit: 40) }
            }
            if out.isEmpty, !d.log.isEmpty { out = textLines(d.log, limit: 120) }
            if d.truncated == true { out.append(CodeLine("", "… 앞부분 생략")) }
            if !out.isEmpty { step.out = out }
            if d.commands.contains(where: { $0.status == "failed" }) { step.ok = false }
        case .unknown(let d):
            // 이름만 아는 도구: 넘긴 값과 받은 값을 그대로 보인다
            step = ToolStep(kind: .read, name: base.name, target: "")
            var out: [CodeLine] = []
            if let input = d.input, input != .null {
                step.target = firstLine(inlineJSON(input), limit: 100)
                out.append(CodeLine("h", "넘긴 값")); out += textLines(prettyJSON(input), limit: 80)
            }
            if let output = d.output, output != .null {
                out.append(CodeLine("h", "받은 값")); out += textLines(prettyJSON(output), limit: 120)
            }
            if !out.isEmpty { step.out = out }
        case .unrecognized(let v):
            step = ToolStep(kind: .read, name: base.name, target: "")
            step.out = textLines(prettyJSON(v), limit: 120)
        }
        if base.status == "failed" {
            step.ok = false
            if case .string(let msg)? = base.error { step.note = firstLine(msg, limit: 160) }
            else if let obj = base.error?["message"]?.stringValue { step.note = firstLine(obj, limit: 160) }
        }
        if base.status == "canceled" { step.ok = false; step.note = "멈춤" }
        return step
    }

}
