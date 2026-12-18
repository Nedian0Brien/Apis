import ApisConnection
import ApisProtocol
import ApisSync
import Foundation
import Observation

/// iPhone·iPad의 Apis: 페어링한 Mac의 데몬에 릴레이로 붙는다.
@MainActor
@Observable
final class PhoneModel {
    enum Column: Int, CaseIterable, Identifiable {
        case ask, new, run, idle, done
        var id: Int { rawValue }
        var title: String { ["답을 기다림", "안 본 결과", "일하는 중", "쉬는 중", "끝남"][rawValue] }
    }

    struct Row: Identifiable {
        let id: String
        let title: String
        let project: String
        let line: String
        let when: String
        let column: Column
    }

    private(set) var offer: PairingOffer?
    private(set) var store: AgentStore?
    var pairError: String?

    init() {
        // 같은 네트워크·시뮬레이터: `-daemon ws://호스트:포트/ws`로 릴레이 없이 데몬에 바로 붙는다
        if let text = UserDefaults.standard.string(forKey: "daemon"), let url = URL(string: text) {
            let s = AgentStore(url: url)
            store = s
            s.start()
            return
        }
        if let text = UserDefaults.standard.string(forKey: "offer"), let offer = PairingOffer.parse(text) { connect(offer, raw: text) }
    }

    /// 페어링 주소(apis://pair/#offer=…)나 그 값을 받는다.
    func pair(_ text: String) {
        guard let offer = PairingOffer.parse(text) else { pairError = "페어링 주소를 읽지 못했다"; return }
        pairError = nil
        connect(offer, raw: text)
    }

    private func connect(_ offer: PairingOffer, raw: String) {
        UserDefaults.standard.set(raw, forKey: "offer")
        self.offer = offer
        let s = AgentStore(offer: offer)
        store = s
        s.start()
    }

    func unpair() {
        UserDefaults.standard.removeObject(forKey: "offer")
        Task { await store?.conn.stop() }
        store = nil
        offer = nil
    }

    var connected: Bool { if case .connected = store?.connection { return true }; return false }

    // MARK: 티켓

    func column(_ a: AgentStore.Agent) -> Column {
        let s = a.snapshot
        if !(store?.permissions[a.id] ?? []).isEmpty { return .ask }
        if s.status == "running" || s.status == "initializing" { return .run }
        if s.archivedAt != nil { return .done }
        if s.requiresAttention == true { return .new }
        return .idle
    }

    var rows: [Row] {
        guard let store else { return [] }
        return store.tickets.map { a in
            let turns = store.timelines[a.id].map { TimelineMapper.turns(from: $0, agent: a.snapshot, cwd: a.snapshot.cwd) } ?? []
            let line = TimelineMapper.ticketLine(a, permission: store.permissions[a.id]?.first, turns: turns)
            return Row(id: a.id, title: TimelineMapper.title(of: a, timeline: store.timelines[a.id]),
                       project: a.project?.projectName ?? URL(fileURLWithPath: a.snapshot.cwd).lastPathComponent,
                       line: line, when: TimelineMapper.when(a.snapshot.updatedAt), column: column(a))
        }
    }

    func turns(_ id: String) -> [Turn] {
        guard let store, let a = store.agents[id] else { return [] }
        return TimelineMapper.turns(from: store.timelines[id] ?? [], agent: a.snapshot, cwd: a.snapshot.cwd)
    }

    func running(_ id: String) -> Bool {
        let st = store?.agents[id]?.snapshot.status
        return st == "running" || st == "initializing"
    }

    /// 받침이 따라야 할 데몬 상태가 바뀌었는지 보는 값
    func dockSignature(_ id: String) -> String {
        guard let a = store?.agents[id] else { return "" }
        let s = a.snapshot
        return [s.status, store?.permissions[id]?.first?.id ?? "", s.model ?? "", s.currentModeId ?? "", "\(s.lastUsage?.contextWindowUsedTokens ?? 0)"].joined(separator: "|")
    }

    /// 선 끝 마크의 상태
    func mark(_ id: String) -> MarkState {
        guard let a = store?.agents[id] else { return .idle }
        switch column(a) {
        case .ask: return .needsInput
        case .run: return .running
        case .new: return .done
        default: return a.snapshot.status == "error" ? .failed : .idle
        }
    }

    var projects: [String] {
        var out: [String] = []
        for a in store?.tickets ?? [] where !out.contains(a.snapshot.cwd) { out.append(a.snapshot.cwd) }
        return out
    }

    // MARK: 시키기

    /// 판의 카드가 마지막 한 줄을 보이도록 타임라인을 받아 둔다(끝난 티켓은 빼고)
    func preview(_ ids: [String]) { for id in ids { store?.watchTimeline(id) } }

    func open(_ id: String) {
        store?.watchTimeline(id)
        Task { await store?.clearAttention(id) }
    }

    func send(_ id: String, _ text: String) {
        let steer = running(id)
        Task { try? await store?.send(id, text: text, steer: steer) }
    }

    func stop(_ id: String) { Task { try? await store?.cancel(id) } }

    /// 끝내기: 티켓을 보관한다(Mac 판의 「끝내기」와 같다)
    func finish(_ id: String) { Task { try? await store?.archive(id) } }

    func answer(_ id: String, allow: Bool, always: Bool = false, message: String? = nil) {
        guard let store, let p = store.permissions[id]?.first else { return }
        Task {
            if allow {
                let first = (p.actions ?? []).first { $0.behavior == "allow" }
                try? await store.answer(id, request: p, allow: true, actionId: always ? nil : first?.id, updatedPermissions: always ? p.suggestions : nil)
            } else {
                try? await store.answer(id, request: p, allow: false, message: message ?? "사용자가 거절했다")
            }
        }
    }

    /// 결정 요청(AskUserQuestion)에 답한다: 물음의 header → 고른 것
    func answerQuestion(_ id: String, answers: [String: String]) {
        guard let store, let p = store.permissions[id]?.first else { return }
        var input = p.input ?? [:]
        input["answers"] = .object(answers.mapValues { .string($0) })
        Task { try? await store.answer(id, request: p, allow: true, updatedInput: input) }
    }

    func create(cwd: String, prompt: String) async -> String? {
        try? await store?.create(cwd: cwd, prompt: prompt, model: "claude-opus-5-5", modeId: "acceptEdits")
    }
}
