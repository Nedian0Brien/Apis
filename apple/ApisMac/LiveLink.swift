import Foundation
import Observation
import ApisProtocol
import ApisSync

/// 데몬의 상태(AgentStore)를 화면의 모델(ZoomModel)로 옮기는 다리.
/// 화면 코드는 예시 데이터 때와 같은 타입(Ticket, TicketRow, Turn, ToolStep, DockState)을 본다.
@MainActor
final class LiveLink {
    let store: AgentStore
    weak var model: ZoomModel?
    /// 이미 화면에 놓인 턴과 걸음. 새로 생긴 것만 나타나는 움직임을 준다.
    private var seenTurns: Set<String> = []
    private var seenSteps: Set<String> = []
    private var loaded: Set<String> = []
    private var lastStatus: [String: String] = [:]
    /// 결정 요청의 물음이 여럿일 때 모은 답(물음의 header → 고른 것)
    private var collected: [String: String] = [:]
    private var askingRequest: (agent: String, request: PermissionRequest, questions: [Question])?
    /// 판 아래에서 새 티켓을 만들 때 쓸 폴더
    var targetProject: String?

    struct Question { let header: String; let spec: AskSpec }
    /// 티켓마다 처음 읽은 작업대 저장본
    private var storedBench: [String: LiveBench.Stored] = [:]

    /// 작업대 파일의 이름: 앱이 만든 티켓은 만들 때 정한 열쇠, 그 밖은 에이전트 id
    static func benchKey(_ s: AgentSnapshot) -> String { s.labels?["apisBench"] ?? s.id }

    /// 작업대 도구(MCP) 설정: 앱에 실은 Node로 앱에 실은 스크립트를 띄운다
    static func benchServer(key: String) -> [String: JSONValue]? {
        guard let node = DaemonHost.nodeBinary(), let script = Bundle.main.url(forResource: "bench-mcp", withExtension: "mjs") else { return nil }
        return ["apis-bench": ["type": "stdio", "command": .string(node.path), "args": [.string(script.path)],
                               "env": ["APIS_BENCH_FILE": .string(LiveBench.eventsFile(key).path)]]]
    }
    static let alwaysLabel = "이런 작업은 늘 허락"

    /// 오른쪽 칸의 변경·파일(지금 보는 티켓의 폴더)
    let panes: PaneData

    /// 오른쪽 칸의 터미널(지금 보는 티켓의 폴더)
    let terminal: TerminalPaneData

    init(store: AgentStore) {
        self.store = store
        panes = PaneData(store: store)
        terminal = TerminalPaneData(hub: store.terminals)
        side = SideChatData(store: store)
    }

    /// 오른쪽 칸의 사이드 채팅(지금 보는 티켓의 곁의 마크)
    let side: SideChatData

    func attach(_ model: ZoomModel) {
        self.model = model
        observe()
        store.start()
        // 첫 실행 확인: 에이전트를 띄울 Claude Code가 이 Mac에 있는지(데몬은 사용자가 설치한 claude를 쓴다)
        if AppTools.remoteHost == nil, !Self.hasCommand("claude") {
            model.liveError("이 Mac에서 Claude Code(claude)를 찾지 못했다. Claude Code를 설치한 뒤 Apis를 다시 연다")
        }
    }

    static func hasCommand(_ name: String) -> Bool {
        (DaemonHost.loginEnvironment["PATH"] ?? "").split(separator: ":").contains { FileManager.default.isExecutableFile(atPath: "\($0)/\(name)") }
    }

    private func observe() {
        withObservationTracking {
            _ = store.revision
        } onChange: { [weak self] in
            Task { @MainActor in
                self?.sync()
                self?.observe()
            }
        }
    }

    // MARK: 옮기기

    func sync() {
        guard let model else { return }
        let agents = store.tickets
        var rows: [TicketRow] = []
        var tickets: [Ticket] = []
        var used: [String: Int] = [:]
        for a in agents {
            let s = a.snapshot
            var name = Self.title(of: a, timeline: store.timelines[a.id])
            used[name, default: 0] += 1
            if used[name]! > 1 { name += " (\(used[name]!))" }
            let state = rowState(a)
            let project = a.project?.projectName ?? URL(fileURLWithPath: s.cwd).lastPathComponent
            let built = Self.turns(from: store.timelines[a.id] ?? [], agent: s, cwd: s.cwd)
            var turns = built

            let bench = model.benches[a.id] ?? { let b = BenchModel(); model.benches[a.id] = b; return b }()
            let key = Self.benchKey(a.snapshot)
            if storedBench[key] == nil { storedBench[key] = LiveBench.load(key) }
            bench.labels = turns.map(\.request)
            bench.liveBase = LiveBench.base(for: key, turns: turns, stored: storedBench[key]!)
            let turnCount = turns.count
            let events = LiveBench.events(key)
            bench.liveAfter = { s in LiveBench.applyEvents(&s, events: events, turnCount: turnCount) }
            if bench.onEdit == nil {
                bench.onEdit = { [weak bench] in
                    guard let bench else { return }
                    LiveBench.save(key, state: bench.state(run: nil, now: Date().timeIntervalSinceReferenceDate, size: CGSize(width: 800, height: 600)))
                }
            }
            // 요청과 함께 전해진 작업대의 표시를 그 턴의 요청 아래에 둔다
            let benchNow = bench.state(run: nil, now: Date().timeIntervalSinceReferenceDate, size: CGSize(width: 800, height: 600))
            for i in turns.indices { turns[i].att = LiveBench.sentLines(benchNow, turn: i) }
            rows.append(TicketRow(name: name, state: state, project: project, when: Self.when(s.updatedAt), line: line(of: a, turns: turns)))
            let mark: MarkState = state == .ask ? .needsInput : state == .run ? .running : state == .new ? .done : .idle
            tickets.append(Ticket(id: a.id, title: name, repo: project, state: mark, column: .working, lastLine: rows.last!.line, turns: turns))
        }
        markNew(tickets, model: model)
        model.tickets = tickets
        if rows.map(\.name) != model.boardTickets.map(\.name) || rows.map(\.state) != model.boardTickets.map(\.state)
            || rows.map(\.line) != model.boardTickets.map(\.line) || rows.map(\.project) != model.boardTickets.map(\.project) {
            model.liveBoard(rows)
        }
        if model.ticketID.isEmpty || !tickets.contains(where: { $0.id == model.ticketID }), let first = tickets.first {
            model.ticketID = first.id
            store.watchTimeline(first.id)
        }
        syncDock(model)
        if let cwd = store.agents[model.ticketID]?.snapshot.cwd { panes.use(cwd: cwd); terminal.use(cwd: cwd) }
        side.model = model
        side.use(ticket: model.ticketID)
        if targetProject == nil { targetProject = UserDefaults.standard.stringArray(forKey: "projects")?.first ?? agents.first?.snapshot.cwd }
        model.boardDock.captionRest = targetProject.map { " · " + URL(fileURLWithPath: $0).lastPathComponent + "에서" } ?? ""
    }

    /// 새로 생긴 턴과 걸음에 나타나는 시각을 준다. 처음 받은 타임라인은 움직이지 않는다.
    private func markNew(_ tickets: [Ticket], model: ZoomModel) {
        for t in tickets {
            let first = !loaded.contains(t.id) && store.timelines[t.id] != nil && !(store.timelines[t.id] ?? []).isEmpty
            for turn in t.turns {
                if !seenTurns.contains(turn.id) {
                    seenTurns.insert(turn.id)
                    if !first, loaded.contains(t.id) {
                        model.sentBorn[turn.id] = model.now
                        model.landings += 1
                        if t.id == model.ticketID {
                            if let prev = model.ticket.turns.last?.id, prev != turn.id { model.pins[prev] = nil }
                            model.pins[turn.id] = .settled(.full)
                            model.anchor = .bottom
                        }
                    }
                }
                for step in turn.steps where !seenSteps.contains(step.id) {
                    seenSteps.insert(step.id)
                    if !first, loaded.contains(t.id) { model.sentBorn[step.id] = model.now }
                }
                if turn.done, let answer = turn.steps.last, !seenSteps.contains(answer.id + "-answer") {
                    seenSteps.insert(answer.id + "-answer")
                    if !first, loaded.contains(t.id) { model.sentBorn[turn.id + "-answer"] = model.now }
                }
            }
            if first { loaded.insert(t.id) }
        }
        model.busy(1.6)
    }

    private func rowState(_ a: AgentStore.Agent) -> TicketRow.State {
        let s = a.snapshot
        if !(store.permissions[a.id] ?? []).isEmpty { return .ask }
        if s.status == "running" || s.status == "initializing" { return .run }
        if s.archivedAt != nil { return .done }
        if s.requiresAttention == true { return .new }
        return .idle
    }

    private func line(of a: AgentStore.Agent, turns: [Turn]) -> String {
        if let p = store.permissions[a.id]?.first {
            return (p.title ?? p.name) + " 허가 대기"
        }
        if let err = a.snapshot.lastError, a.snapshot.status == "error" { return err }
        guard let last = turns.last else { return a.snapshot.status == "running" ? "시작하는 중" : "" }
        if !last.done, let tool = last.tools.last { return tool.name + " " + tool.target }
        if let answer = last.answer { return Self.firstLine(answer) }
        if let said = last.steps.last?.said { return Self.firstLine(said) }
        return Self.firstLine(last.request)
    }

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

    // MARK: 타임라인 → 턴

    static func turns(from entries: [TimelineEntry], agent: AgentSnapshot, cwd: String) -> [Turn] {
        var turns: [Turn] = []
        var drafts: [Draft] = []
        var request: String?
        var turnId = ""
        var metrics: [AgentSnapshotSessionMetric] = []
        func close(done: Bool) {
            guard let req = request else { return }
            let (time, tokens) = Self.metricText(metrics)
            turns.append(Turn(id: turnId, request: req, time: time, tokens: tokens, done: done, drafts))
            drafts = []; metrics = []; request = nil
        }
        for e in entries {
            if let m = e.turnMetrics { metrics = m }
            switch e.item {
            case .userMessage(let m):
                // 일하는 중에 끼워 넣은 말은 같은 턴의 사람의 말이다
                if request != nil, e.turnId != nil, e.turnId == currentTurnId(entries, before: e) {
                    drafts.append(.user(m.text))
                    continue
                }
                close(done: true)
                request = m.text.components(separatedBy: "\n\n[작업대에서 함께 전한 것]").first ?? m.text
                turnId = "t" + (m.messageId ?? String(e.seqStart))
            case .assistantMessage(let m):
                if request == nil { request = ""; turnId = "t\(e.seqStart)" }
                let text = m.text.trimmingCharacters(in: .whitespacesAndNewlines)
                if !text.isEmpty { drafts.append(.say(text)) }
            case .toolCall(let call):
                if request == nil { request = ""; turnId = "t\(e.seqStart)" }
                if let step = toolStep(call, cwd: cwd) { drafts.append(.tool(step)) }
            case .error(let err):
                if request == nil { request = ""; turnId = "t\(e.seqStart)" }
                drafts.append(.say("오류: " + err.message))
            default:
                break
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

    static func koreanDuration(_ v: String) -> String {
        // "3.8s", "1m 05s", "2m 10s", "1h 2m"
        var out = v
        out = out.replacingOccurrences(of: #"(\d+)h"#, with: "$1시간", options: .regularExpression)
        out = out.replacingOccurrences(of: #"(\d+)m(?!s)"#, with: "$1분", options: .regularExpression)
        out = out.replacingOccurrences(of: #"([\d.]+)ms"#, with: "$1밀리초", options: .regularExpression)
        out = out.replacingOccurrences(of: #"([\d.]+)s"#, with: "$1초", options: .regularExpression)
        return out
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

    static func toolStep(_ call: ToolCall, cwd: String) -> ToolStep? {
        let base: (name: String, detail: ToolDetail, status: String, error: JSONValue?)
        switch call {
        case .running(let c): base = (c.name, c.detail, "running", nil)
        case .completed(let c): base = (c.name, c.detail, "completed", nil)
        case .failed(let c): base = (c.name, c.detail, "failed", c.error)
        case .canceled(let c): base = (c.name, c.detail, "canceled", nil)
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
            if let code = d.code { step.summary = "\(Int(code))" }
        case .subAgent(let d):
            step = ToolStep(kind: .search, glyph: .canvas, name: "하위 에이전트", target: firstLine(d.description ?? d.subAgentType ?? "", limit: 80))
        case .plainText(let d):
            step = ToolStep(kind: .read, name: d.label ?? base.name, target: firstLine(d.text ?? "", limit: 80))
        case .plan(let d):
            step = ToolStep(kind: .read, name: "계획", target: firstLine(d.text, limit: 80))
            step.out = d.text.split(separator: "\n").prefix(40).map { CodeLine("", String($0)) }
        case .worktreeSetup:
            step = ToolStep(kind: .git, name: "워크트리", target: "")
        case .unknown, .unrecognized:
            step = ToolStep(kind: .read, name: base.name, target: "")
        }
        if base.status == "failed" {
            step.ok = false
            if case .string(let msg)? = base.error { step.note = firstLine(msg, limit: 160) }
            else if let obj = base.error?["message"]?.stringValue { step.note = firstLine(obj, limit: 160) }
        }
        if base.status == "canceled" { step.ok = false; step.note = "멈춤" }
        return step
    }

    // MARK: 받침

    /// 지금 보는 티켓의 받침: 일하는 중, 허가 요청.
    private func syncDock(_ model: ZoomModel) {
        guard let a = store.agents[model.ticketID] else { return }
        // 보고 있는 티켓의 결과는 이미 본 것이다(「안 본 결과」로 두지 않는다)
        if a.snapshot.requiresAttention == true, model.zoom > 0.5 { Task { await store.clearAttention(a.id) } }
        let running = a.snapshot.status == "running" || a.snapshot.status == "initializing"
        let was = lastStatus[a.id]
        lastStatus[a.id] = a.snapshot.status
        let perms = store.permissions[a.id] ?? []
        if let p = perms.first {
            if askingRequest?.request.id != p.id { present(p, agent: a, model: model) }
        } else if askingRequest != nil, askingRequest?.agent == a.id {
            askingRequest = nil
            collected = [:]
            if model.dock.asking != nil { model.liveClearAsk() }
        }
        if model.dock.working != running {
            model.liveWorking(running, finished: was == "running" && !running)
        }
        model.liveCaption(model: a.snapshot.model ?? a.snapshot.runtimeInfo?.model ?? nil, provider: a.snapshot.provider, mode: a.snapshot.currentModeId ?? nil)
    }

    private func present(_ p: PermissionRequest, agent a: AgentStore.Agent, model: ZoomModel) {
        var questions: [Question] = []
        if p.kind == "question", let qs = p.input?["questions"]?.arrayValue {
            for q in qs {
                guard let text = q["question"]?.stringValue else { continue }
                let header = q["header"]?.stringValue ?? text
                let opts = (q["options"]?.arrayValue ?? []).map { ($0["label"]?.stringValue ?? "", $0["description"]?.stringValue ?? "") }
                questions.append(Question(header: header, spec: AskSpec(kind: "pick", question: text, options: opts, multi: q["multiSelect"]?.boolValue ?? false)))
            }
        }
        if questions.isEmpty {
            var code = p.description ?? ""
            var question = "이 작업을 해도 될까요?"
            switch p.detail {
            case .shell(let d)?: code = d.command; question = "이 명령을 실행해도 될까요?"
            case .read(let d)?: code = Self.relative(d.filePath, cwd: a.snapshot.cwd); question = "이 파일을 읽어도 될까요?"
            case .edit(let d)?: code = Self.relative(d.filePath, cwd: a.snapshot.cwd); question = "이 파일을 고쳐도 될까요?"
            case .write(let d)?: code = Self.relative(d.filePath, cwd: a.snapshot.cwd); question = "이 파일을 써도 될까요?"
            case .fetch(let d)?: code = d.url; question = "이 주소를 열어도 될까요?"
            case .plan(let d)?: code = Self.firstLine(d.text, limit: 200); question = "이 계획대로 진행할까요?"
            default:
                if code.isEmpty { code = p.title ?? p.name }
            }
            if p.kind == "plan" { question = "이 계획대로 진행할까요?" }
            let always = (p.actions ?? []).first { $0.behavior == "allow" && $0.id != (p.actions ?? []).first(where: { $0.behavior == "allow" })?.id }?.label
            questions = [Question(header: "", spec: AskSpec(kind: "perm", question: question, place: Self.relative(a.snapshot.cwd, cwd: ""),  code: Self.firstLine(code, limit: 200), always: always.map { _ in "이런 작업은 늘 허락" } ?? ""))]
        }
        askingRequest = (a.id, p, questions)
        collected = [:]
        model.liveAsk(questions.map(\.spec))
    }

    /// 받침에서 고른 답. 모두 모이면 데몬에 보낸다. 참을 돌려주면 받침이 다음 물음으로 간다.
    func answer(_ label: String, typed: String) {
        guard let (agent, request, questions) = askingRequest else { return }
        Task {
            do {
                if request.kind == "question" {
                    let index = collected.count
                    if index < questions.count { collected[questions[index].header] = label }
                    guard collected.count >= questions.count else { return }
                    var input = request.input ?? [:]
                    input["answers"] = .object(collected.mapValues { .string($0) })
                    try await store.answer(agent, request: request, allow: true, updatedInput: input)
                } else if label == "허락" {
                    // 계획 승인은 데몬이 준 선택지(implement)로, 도구 허가는 그냥 허락
                    let first = (request.actions ?? []).first { $0.behavior == "allow" }
                    try await store.answer(agent, request: request, allow: true, actionId: first?.id)
                } else if label == Self.alwaysLabel || label == "이런 명령은 늘 허락" {
                    // 늘 허락: 데몬이 준 권한 제안(suggestions)을 그대로 돌려준다(Claude Code의 「다시 묻지 않기」)
                    try await store.answer(agent, request: request, allow: true, updatedPermissions: request.suggestions)
                } else {
                    // 「거절」이나 받침에 적은 글: 거절하고 적은 글을 이유로 보낸다
                    let reason = typed.isEmpty ? (label == "거절" ? nil : label) : typed
                    let deny = (request.actions ?? []).first { $0.behavior == "deny" }
                    try await store.answer(agent, request: request, allow: false, actionId: deny?.id, message: reason ?? "사용자가 거절했다")
                }
            } catch {
                model?.liveError(error.localizedDescription)
            }
        }
    }

    // MARK: 시키기

    func send(_ text: String, to agentId: String, steer: Bool = false) {
        Task {
            do { try await store.send(agentId, text: text, steer: steer) }
            catch { model?.liveError(error.localizedDescription) }
        }
    }

    func cancel(_ agentId: String) {
        Task {
            do { try await store.cancel(agentId) } catch { model?.liveError(error.localizedDescription) }
        }
    }

    // MARK: 커진 마크에서 고른 값

    static func modelId(_ label: String) -> String? {
        let parts = label.split(separator: " ")
        guard parts.count == 2, ["Fable", "Opus", "Sonnet", "Haiku"].contains(String(parts[0])) else { return nil }
        return "claude-" + parts[0].lowercased() + "-" + parts[1].replacingOccurrences(of: ".", with: "-")
    }
    static let effortIds = ["낮음": "low", "보통": "medium", "높음": "high", "아주 높음": "xhigh", "최대": "max"]
    static let modeIds = ["매번 묻기": "default", "고칠 때 묻지 않음": "acceptEdits", "계획만": "plan", "묻지 않음": "bypassPermissions"]

    /// 지금 보는 티켓에 바로 적용한다(다음 턴부터).
    func apply(_ key: String, _ value: String, to agentId: String) {
        Task {
            do {
                switch key {
                case "model": if let id = Self.modelId(value) { try await store.setModel(agentId, model: id) }
                case "effort": if let id = Self.effortIds[value] { try await store.setThinking(agentId, option: id) }
                case "perm": if let id = Self.modeIds[value] { try await store.setMode(agentId, mode: id) }
                default: break
                }
            } catch {
                model?.liveError(error.localizedDescription)
            }
        }
    }

    /// 판 아래의 마크에게 시킨 새 일: 고른 프로젝트 폴더에서 새 에이전트를 만든다.
    /// 글 앞에 `@이름`을 붙이면 그 이름의 프로젝트(아는 에이전트들의 폴더)에서 만든다.
    func create(_ text: String) {
        var prompt = text
        var cwd = targetProject ?? NSHomeDirectory()
        if prompt.hasPrefix("@"), let space = prompt.firstIndex(of: " ") {
            let name = String(prompt[prompt.index(after: prompt.startIndex)..<space])
            if let match = knownProjects.first(where: { URL(fileURLWithPath: $0).lastPathComponent == name }) {
                cwd = match
                prompt = String(prompt[space...]).trimmingCharacters(in: .whitespaces)
            }
        }
        let settings = model?.settings ?? [:]
        let provider = ["Codex": "codex", "OpenCode": "opencode"][settings["provider"] ?? ""] ?? "claude"
        Task {
            do {
                let claude = provider == "claude"
                let key = UUID().uuidString.lowercased()
                let id = try await store.create(
                    cwd: cwd, prompt: prompt, provider: provider,
                    model: claude ? settings["model"].flatMap(Self.modelId) : nil,
                    modeId: claude ? settings["perm"].flatMap { Self.modeIds[$0] } : nil,
                    thinking: claude ? settings["effort"].flatMap { Self.effortIds[$0] } : nil,
                    title: nil,
                    mcpServers: Self.benchServer(key: key),
                    labels: ["apisBench": key]
                )
                targetProject = cwd
                if !id.isEmpty { model?.liveCreated(id) }
            } catch {
                model?.liveError(error.localizedDescription)
            }
        }
    }

    /// 사람이 고른 프로젝트 폴더(앱 설정에 남는다)
    func addProject(_ path: String) {
        var list = UserDefaults.standard.stringArray(forKey: "projects") ?? []
        list.removeAll { $0 == path }
        list.insert(path, at: 0)
        UserDefaults.standard.set(list, forKey: "projects")
        targetProject = path
        sync()
    }

    /// 아는 프로젝트 폴더(고른 폴더, 티켓들의 폴더)
    var knownProjects: [String] {
        var out: [String] = UserDefaults.standard.stringArray(forKey: "projects") ?? []
        for a in store.tickets where !out.contains(a.snapshot.cwd) { out.append(a.snapshot.cwd) }
        return out
    }

    func open(_ agentId: String) {
        store.watchTimeline(agentId)
        Task { await store.clearAttention(agentId) }
        lastStatus[agentId] = store.agents[agentId]?.snapshot.status
        askingRequest = nil
        collected = [:]
        sync()
    }

    func finish(_ agentId: String) {
        Task {
            do { try await store.archive(agentId) } catch { model?.liveError(error.localizedDescription) }
        }
    }

    func branch(_ agentId: String) -> String? {
        let checkout = store.agents[agentId]?.project?.checkout
        return checkout?["currentBranch"]?.stringValue ?? checkout?["branch"]?.stringValue
    }
}
