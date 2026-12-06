import Foundation
import Observation
import ApisProtocol
import ApisSync

/// 데몬의 상태(AgentStore)를 화면의 모델(ZoomModel)로 옮기는 다리.
/// 화면 코드는 Ticket, TicketRow, Turn, ToolStep, DockState를 본다.
@MainActor
final class LiveLink {
    let store: AgentStore
    weak var model: ZoomModel?
    /// 이미 화면에 놓인 턴과 걸음. 새로 생긴 것만 나타나는 움직임을 준다.
    private var seenTurns: Set<String> = []
    /// 티켓마다 지난번에 만든 이름과 턴(타임라인 판·상태·제목·폴더가 같으면 다시 쓴다)
    private var turnCache: [String: (key: String, title: String, turns: [Turn])] = [:]
    private var benchBuilt: [String: String] = [:]
    private var seenSteps: Set<String> = []
    private var loaded: Set<String> = []
    private var lastStatus: [String: String] = [:]
    /// 「나중에」를 고른 워크트리(같은 커밋에서는 다시 묻지 않는다)
    var mergeLater: [String: String] = [:]
    /// 결정 요청의 물음이 여럿일 때 모은 답(물음의 header → 고른 것)
    private var collected: [String: String] = [:]
    private var askingRequest: (agent: String, request: PermissionRequest, questions: [Question])?
    /// 판 아래에서 새 티켓을 만들 때 쓸 폴더
    var targetProject: String?
    /// 사람이 「프로젝트 추가」로 고른 폴더인지(고르지 않았으면 홈 레포의 포인터로 찾는다)
    var targetChosen = false
    /// 홈 레포의 포인터로 레포를 찾는 중인 새 티켓(칸반의 「레포 찾는 중」 줄)
    struct Seeking { let id = UUID(); let name: String; let prompt: String }
    private(set) var seeking: [Seeking] = []

    /// 홈 레포: 지침(AGENTS.md)과 분야 포인터(areas/)가 있는 레포
    static var homeRepo: String? {
        let path = UserDefaults.standard.string(forKey: "homeRepo") ?? NSHomeDirectory() + "/home"
        let fm = FileManager.default
        return fm.fileExists(atPath: path + "/AGENTS.md") && fm.fileExists(atPath: path + "/areas") ? path : nil
    }

    struct Question { let header: String; let spec: AskSpec }
    /// 티켓마다 처음 읽은 작업대 저장본
    private var storedBench: [String: LiveBench.Stored] = [:]
    /// 「봤음」을 보내는 중인 티켓(겹쳐 보내지 않는다)
    private var clearing: Set<String> = []

    /// 작업대 파일의 이름: 앱이 만든 티켓은 만들 때 정한 열쇠, 그 밖은 에이전트 id
    static func benchKey(_ s: AgentSnapshot) -> String { s.labels?["apisBench"] ?? s.id }

    /// 작업대 도구(MCP) 설정: 앱에 실은 Node로 앱에 실은 스크립트를 띄운다
    static func benchServer(key: String) -> [String: CreateAgentRequestMessageConfigMcpServersValue]? {
        guard let node = DaemonHost.nodeBinary(), let script = Bundle.main.url(forResource: "bench-mcp", withExtension: "mjs") else { return nil }
        return ["apis-bench": .stdio(CreateAgentRequestMessageConfigMcpServersValueStdio(
            command: node.path, args: [script.path], env: ["APIS_BENCH_FILE": LiveBench.eventsFile(key).path]
        ))]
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
        schedules = ScheduleData(store: store)
    }

    /// 예약 작업
    let schedules: ScheduleData

    /// 오른쪽 칸의 사이드 채팅(지금 보는 티켓의 곁의 마크)
    let side: SideChatData
    /// 오른쪽 칸의 브라우저
    let browser = BrowserData()

    func attach(_ model: ZoomModel) {
        self.model = model
        observe()
        store.start()
        // 처음 여는 사람: 빈 창에서 마크가 안내하며 창을 차례로 연다(에이전트 찾기도 안내가 한다)
        if Guide.shouldStart() {
            let guide = Guide(model: model)
            model.guide = guide
            guide.begin()
            return
        }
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
        Perf.measure({ Perf.syncs += 1; Perf.syncSeconds += $0 }) { syncNow() }
    }

    private func syncNow() {
        guard let model, !PerfReplay.active else { return }
        let agents = store.tickets
        var rows: [TicketRow] = []
        var tickets: [Ticket] = []
        var used: [String: Int] = [:]
        for a in agents {
            let s = a.snapshot
            // 타임라인과 상태가 그대로인 티켓은 지난번에 만든 이름과 턴을 쓴다
            let version = store.timelineVersion[a.id] ?? 0
            let cacheKey = "\(version)|\(s.status)|\(s.title ?? "")|\(s.cwd)"
            let made: (title: String, turns: [Turn])
            if let hit = turnCache[a.id], hit.key == cacheKey {
                made = (hit.title, hit.turns)
            } else {
                made = (Self.title(of: a, timeline: store.timelines[a.id]), Self.turns(from: store.timelines[a.id] ?? [], agent: s, cwd: s.cwd))
                turnCache[a.id] = (cacheKey, made.title, made.turns)
            }
            var name = made.title
            used[name, default: 0] += 1
            if used[name]! > 1 { name += " (\(used[name]!))" }
            let state = rowState(a)
            let project = a.project?.projectName ?? URL(fileURLWithPath: s.cwd).lastPathComponent
            var turns = made.turns

            // 작업대는 지금 보는 티켓의 것만 다시 만든다(티켓이 많아도 동기화가 무거워지지 않게)
            guard a.id == model.ticketID || model.ticketID.isEmpty else {
                rows.append(TicketRow(name: name, state: state, project: project, when: Self.when(s.updatedAt), line: line(of: a, turns: turns)))
                let mark: MarkState = state == .ask ? .needsInput : state == .run ? .running : state == .new ? .done : .idle
                tickets.append(Ticket(id: a.id, title: name, repo: project, state: mark, column: .working, lastLine: rows.last!.line, turns: turns))
                continue
            }
            let bench = model.benches[a.id] ?? { let b = BenchModel(); model.benches[a.id] = b; return b }()
            let key = Self.benchKey(a.snapshot)
            if storedBench[key] == nil { storedBench[key] = LiveBench.load(key) }
            // 작업대 바탕은 턴이나 작업대 도구 기록이 바뀌었을 때만 다시 만든다(바꾸면 작업대가 다시 그려진다)
            let benchKey = "\(cacheKey)|\(LiveBench.eventsStamp(key)?.timeIntervalSinceReferenceDate ?? 0)"
            if benchBuilt[a.id] != benchKey {
                benchBuilt[a.id] = benchKey
                bench.labels = turns.map(\.request)
                bench.liveBase = LiveBench.base(for: key, turns: turns, stored: storedBench[key]!)
                let turnCount = turns.count
                let events = LiveBench.events(key)
                bench.liveAfter = { s in LiveBench.applyEvents(&s, events: events, turnCount: turnCount) }
            }
            if bench.onEdit == nil {
                bench.onEdit = { [weak bench] in
                    guard let bench else { return }
                    LiveBench.save(key, state: bench.state(now: Date().timeIntervalSinceReferenceDate, size: CGSize(width: 800, height: 600)))
                }
            }
            // 요청과 함께 전해진 작업대의 표시를 그 턴의 요청 아래에 둔다
            let benchNow = bench.state(now: Date().timeIntervalSinceReferenceDate, size: CGSize(width: 800, height: 600))
            for i in turns.indices { turns[i].att = (model.sentPicks[a.id]?[i] ?? []) + LiveBench.sentLines(benchNow, turn: i) }
            rows.append(TicketRow(name: name, state: state, project: project, when: Self.when(s.updatedAt), line: line(of: a, turns: turns)))
            let mark: MarkState = state == .ask ? .needsInput : state == .run ? .running : state == .new ? .done : .idle
            tickets.append(Ticket(id: a.id, title: name, repo: project, state: mark, column: .working, lastLine: rows.last!.line, turns: turns))
        }
        for k in seeking {
            rows.insert(TicketRow(name: k.name, state: .run, project: "", when: "방금", line: "홈 레포의 포인터 확인"), at: 0)
        }
        LiveNotify.update(rows, ids: Dictionary(tickets.map { ($0.title, $0.id) }, uniquingKeysWith: { a, _ in a }), model: model)
        LiveImages.install(model)
        markNew(tickets, model: model)
        model.tickets = tickets
        if rows.map(\.name) != model.boardTickets.map(\.name) || rows.map(\.state) != model.boardTickets.map(\.state)
            || rows.map(\.line) != model.boardTickets.map(\.line) || rows.map(\.project) != model.boardTickets.map(\.project) {
            model.liveBoard(rows)
        }
        if model.ticketID.isEmpty || !tickets.contains(where: { $0.id == model.ticketID }), let first = tickets.first {
            // 보던 티켓이 사라졌다: 첫 티켓으로 정식으로 옮긴다(받침과 물음을 새로)
            askingRequest = nil
            collected = [:]
            model.select(ticket: first.id)
        }
        syncDock(model)
        if let cwd = store.agents[model.ticketID]?.snapshot.cwd { panes.use(cwd: cwd); terminal.use(cwd: cwd) }
        side.model = model
        side.use(ticket: model.ticketID)
        if targetProject == nil { targetProject = UserDefaults.standard.stringArray(forKey: "projects")?.first ?? agents.first?.snapshot.cwd }
        if let f = model.pendingFork, let a = store.agents[f] {
            model.boardDock.captionRest = " · 「" + TimelineMapper.title(of: a, timeline: store.timelines[f]) + "」 이어받기"
        } else if !targetChosen, Self.homeRepo != nil {
            model.boardDock.captionRest = " · 홈 레포에서 레포 찾기"
        } else {
            model.boardDock.captionRest = targetProject.map { " · " + URL(fileURLWithPath: $0).lastPathComponent + "에서" } ?? ""
        }
    }

    /// 새로 생긴 턴과 걸음에 나타나는 시각을 준다. 처음 받은 타임라인은 움직이지 않는다.
    private func markNew(_ tickets: [Ticket], model: ZoomModel) {
        // 새로 놓인 것이 있을 때만, 그 움직임이 끝날 때까지 화면이 매 프레임 다시 그린다
        var motion = 0.0, landed = 0.0
        for t in tickets {
            let first = !loaded.contains(t.id) && store.timelines[t.id] != nil && !(store.timelines[t.id] ?? []).isEmpty
            for turn in t.turns {
                if !seenTurns.contains(turn.id) {
                    seenTurns.insert(turn.id)
                    if !first, loaded.contains(t.id) {
                        model.bornAt[turn.id] = model.now
                        motion = max(motion, 0.8)
                        // 새 턴은 레일 마크도 반응한다: 창 전체가 다시 그린다
                        landed = 0.8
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
                    if !first, loaded.contains(t.id) {
                        model.bornAt[step.id] = model.now
                        // 지금 보는 티켓에 줄이 놓이면 마크가 한 번 움츠린다(시안 chat-motion.html의 줄마다 .6초)
                        if t.id == model.ticketID { model.landings += 1 }
                        if case .say = step { motion = max(motion, ChatMotion.sayDuration) } else { motion = max(motion, 0.8) }
                    }
                }
                // 놓인 도구가 끝났다: 끝난 시각을 준다(실행 중인 턴이 아니면 데몬의 상태와 관계없이 끝난 것이다)
                let open = !turn.done && !turn.stopped
                for case .tool(let step) in turn.steps where model.bornAt[step.id] != nil && model.landedAt[step.id] == nil && !(open && step.running) {
                    model.landedAt[step.id] = model.now
                    motion = max(motion, 1.1)
                }
                if turn.done, let answer = turn.steps.last, !seenSteps.contains(answer.id + "-answer") {
                    seenSteps.insert(answer.id + "-answer")
                    if !first, loaded.contains(t.id) { model.bornAt[turn.id + "-answer"] = model.now; motion = max(motion, ChatMotion.sayDuration) }
                }
            }
            if first { loaded.insert(t.id) }
        }
        // 움직임이 다 끝난 줄은 놓인 시각을 지운다(움직임을 견줄 때 매 프레임 훑는 양이 늘지 않게)
        let stale = model.now - 30
        if model.bornAt.values.contains(where: { $0 <= stale }) { model.bornAt = model.bornAt.filter { $0.value > stale } }
        if model.landedAt.values.contains(where: { $0 <= stale }) { model.landedAt = model.landedAt.filter { $0.value > stale } }
        if motion > 0 { model.chatBusy(motion) }
        if landed > 0 { model.busy(landed) }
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

    // 타임라인을 화면의 턴으로 옮기는 일은 TimelineMapper(Mac·iPhone·iPad가 함께 쓴다)가 맡는다
    static func firstLine(_ text: String, limit: Int = 80) -> String { TimelineMapper.firstLine(text, limit: limit) }
    static func title(of a: AgentStore.Agent, timeline: [TimelineEntry]?) -> String { TimelineMapper.title(of: a, timeline: timeline) }
    static func when(_ iso: String) -> String { TimelineMapper.when(iso) }
    static func turns(from entries: [TimelineEntry], agent: AgentSnapshot, cwd: String) -> [Turn] { TimelineMapper.turns(from: entries, agent: agent, cwd: cwd) }
    static func relative(_ path: String, cwd: String) -> String { TimelineMapper.relative(path, cwd: cwd) }
    static func toolStep(_ call: ToolCall, cwd: String) -> ToolStep? { TimelineMapper.toolStep(call, cwd: cwd) }

    // MARK: 받침

    /// 지금 보는 티켓의 받침: 일하는 중, 허가 요청.
    private func syncDock(_ model: ZoomModel) {
        guard let a = store.agents[model.ticketID] else { return }
        // 보고 있는 티켓의 결과는 이미 본 것이다(「안 본 결과」로 두지 않는다)
        if a.snapshot.requiresAttention == true, model.zoom > 0.5, AppActivity.shared.active, !clearing.contains(a.id) {
            clearing.insert(a.id)
            Task { await store.clearAttention(a.id); clearing.remove(a.id) }
        }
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
            if was == "running" && !running { offerMerge(a.id) }
        }
        model.liveCaption(model: a.snapshot.model ?? a.snapshot.runtimeInfo?.model ?? nil, provider: a.snapshot.provider, mode: a.snapshot.currentModeId ?? nil)
        let u = a.snapshot.lastUsage
        let ctx = (u?.contextWindowUsedTokens).flatMap { used in (u?.contextWindowMaxTokens).map { ContextUse(used: used, max: $0) } }
        if model.dock.context != ctx { model.dock.context = ctx }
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
                // 답이 가지 않았다: 물음을 다시 받침에 올린다
                model?.liveError(error.localizedDescription)
                askingRequest = nil
                collected = [:]
                sync()
            }
        }
    }

    // MARK: 시키기

    /// 보낸다. 가지 않으면 쓴 글(restore)을 받침에 되돌려 놓는다.
    func send(_ text: String, to agentId: String, steer: Bool = false, restore: String? = nil, images: [AgentStore.Image] = [], files: [String] = []) {
        Task {
            do {
                let up = try await LiveFiles.upload(files, store: store)
                try await store.send(agentId, text: text, steer: steer, images: images, files: up)
            }
            catch {
                model?.liveError("보내지 못했다: " + error.localizedDescription)
                if let model, model.ticketID == agentId { for f in files where !model.dock.files.contains(f) { model.dock.files.append(f) } }
                if let restore, let model, model.ticketID == agentId {
                    model.dock.text = model.dock.text.isEmpty ? restore : restore + "\n" + model.dock.text
                    model.dock.working = store.agents[agentId]?.snapshot.status == "running"
                    if !model.dock.trayShown { model.dockAsk(DockState.ask) }
                }
            }
        }
    }

    var connected: Bool { if case .connected = store.connection { return true }; return false }

    func cancel(_ agentId: String) {
        Task {
            do { try await store.cancel(agentId) } catch { model?.liveError(error.localizedDescription) }
        }
    }

    // MARK: 커진 마크에서 고른 값

    /// 고른 모델 이름 → 데몬의 모델 id(데몬 목록을 먼저 본다)
    func modelId(_ label: String) -> String? {
        store.models["claude"]?.first { $0.label == label }?.id ?? Self.modelId(label)
    }

    static func modelId(_ label: String) -> String? {
        let parts = label.split(separator: " ")
        guard parts.count == 2, ["Fable", "Opus", "Sonnet", "Haiku"].contains(String(parts[0])) else { return nil }
        return "claude-" + parts[0].lowercased() + "-" + parts[1].replacingOccurrences(of: ".", with: "-")
    }
    static let effortIds = ["낮음": "low", "보통": "medium", "높음": "high", "아주 높음": "xhigh", "최대": "max"]
    static let modeIds = ["매번 묻기": "default", "고칠 때 묻지 않음": "acceptEdits", "계획만": "plan", "묻지 않음": "bypassPermissions"]

    /// 지금 보는 티켓에 바로 적용한다(다음 턴부터). `id`는 데몬의 id(모델, 생각 깊이, 권한 모드)다.
    /// 데몬이 거절하면 고른 값을 거두고 이유를 보인다.
    func apply(_ key: String, id: String, to agentId: String) {
        Task {
            do {
                switch key {
                case "model": try await store.setModel(agentId, model: id)
                case "effort": try await store.setThinking(agentId, option: id)
                case "perm": try await store.setMode(agentId, mode: id)
                case "speed":
                    // Claude의 빠른 모드(controls의 fast_mode)
                    let on = id == "on"
                    let r = try await store.conn.request({ rid in
                        SetAgentFeatureRequestMessage(agentId: agentId, featureId: "fast_mode", value: .bool(on), requestId: rid)
                    }, as: SetAgentFeatureResponseMessage.self)
                    if !r.payload.accepted {
                        model?.settings["speed"] = "표준"
                        model?.liveError(r.payload.error ?? "빠른 모드를 켜지 못했다")
                    }
                default: break
                }
            } catch {
                model?.ticketPicks[agentId]?[key] = nil
                model?.liveError("바꾸지 못했다: " + Self.reason(error))
            }
        }
    }

    /// 판 아래의 마크에게 시킨 새 일: 고른 프로젝트 폴더에서 새 에이전트를 만든다.
    /// 글 앞에 `@이름`을 붙이면 그 이름의 프로젝트(아는 에이전트들의 폴더)에서 만든다.
    func create(_ text: String) {
        let images = model?.boardImages.map(\.image) ?? []
        model?.boardImages = []
        let files = model?.boardDock.files ?? []
        model?.boardDock.files = []
        let fork = model?.pendingFork
        model?.pendingFork = nil
        var prompt = text
        var cwd = targetProject ?? NSHomeDirectory()
        if prompt.hasPrefix("@"), let space = prompt.firstIndex(of: " ") {
            let name = String(prompt[prompt.index(after: prompt.startIndex)..<space])
            if let match = knownProjects.first(where: { URL(fileURLWithPath: $0).lastPathComponent == name }) {
                cwd = match
                prompt = String(prompt[space...]).trimmingCharacters(in: .whitespaces)
            }
        }
        // 폴더를 정하지 않았으면 홈 레포의 포인터로 레포를 찾는다(시안의 「레포 찾는 중」)
        if fork == nil, !prompt.hasPrefix("@"), !text.hasPrefix("@"), !targetChosen, let home = Self.homeRepo {
            seek(prompt, home: home, images: images, files: files)
            return
        }
        launch(prompt, cwd: fork.flatMap { store.agents[$0]?.snapshot.cwd } ?? cwd, images: images, files: files, fork: fork)
    }

    private func seek(_ prompt: String, home: String, images: [AgentStore.Image], files: [String]) {
        var name = ZoomModel.titleOf(prompt)
        while store.tickets.contains(where: { TimelineMapper.title(of: $0, timeline: nil) == name }) || seeking.contains(where: { $0.name == name }) { name += " " }
        let k = Seeking(name: name, prompt: prompt)
        seeking.append(k)
        sync()
        Task {
            let found = await findRepo(prompt, home: home)
            seeking.removeAll { $0.id == k.id }
            launch(prompt, cwd: found ?? home, images: images, files: files)
            if found == nil { model?.liveError("홈 레포의 포인터로 레포를 찾지 못해 홈 레포에서 시작했다") }
        }
    }

    /// 작은 모델이 홈 레포의 포인터(AGENTS.md의 분야 표, areas/*.md)를 읽고 할 일의 레포 경로 하나를 답한다.
    private func findRepo(_ prompt: String, home: String) async -> String? {
        let ask = """
        아래 할 일을 할 레포의 절대 경로 하나만 답한다. 홈 레포의 AGENTS.md에 있는 분야 표와 areas/*.md의 포인터를 읽고 정한다.         ~는 \(NSHomeDirectory())로 풀어 쓴다. 경로 말고 다른 말은 쓰지 않는다. 맞는 레포가 없으면 NONE이라고만 답한다.

        할 일: \(prompt)
        """
        guard let id = try? await store.create(cwd: home, prompt: ask, model: "claude-haiku-5-5", modeId: "default",
                                               labels: ["apis": "finder"], background: true), !id.isEmpty else { return nil }
        defer { Task { await store.delete(id) } }
        let end = Date().addingTimeInterval(120)
        while Date() < end {
            try? await Task.sleep(for: .seconds(1))
            let st = store.agents[id]?.snapshot.status
            if st == "idle" || st == "error" || st == "closed" { break }
            // 읽기 말고 허가를 물으면 거절한다(찾기만 한다)
            if let p = store.permissions[id]?.first { try? await store.answer(id, request: p, allow: false, message: "레포 경로만 답한다") }
        }
        let answer = (store.timelines[id] ?? []).reversed().lazy.compactMap { e -> String? in
            if case .assistantMessage(let m) = e.item { return m.text } else { return nil }
        }.first ?? ""
        let line = answer.split(whereSeparator: \.isNewline).map { $0.trimmingCharacters(in: CharacterSet(charactersIn: " `'\"")) }.first { $0.hasPrefix("/") || $0.hasPrefix("~") } ?? ""
        let path = line.hasPrefix("~") ? NSHomeDirectory() + line.dropFirst() : line
        var isDir: ObjCBool = false
        return FileManager.default.fileExists(atPath: path, isDirectory: &isDir) && isDir.boolValue ? path : nil
    }

    private func launch(_ prompt: String, cwd: String, images: [AgentStore.Image] = [], files: [String] = [], fork: String? = nil) {
        let settings = model?.settings ?? [:]
        let provider = ZoomModel.providerIds[settings["provider"] ?? ""] ?? "claude"
        // 고른 값을 그 프로바이더의 데몬 id로(Codex·OpenCode도 모델·권한·생각 깊이를 그대로 넘긴다)
        let modelId = model?.optionId("model", settings["model"] ?? "", provider: provider)
        let modeId = model?.optionId("perm", settings["perm"] ?? "", provider: provider)
        let thinkingId = model?.options("effort", provider: provider, model: modelId).first { $0.label == settings["effort"] }?.id
        Task {
            do {
                let claude = provider == "claude"
                let key = UUID().uuidString.lowercased()
                let branch = worktreeBranch(for: cwd, prompt: prompt, key: key)
                let up = try await LiveFiles.upload(files, store: store)
                var list = up.compactMap { try? JSONValue.from(WorkspaceCreateRequestAgentAttachment.uploadedFile($0)) }
                // 이어받는 대화: 그 티켓의 대화를 글 첨부로(agent.fork_context)
                if let fork, let ctx = try await store.forkContext(fork) { list.insert(ctx, at: 0) }
                let attachments = list.isEmpty ? nil : list
                let id = try await store.create(
                    cwd: cwd, prompt: prompt, provider: provider,
                    model: modelId,
                    modeId: modeId,
                    thinking: thinkingId,
                    title: nil,
                    mcpServers: Self.benchServer(key: key),
                    labels: ["apisBench": key],
                    attachments: attachments,
                    featureValues: claude && settings["speed"] == "빠름" ? ["fast_mode": true] : nil,
                    images: images,
                    worktreeBranch: branch
                )
                targetProject = cwd
                // 함께 보낸 그림은 첫 요청 아래 줄로 남긴다
                if !id.isEmpty, !images.isEmpty {
                    model?.sentPicks[id, default: [:]][0] = images.indices.map { CtxLine(icon: "image", text: "그림 \($0 + 1)", addr: "") }
                }
                if !id.isEmpty { model?.liveCreated(id) } else { model?.liveCreateFailed() }
            } catch {
                model?.liveCreateFailed()
                model?.liveError(error.localizedDescription)
            }
        }
    }

    /// 같은 레포에서 다른 티켓이 일하는 중이면(또는 설정 ticketWorktreeAlways) 새 티켓은 자기 워크트리에서 일한다.
    /// 브랜치는 apis/<할 일의 앞 낱말>-<짧은 열쇠>. 혼자 일하는 티켓은 그 체크아웃에서 바로 일한다.
    func worktreeBranch(for cwd: String, prompt: String, key: String) -> String? {
        guard FileManager.default.fileExists(atPath: cwd + "/.git") else { return nil }
        let busy = store.tickets.contains { t in
            let st = t.snapshot.status
            guard st == "running" || st == "initializing" || !(store.permissions[t.id] ?? []).isEmpty else { return false }
            return t.snapshot.cwd == cwd || t.project?.checkout["mainRepoRoot"]?.stringValue == cwd
        }
        guard busy || UserDefaults.standard.bool(forKey: "ticketWorktreeAlways") else { return nil }
        let words = prompt.lowercased().split { !($0.isASCII && ($0.isLetter || $0.isNumber)) }.prefix(4).joined(separator: "-")
        return "apis/" + (words.isEmpty ? "ticket" : String(words.prefix(32))) + "-" + key.prefix(4)
    }

    /// 사람이 고른 프로젝트 폴더(앱 설정에 남는다)
    func addProject(_ path: String) {
        var list = UserDefaults.standard.stringArray(forKey: "projects") ?? []
        list.removeAll { $0 == path }
        list.insert(path, at: 0)
        UserDefaults.standard.set(list, forKey: "projects")
        model?.reloadProjects()
        targetProject = path
        targetChosen = true
        sync()
    }

    /// 새 티켓이 일할 곳을 고른다. nil이면 홈 레포의 포인터로 레포를 찾는다
    func choose(project path: String?) {
        if let path { targetProject = path; targetChosen = true } else { targetChosen = false }
        sync()
    }

    /// 아는 프로젝트 폴더(고른 폴더, 티켓들의 폴더)
    var knownProjects: [String] {
        var out: [String] = UserDefaults.standard.stringArray(forKey: "projects") ?? []
        for a in store.tickets where !out.contains(a.snapshot.cwd) { out.append(a.snapshot.cwd) }
        return out
    }

    /// 그 티켓의 에이전트가 쓸 수 있는 명령과 스킬(커진 마크의 명령 면)
    func loadCommands(_ agentId: String) {
        Task {
            guard let r = try? await store.conn.request({ rid in ListCommandsRequest(agentId: agentId, requestId: rid) }, as: ListCommandsResponse.self) else { return }
            let list = r.payload.commands.map { c in ((c.name.hasPrefix("/") ? c.name : "/" + c.name), c.description) }
            if !list.isEmpty { model?.liveCommands[agentId] = list }
        }
    }

    func open(_ agentId: String) {
        defer { offerMerge(agentId) }
        loadCommands(agentId)
        store.watchTimeline(agentId)
        Task { await store.clearAttention(agentId) }
        lastStatus[agentId] = store.agents[agentId]?.snapshot.status
        askingRequest = nil
        collected = [:]
        sync()
    }

    private var loadingOlder: Set<String> = []

    /// 긴 티켓의 앞부분(400줄씩)
    func loadOlder(_ agentId: String) {
        guard store.hasOlder[agentId] == true, !loadingOlder.contains(agentId) else { return }
        loadingOlder.insert(agentId)
        Task {
            await store.loadOlder(agentId)
            loadingOlder.remove(agentId)
        }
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
