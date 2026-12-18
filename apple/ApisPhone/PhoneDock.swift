import ApisProtocol
import ApisSync
import SwiftUI

/// 티켓 하나의 받침(Mac `DockController`의 규칙을 폰에 맞춘 것).
/// 마크가 묻는다(허가·결정 요청이 오면 받침이 고를 것을 싣고 나온다). 일하는 동안 전달한 말은 받침 위에 쌓였다가
/// 턴이 끝나면 다음 턴으로 가고, 「지금」으로 하던 턴에 끼워 넣는다. 폰에서는 받침이 늘 나와 있다(마크가 대화 줄로 내려가지 않는다).
@MainActor
@Observable
final class PhoneDock {
    var dock = DockState()
    /// 받침이 움직이는 동안(나오기, 감기기, 쌓인 것) 프레임마다 다시 그린다
    private(set) var busy = false
    var gulps = 0
    var landings = 0

    private let id: String
    private weak var store: AgentStore?
    private var asks: [AskSpec] = []
    private var questions: [AskMapping.Question] = []
    private var collected: [String: String] = [:]
    private var askingRequest: String?
    private var askedOne = 0
    private var askedAll = 0
    private var nextItem = 1
    private var busyTask: Task<Void, Never>?
    private var lastWorking: Bool?

    init(id: String, store: AgentStore?) {
        self.id = id
        self.store = store
        dock.question = DockState.ask
        if let saved = UserDefaults.standard.stringArray(forKey: "queue." + id) {
            dock.queue = saved.map { t in defer { nextItem += 1 }; return .init(id: nextItem, text: t, born: 0) }
        }
        dock.text = UserDefaults.standard.string(forKey: "draft." + id) ?? ""
    }

    var now: Double { Date().timeIntervalSinceReferenceDate }

    private func moving(_ seconds: Double) {
        busy = true
        busyTask?.cancel()
        busyTask = Task { [weak self] in
            try? await Task.sleep(for: .seconds(seconds))
            guard !Task.isCancelled else { return }
            self?.busy = false
        }
    }

    private func save() {
        UserDefaults.standard.set(dock.queue.filter { $0.goneAt == nil }.map(\.text), forKey: "queue." + id)
        UserDefaults.standard.set(dock.text, forKey: "draft." + id)
    }

    func typed(_ text: String) { dock.text = text; save() }

    // MARK: 데몬과 맞추기

    /// 데몬의 상태(일하는 중, 허가 요청, 모델, 컨텍스트)를 받침에 옮긴다. 화면이 그릴 때마다 부른다.
    func sync() {
        guard let store, let a = store.agents[id] else { return }
        let working = a.snapshot.status == "running" || a.snapshot.status == "initializing"
        if dock.working != working {
            dock.working = working
            if working {
                if dock.asking == nil, dock.text.isEmpty { dock.question = DockState.more; dock.soft = true }
            } else {
                if dock.asking == nil { dock.question = DockState.ask; dock.soft = false }
                // 턴이 끝났다: 쌓인 말의 첫째가 다음 턴이 된다
                if lastWorking == true, let first = dock.queue.first(where: { $0.goneAt == nil }) { hand(first.id) { m in m.send(first.text, steer: false) } }
            }
            moving(0.4)
        }
        lastWorking = working
        if let p = store.permissions[id]?.first {
            if askingRequest != p.id { present(p, cwd: a.snapshot.cwd) }
        } else if askingRequest != nil {
            askingRequest = nil
            clearAsk()
        }
        dock.model = Self.modelName(a.snapshot.model ?? a.snapshot.runtimeInfo?.model ?? nil)
        dock.captionRest = " · " + Self.providerName(a.snapshot.provider) + Self.modeName(a.snapshot.currentModeId ?? nil)
        let u = a.snapshot.lastUsage
        let ctx = (u?.contextWindowUsedTokens).flatMap { used in (u?.contextWindowMaxTokens).map { ContextUse(used: used, max: $0) } }
        if dock.context != ctx { dock.context = ctx }
    }

    private func present(_ p: PermissionRequest, cwd: String) {
        askingRequest = p.id
        questions = AskMapping.questions(for: p, cwd: cwd)
        collected = [:]
        asks = questions.map(\.spec)
        askedOne = 0
        askedAll = asks.count
        nextAsk()
    }

    private func nextAsk() {
        guard !asks.isEmpty else { return }
        let spec = asks.removeFirst()
        askedOne += 1
        dock.asking = spec
        dock.chosen = []
        dock.question = spec.question
        dock.soft = false
        dock.note = askedAll > 1 ? "\(askedOne)/\(askedAll)" : ""
        dock.drawAt = now
        dock.reelAt = nil
        moving(1.2)
    }

    private func clearAsk() {
        asks = []; askedOne = 0; askedAll = 0
        dock.asking = nil; dock.chosen = []; dock.note = ""
        dock.question = dock.working ? DockState.more : DockState.ask
        dock.soft = dock.working
        moving(0.6)
    }

    // MARK: 받침에서 하는 일

    /// 전달 단추. 묻는 중이면 답이 되고, 일하는 중이면 받침 위에 쌓이고, 아니면 새 턴이 된다.
    func give() {
        if let a = dock.asking {
            answer(a.multi ? dock.chosen.sorted().map { a.options[$0].0 }.joined(separator: ", ") : "")
            return
        }
        let text = dock.text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }
        dock.text = ""
        if dock.working {
            dock.queue.append(.init(id: nextItem, text: text, born: now))
            nextItem += 1
            moving(0.4)
            save()
            return
        }
        gulps += 1
        send(text, steer: false)
        save()
    }

    private func send(_ text: String, steer: Bool) {
        let id = self.id
        Task { [weak self] in
            do { try await self?.store?.send(id, text: text, steer: steer) } catch {
                // 가지 않았다: 쓴 글을 받침에 되돌려 놓는다
                guard let self else { return }
                self.dock.text = self.dock.text.isEmpty ? text : text + "\n" + self.dock.text
            }
        }
    }

    func pick(_ i: Int) {
        guard let spec = dock.asking else { return }
        if spec.multi { if dock.chosen.contains(i) { dock.chosen.remove(i) } else { dock.chosen.insert(i) }; return }
        dock.chosen = [i]
        answer(spec.options[i].0)
    }

    /// 답: 고른 것(과 적은 글)을 데몬에 보낸다. 결정 요청이 여럿이면 다음 물음으로 간다.
    func answer(_ label: String) {
        guard let spec = dock.asking, let store, let p = store.permissions[id]?.first else { return }
        let typed = dock.text.trimmingCharacters(in: .whitespacesAndNewlines)
        let chosen = label.isEmpty ? typed : label
        guard !chosen.isEmpty else { return }
        if p.kind == "question" {
            let index = collected.count
            if index < questions.count { collected[questions[index].header] = chosen }
        }
        dock.text = ""
        dock.reelAt = now
        moving(0.6)
        landings += 1
        if p.kind == "question", collected.count < questions.count {
            Task { [weak self] in try? await Task.sleep(for: .seconds(0.4)); self?.nextAsk() }
            return
        }
        let id = self.id, collected = self.collected
        _ = spec
        Task { [weak self] in
            do { try await AskMapping.respond(store: store, agent: id, request: p, collected: collected, label: chosen, typed: typed) }
            catch {
                // 답이 가지 않았다: 물음을 다시 받침에 올린다
                self?.askingRequest = nil
                self?.sync()
            }
        }
    }

    func steer(_ item: Int) {
        guard dock.working, let it = dock.queue.first(where: { $0.id == item }) else { return }
        hand(item) { m in m.landings += 1; m.send(it.text, steer: true) }
    }

    func drop(_ item: Int) { dock.queue.removeAll { $0.id == item }; save() }

    /// 쌓인 것이 마크에게 간다: 왼쪽으로 미끄러지며 사라지고, 마크가 삼킨다.
    private func hand(_ item: Int, _ then: @escaping @MainActor (PhoneDock) -> Void) {
        guard let k = dock.queue.firstIndex(where: { $0.id == item }) else { return }
        dock.queue[k].goneAt = now
        moving(0.4)
        Task { [weak self] in
            try? await Task.sleep(for: .seconds(0.26))
            guard let self else { return }
            self.dock.queue.removeAll { $0.id == item }
            self.gulps += 1
            self.save()
            then(self)
        }
    }

    /// 멈춤: 하던 일을 그친다. 쌓여 있던 글은 채우는 자리로 내려온다.
    func halt() {
        let id = self.id
        Task { [weak self] in try? await self?.store?.cancel(id) }
        let texts = dock.queue.map(\.text)
        dock.queue = []
        if !texts.isEmpty { dock.text = texts.joined(separator: "\n") + (dock.text.isEmpty ? "" : "\n" + dock.text) }
        save()
    }

    // MARK: 아래 꼬리표의 이름

    static func modelName(_ id: String?) -> String {
        guard let id else { return "모델" }
        let parts = id.replacingOccurrences(of: "claude-", with: "").split(separator: "-")
        guard let first = parts.first else { return id }
        let rest = parts.dropFirst().joined(separator: ".")
        return first.prefix(1).uppercased() + first.dropFirst() + (rest.isEmpty ? "" : " " + rest)
    }

    static func providerName(_ p: String) -> String {
        ["claude": "Claude Code", "codex": "Codex", "opencode": "OpenCode"][p] ?? p
    }

    static func modeName(_ m: String?) -> String {
        switch m {
        case "acceptEdits": " · 고칠 때 묻지 않음"
        case "bypassPermissions": " · 묻지 않음"
        case "plan": " · 계획 먼저"
        case "default": " · 매번 물음"
        default: ""
        }
    }
}

/// 폰의 받침: Mac과 같은 받침(`DockView`)에 iOS의 글 쓰는 자리를 넣는다.
struct PhoneDockView: View {
    @Bindable var dock: PhoneDock
    let width: Double
    let mood: Mood
    @FocusState private var focused: Bool

    var body: some View {
        TimelineView(.animation(paused: !dock.busy)) { tl in
            let state = dock.dock
            DockView(
                state: state, width: width, now: tl.date.timeIntervalSinceReferenceDate,
                mark: {
                    CreatureView(mood: state.asking != nil ? .ask : mood, gulps: dock.gulps, backCorner: state.trayShown ? Tok.card : nil)
                },
                field: { field(state) },
                onSend: { dock.give() },
                onHalt: { dock.halt() },
                onSteer: { dock.steer($0) },
                onDrop: { dock.drop($0) },
                onPick: { dock.pick($0) },
                onPerm: { dock.answer($0) }
            )
        }
        .onAppear { dock.sync() }
    }

    private func field(_ state: DockState) -> some View {
        let top = DockMetrics.textTop(state)
        return ZStack(alignment: .topLeading) {
            if state.text.isEmpty {
                Text(state.placeholder)
                    .font(.system(size: 15.5)).foregroundStyle(Tok.dim)
                    .padding(.top, top + 2.2).padding(.leading, 14)
                    .allowsHitTesting(false)
            }
            TextEditor(text: Binding(get: { dock.dock.text }, set: { dock.typed($0) }))
                .font(.system(size: 15.5))
                .scrollContentBackground(.hidden)
                .foregroundStyle(Tok.fg)
                .padding(.top, top - 6).padding(.horizontal, 9).padding(.bottom, DockMetrics.textBottom)
                .focused($focused)
        }
    }
}
