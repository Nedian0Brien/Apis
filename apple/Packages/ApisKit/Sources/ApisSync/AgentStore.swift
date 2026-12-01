import Foundation
import Observation
import ApisConnection
import ApisProtocol

/// 데몬의 에이전트, 타임라인, 허가 요청을 앱이 보는 상태로 모은다.
/// 타임라인은 데몬이 합친 모양(projected)을 그대로 받는다. 스트림 이벤트가 오면 그 에이전트의 끝부분을 다시 받는다.
@MainActor
@Observable
public final class AgentStore {
    public struct Agent: Identifiable, Sendable, Equatable {
        public var snapshot: AgentSnapshot
        public var project: AgentEntryProject?
        public var id: String { snapshot.id }
    }

    public private(set) var connection: DaemonConnection.State = .idle
    public private(set) var agents: [String: Agent] = [:]
    public private(set) var timelines: [String: [TimelineEntry]] = [:]
    /// 에이전트마다 지금 받침에 올라온 허가 요청
    public private(set) var permissions: [String: [PermissionRequest]] = [:]
    /// 바뀔 때마다 늘어난다. 화면 쪽 다리가 이 값을 보고 다시 그린다.
    public private(set) var revision = 0
    public private(set) var lastError: String?
    public private(set) var serverInfo: ServerInfoStatusPayload?

    @ObservationIgnored public let conn: DaemonConnection
    @ObservationIgnored private var refetch: [String: Task<Void, Never>] = [:]
    @ObservationIgnored private var watched: Set<String> = []
    @ObservationIgnored private var started = false

    @ObservationIgnored public let terminals: TerminalHub

    public init(url: URL) {
        conn = DaemonConnection(url: url)
        terminals = TerminalHub(conn: conn)
    }

    /// 릴레이를 거쳐 붙는다(iPhone·iPad).
    public init(offer: PairingOffer) {
        conn = DaemonConnection(offer: offer)
        terminals = TerminalHub(conn: conn)
    }

    /// 티켓으로 보일 에이전트: 사람이 만든 최상위 에이전트(도우미·배경 에이전트는 뺀다).
    public var tickets: [Agent] {
        agents.values
            .filter { $0.snapshot.internal != true && $0.snapshot.background != true }
            .sorted { $0.snapshot.createdAt > $1.snapshot.createdAt }
    }

    public func start() {
        guard !started else { return }
        started = true
        Task { await conn.start() }
        Task { [weak self] in
            guard let self else { return }
            for await s in self.conn.states {
                self.connection = s
                self.bump()
                if case .connected = s { await self.onConnected() }
            }
        }
        Task { [weak self] in
            guard let self else { return }
            for await message in self.conn.events { self.handle(message) }
        }
    }

    private func bump() { revision &+= 1 }

    private func onConnected() async {
        serverInfo = await conn.serverInfo
        do {
            _ = try await conn.request { id in
                (try? JSONValue.from(SessionEventsSetSubscriptionRequest(
                    requestId: id,
                    events: ["agent_permission_request", "agent_permission_resolved", "agent_attention_required"]
                ))) ?? .null
            }
        } catch {
            note(error)
        }
        await loadAgents()
    }

    public func loadAgents() async {
        do {
            var next: [String: Agent] = [:]
            var cursor: String?
            // 페이지를 넘기며 모두 받는다(보관한 티켓과 배경 에이전트 포함)
            for _ in 0..<20 {
                let page = cursor
                let res = try await conn.request({ id in
                    FetchAgentsRequestMessage(
                        requestId: id,
                        filter: FetchAgentsRequestMessageFilter(includeArchived: true, includeBackground: true),
                        page: FetchAgentsRequestMessagePage(limit: 200, cursor: page),
                        subscribe: page == nil ? FetchAgentsRequestMessageSubscribe() : nil
                    )
                }, as: FetchAgentsResponseMessage.self)
                for e in res.payload.entries { next[e.agent.id] = Agent(snapshot: e.agent, project: e.project) }
                guard res.payload.pageInfo.hasMore, let c = res.payload.pageInfo.nextCursor else { break }
                cursor = c
            }
            agents = next
            // 끊긴 동안 풀린 허가 요청은 지운다: 스냅숏에 있는 것만 남긴다
            permissions = next.compactMapValues { $0.snapshot.pendingPermissions.isEmpty ? nil : $0.snapshot.pendingPermissions }
            lastError = nil
            bump()
            await updateTimelineSubscription()
            // 다시 붙은 뒤에는 보던 타임라인을 새로 받는다
            for id in timelines.keys { scheduleRefetch(id, delay: 0) }
        } catch {
            note(error)
        }
    }

    private func updateTimelineSubscription() async {
        // 티켓과 곁의 에이전트(사이드 채팅)의 타임라인
        let ids = Array(Set(agents.values.filter { $0.snapshot.internal != true }.map(\.id)).union(watched))
        watched = Set(ids)
        do {
            _ = try await conn.request { id in
                (try? JSONValue.from(SetAgentTimelineSubscriptionRequestMessage(agentIds: ids, requestId: id))) ?? .null
            }
        } catch {
            note(error)
        }
    }

    private func note(_ error: Error) {
        lastError = error.localizedDescription
        bump()
    }

    // MARK: 이벤트

    private func handle(_ message: SessionMessage) {
        switch message {
        case .agentUpdate(let u):
            switch u.payload {
            case .upsert(let up):
                agents[up.agent.id] = Agent(snapshot: up.agent, project: up.project ?? agents[up.agent.id]?.project)
                permissions[up.agent.id] = up.agent.pendingPermissions.isEmpty ? nil : up.agent.pendingPermissions
                // 아직 구독하지 않은 에이전트(이 앱이 만든 것 포함)면 타임라인 스트림을 받도록 구독을 넓힌다
                if !watched.contains(up.agent.id), up.agent.internal != true {
                    watched.insert(up.agent.id)
                    Task { await self.updateTimelineSubscription() }
                }
                if timelines[up.agent.id] != nil { scheduleRefetch(up.agent.id) }
            case .remove(let r):
                agents[r.agentId] = nil
                timelines[r.agentId] = nil
                permissions[r.agentId] = nil
            case .unrecognized:
                break
            }
            bump()
        case .agentCreated(let c):
            agents[c.agent.id] = agents[c.agent.id] ?? Agent(snapshot: c.agent, project: nil)
            bump()
        case .agentStream(let s):
            switch s.payload.event {
            case .permissionRequested(let p):
                var list = permissions[s.payload.agentId] ?? []
                if !list.contains(where: { $0.id == p.request.id }) { list.append(p.request) }
                permissions[s.payload.agentId] = list
                bump()
            case .permissionResolved(let r):
                permissions[s.payload.agentId]?.removeAll { $0.id == r.requestId }
                bump()
            default:
                break
            }
            if timelines[s.payload.agentId] != nil { scheduleRefetch(s.payload.agentId) }
        case .permissionRequest(let p):
            var list = permissions[p.payload.agentId] ?? []
            if !list.contains(where: { $0.id == p.payload.request.id }) { list.append(p.payload.request) }
            permissions[p.payload.agentId] = list
            bump()
        case .permissionResolved(let r):
            permissions[r.payload.agentId]?.removeAll { $0.id == r.payload.requestId }
            bump()
        default:
            break
        }
    }

    // MARK: 타임라인

    /// 그 에이전트의 타임라인을 보기 시작한다(처음이면 받아 온다).
    public func watchTimeline(_ agentId: String) {
        if timelines[agentId] == nil {
            timelines[agentId] = []
            scheduleRefetch(agentId, delay: 0)
        }
    }

    @ObservationIgnored private var firstPending: [String: Date] = [:]

    /// 스트림 이벤트가 몰려 와도 0.12초 뒤(늦어도 처음 이벤트부터 0.5초 안)에는 타임라인을 다시 받는다.
    private func scheduleRefetch(_ agentId: String, delay: Double = 0.12) {
        let first = firstPending[agentId] ?? Date()
        firstPending[agentId] = first
        let wait = max(0, min(delay, 0.5 - Date().timeIntervalSince(first)))
        refetch[agentId]?.cancel()
        refetch[agentId] = Task { [weak self] in
            if wait > 0 { try? await Task.sleep(for: .seconds(wait)) }
            guard !Task.isCancelled else { return }
            self?.firstPending[agentId] = nil
            await self?.fetchTimeline(agentId)
        }
    }

    private func fetchTimeline(_ agentId: String) async {
        do {
            let res = try await conn.request({ id in
                FetchAgentTimelineRequestMessage(
                    wholeTurns: true, agentId: agentId, requestId: id,
                    direction: "tail", limit: 400, projection: "projected"
                )
            }, as: FetchAgentTimelineResponseMessage.self)
            timelines[agentId] = res.payload.entries
            if let a = res.payload.agent { agents[agentId]?.snapshot = a }
            bump()
        } catch {
            note(error)
        }
    }

    // MARK: 시키기

    /// 받침에서 전달. `steer`면 일하는 중인 턴에 지금 끼워 넣는다.
    public func send(_ agentId: String, text: String, steer: Bool = false) async throws {
        let behavior: String? = steer ? "steer" : nil
        _ = try await conn.request { id in
            (try? JSONValue.from(SendAgentMessageRequest(
                requestId: id, agentId: agentId, text: text,
                messageId: UUID().uuidString.lowercased(), activeTurnBehavior: behavior
            ))) ?? .null
        }
        watchTimeline(agentId)
    }

    public func cancel(_ agentId: String) async throws {
        _ = try await conn.request { id in
            (try? JSONValue.from(CancelAgentRequestMessage(agentId: agentId, requestId: id))) ?? .null
        }
    }

    /// 결과를 봤다: 「안 본 결과」에서 「쉬는 중」으로.
    public func clearAttention(_ agentId: String) async {
        guard agents[agentId]?.snapshot.requiresAttention == true else { return }
        _ = try? await conn.request { id in
            ["type": "clear_agent_attention", "agentId": .string(agentId), "requestId": .string(id)]
        }
    }

    public func archive(_ agentId: String) async throws {
        _ = try await conn.request { id in
            (try? JSONValue.from(ArchiveAgentRequestMessage(agentId: agentId, requestId: id))) ?? .null
        }
    }

    /// 허가 요청에 답한다. `allow`가 거짓이면 거절. `actionId`는 데몬이 준 선택지(늘 허락 등).
    public func answer(_ agentId: String, request: PermissionRequest, allow: Bool, actionId: String? = nil,
                       updatedInput: [String: JSONValue]? = nil, updatedPermissions: [[String: JSONValue]]? = nil,
                       message: String? = nil) async throws
    {
        var response: JSONValue = ["behavior": .string(allow ? "allow" : "deny")]
        if case .object(var o) = response {
            if let actionId { o["selectedActionId"] = .string(actionId) }
            if let updatedInput { o["updatedInput"] = .object(updatedInput) }
            if let updatedPermissions, allow { o["updatedPermissions"] = .array(updatedPermissions.map { .object($0) }) }
            if let message, !allow { o["message"] = .string(message) }
            response = .object(o)
        }
        // 데몬은 같은 requestId의 agent_permission_resolved로 답한다. 기다리지 않고 보낸다.
        try await conn.send(["type": "agent_permission_response", "agentId": .string(agentId),
                             "requestId": .string(request.id), "response": response])
        permissions[agentId]?.removeAll { $0.id == request.id }
        bump()
    }

    /// 새 티켓: 그 폴더에서 일할 최상위 에이전트를 만들고 첫 요청을 보낸다.
    /// `mcpServers`는 데몬이 에이전트에 그대로 넘기는 MCP 서버 설정이다(작업대 도구 등).
    public func create(cwd: String, prompt: String, provider: String = "claude", model: String? = nil,
                       modeId: String? = nil, thinking: String? = nil, title: String? = nil,
                       mcpServers: [String: JSONValue]? = nil, labels: [String: String] = [:],
                       attachments: [JSONValue]? = nil, background: Bool = false,
                       featureValues: [String: JSONValue]? = nil,
                       worktree: (name: String, branch: String)? = nil) async throws -> String
    {
        var config: [String: JSONValue] = ["provider": .string(provider), "cwd": .string(cwd)]
        if let model { config["model"] = .string(model) }
        if let modeId { config["modeId"] = .string(modeId) }
        if let thinking { config["thinkingOptionId"] = .string(thinking) }
        if let title { config["title"] = .string(title) }
        if let mcpServers { config["mcpServers"] = .object(mcpServers) }
        if let featureValues { config["featureValues"] = .object(featureValues) }
        var allLabels = labels
        if allLabels["apis"] == nil { allLabels["apis"] = "ticket" }
        let extra: [String: JSONValue] = (attachments.map { ["attachments": .array($0)] } ?? [:]).merging(background ? ["background": true] : [:]) { a, _ in a }
        let body = config
        let labelValue = JSONValue.object(allLabels.mapValues { .string($0) })
        let res = try await conn.request({ id in
            var m: [String: JSONValue] = ["type": "create_agent_request", "config": .object(body), "initialPrompt": .string(prompt),
                                          "clientMessageId": .string(UUID().uuidString.lowercased()), "labels": labelValue, "requestId": .string(id)]
            for (k, v) in extra { m[k] = v }
            if let worktree {
                m["worktreeName"] = .string(worktree.name)
                m["worktree"] = ["mode": "branch-off", "newBranch": .string(worktree.branch)]
            }
            return .object(m)
        }, timeout: 60)
        let created = try res["payload"]?["agent"].map { try $0.decode(AgentSnapshot.self) }
        if let created {
            agents[created.id] = agents[created.id] ?? Agent(snapshot: created, project: nil)
            watchTimeline(created.id)
            bump()
            // 만든 에이전트의 스트림을 바로 받는다(일하는 동안 대화 줄이 차오르게)
            watched.insert(created.id)
            await updateTimelineSubscription()
            return created.id
        }
        return res["payload"]?["agentId"]?.stringValue ?? ""
    }

    /// 그 에이전트의 대화를 다른 에이전트에 넘길 첨부로 받는다(사이드 채팅).
    public func forkContext(_ agentId: String) async throws -> JSONValue? {
        let raw = try await conn.request { id in ["type": "agent.fork_context.request", "agentId": .string(agentId), "requestId": .string(id)] }
        if let err = raw["payload"]?["error"]?.stringValue { throw DaemonConnection.Failure.rpc(type: "agent.fork_context.request", message: err, code: nil) }
        let att = raw["payload"]?["attachment"]
        return att == .null ? nil : att
    }

    public func setModel(_ agentId: String, model: String) async throws {
        _ = try await conn.request { id in
            (try? JSONValue.from(SetAgentModelRequestMessage(agentId: agentId, modelId: model, requestId: id))) ?? .null
        }
    }

    public func setThinking(_ agentId: String, option: String) async throws {
        _ = try await conn.request { id in
            (try? JSONValue.from(SetAgentThinkingRequestMessage(agentId: agentId, thinkingOptionId: option, requestId: id))) ?? .null
        }
    }

    public func setMode(_ agentId: String, mode: String) async throws {
        _ = try await conn.request { id in
            (try? JSONValue.from(SetAgentModeRequestMessage(agentId: agentId, modeId: mode, requestId: id))) ?? .null
        }
    }

    /// 데몬에 아무 요청이나 보낸다(생성하지 않은 메시지: 변경, 파일, 터미널).
    public func raw(_ build: @escaping @Sendable (String) -> JSONValue, timeout: TimeInterval = 30) async throws -> JSONValue {
        try await conn.request(build, timeout: timeout)
    }
}
