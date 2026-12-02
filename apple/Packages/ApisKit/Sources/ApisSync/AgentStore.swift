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
    /// 티켓마다 타임라인이 바뀔 때마다 늘어난다(화면 쪽이 바뀐 티켓만 다시 만든다)
    @ObservationIgnored public private(set) var timelineVersion: [String: Int] = [:]
    /// 에이전트마다 지금 받침에 올라온 허가 요청
    public private(set) var permissions: [String: [PermissionRequest]] = [:]
    /// 바뀔 때마다 늘어난다. 화면 쪽 다리가 이 값을 보고 다시 그린다.
    public private(set) var revision = 0
    public private(set) var lastError: String?
    public private(set) var serverInfo: ServerInfoStatusPayload?
    /// 공급자마다 고를 수 있는 모델(데몬의 공급자 목록에서)
    public private(set) var models: [String: [ProviderModel]] = [:]
    /// 타임라인 앞부분이 더 있는지(끝부분만 받은 에이전트)
    public private(set) var hasOlder: [String: Bool] = [:]
    @ObservationIgnored private var limits: [String: Int] = [:]
    /// 잰 값(확인용): 타임라인을 받은 횟수, 받은 줄 수, 걸린 시간(초)
    @ObservationIgnored public private(set) var fetchCount = 0
    @ObservationIgnored public private(set) var fetchEntries = 0
    @ObservationIgnored public private(set) var fetchSeconds = 0.0

    public struct ProviderModel: Sendable, Equatable {
        public let id: String
        public let label: String
        public let isDefault: Bool
        /// 고를 수 있는 생각 깊이(id, 이름)와 기본값
        public var thinking: [Choice] = []
        public var defaultThinking: String?
        public var contextWindow: Double?
    }

    public struct Choice: Sendable, Equatable, Identifiable {
        public let id: String
        public let label: String
        public init(id: String, label: String) { self.id = id; self.label = label }
    }

    /// 공급자 하나의 상태(데몬의 공급자 목록에서): ready, loading, error, unavailable
    public struct ProviderState: Sendable, Equatable {
        public let id: String
        public let label: String
        public let status: String
        public let error: String?
        public let docsUrl: String?
        public let modes: [Choice]
        public let defaultMode: String?
    }

    /// 공급자마다의 상태(켜 둔 것만)
    public private(set) var providers: [String: ProviderState] = [:]
    /// 연결이 끊긴 때(다시 붙으면 nil)
    public private(set) var disconnectedSince: Date?
    /// 4초 넘게 붙지 못했다(화면의 오류 띠가 이 값을 본다)
    public private(set) var connectionLost = false

    /// 다른 도구에서 하던 세션(가져올 수 있는 것)
    public struct ImportableSession: Sendable, Identifiable, Equatable {
        public let provider: String
        public let providerLabel: String
        public let handle: String
        public let cwd: String
        public let title: String
        public let lastActivityAt: String
        public var id: String { provider + ":" + handle }
    }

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
                switch s {
                case .connected: self.disconnectedSince = nil; self.connectionLost = false
                // 붙지 못한 채 다시 붙기를 되풀이하는 동안은 「연결 중」과 「끊김」을 오간다: 처음 못 붙은 때부터 잰다
                case .connecting, .disconnected:
                    if self.disconnectedSince == nil {
                        let since = Date()
                        self.disconnectedSince = since
                        Task { [weak self] in
                            try? await Task.sleep(for: .seconds(4))
                            if let self, self.disconnectedSince == since { self.connectionLost = true }
                        }
                    }
                case .idle: break
                }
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
        Task { await self.loadProviders() }
    }

    /// 공급자와 모델 목록. 아직 불러오는 공급자가 있으면 잠시 뒤 다시 묻는다.
    public func loadProviders() async {
        for _ in 0..<6 {
            guard let r = try? await conn.request({ id in GetProvidersSnapshotRequestMessage(requestId: id) },
                                                  as: GetProvidersSnapshotResponseMessage.self) else { return }
            var out: [String: [ProviderModel]] = [:]
            var states: [String: ProviderState] = [:]
            var loading = false
            for e in r.payload.entries where e.enabled != false {
                if e.status == "loading" { loading = true }
                let list = (e.models ?? []).filter { $0.isSelectable != false }
                    .map { m in
                        ProviderModel(id: m.id, label: m.label, isDefault: m.isDefault ?? false,
                                      thinking: (m.thinkingOptions ?? []).map { Choice(id: $0.id, label: $0.label) },
                                      defaultThinking: m.defaultThinkingOptionId, contextWindow: m.contextWindowMaxTokens)
                    }
                if !list.isEmpty { out[e.provider] = list }
                states[e.provider] = ProviderState(id: e.provider, label: e.label ?? e.provider, status: e.status, error: e.error,
                                                   docsUrl: e.docsUrl, modes: (e.modes ?? []).map { Choice(id: $0.id, label: $0.label) },
                                                   defaultMode: e.defaultModeId)
            }
            if !out.isEmpty { models = out }
            if states != providers { providers = states }
            bump()
            if !loading { return }
            try? await Task.sleep(for: .seconds(3))
        }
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
            epochs = [:]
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
                timelineVersion[r.agentId, default: 0] += 1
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
            if timelines[s.payload.agentId] != nil, !applyStream(s.payload) { scheduleRefetch(s.payload.agentId) }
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
            timelineVersion[agentId, default: 0] += 1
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

    @ObservationIgnored private var epochs: [String: String] = [:]

    /// 스트림의 글 조각(어시스턴트 답, 생각)을 다시 받지 않고 그 자리에서 마지막 줄에 붙인다.
    /// 데몬의 투영(timeline-projection.ts의 mergeAssistantChunks·mergeReasoningChunks)과 같은 규칙: 같은 턴이고 순서 번호가 바로 이어질 때만.
    /// 순서가 비거나 epoch가 다르거나 다른 종류(도구, 사용자 말, 턴 끝)면 false를 돌려 다시 받게 한다.
    private func applyStream(_ p: AgentStreamMessagePayload) -> Bool {
        guard case .timeline(let ev) = p.event, let seq = p.seq, let epoch = p.epoch,
              epoch == epochs[p.agentId], var list = timelines[p.agentId], let last = list.last,
              seq == last.seqEnd + 1 else { return false }
        func extend(_ item: TimelineItem) {
            var e = last
            e.item = item; e.seqEnd = seq; e.timestamp = p.timestamp
            if var r = e.sourceSeqRanges.last, r.endSeq + 1 == seq { r.endSeq = seq; e.sourceSeqRanges[e.sourceSeqRanges.count - 1] = r }
            else { e.sourceSeqRanges.append(.init(startSeq: seq, endSeq: seq)) }
            list[list.count - 1] = e
        }
        func append(_ item: TimelineItem) {
            list.append(TimelineEntry(provider: ev.provider, item: item, turnId: ev.turnId, timestamp: p.timestamp,
                                      seqStart: seq, seqEnd: seq, sourceSeqRanges: [.init(startSeq: seq, endSeq: seq)], collapsed: []))
        }
        switch (ev.item, last.item) {
        case (.assistantMessage(let a), .assistantMessage(let b)) where last.turnId == ev.turnId && (a.messageId == nil || a.messageId == b.messageId):
            extend(.assistantMessage(.init(text: b.text + a.text, messageId: b.messageId)))
        case (.assistantMessage, .userMessage):
            return false // 데몬은 사용자 줄 너머의 같은 답에 붙이기도 한다. 그 판단은 다시 받기에 맡긴다
        case (.assistantMessage(let a), _):
            append(.assistantMessage(a))
        case (.reasoning(let a), .reasoning(let b)) where last.turnId == ev.turnId:
            extend(.reasoning(.init(text: b.text + a.text)))
        case (.reasoning(let a), _):
            append(.reasoning(a))
        default:
            return false
        }
        timelines[p.agentId] = list
        timelineVersion[p.agentId, default: 0] += 1
        streamApplied += 1
        bump()
        return true
    }

    /// 다시 받지 않고 바로 붙인 스트림 조각 수(확인용)
    @ObservationIgnored public private(set) var streamApplied = 0

    /// 타임라인을 받는다. 이미 가진 것이 있으면 바뀔 수 있는 줄(실행 중인 도구, 마지막 줄)부터 끝까지만 받아 이어 붙인다.
    /// 일하는 동안 이벤트마다 400줄이나 진행 중인 턴 전체를 다시 받고 디코드하지 않으려는 것이다.
    /// 받은 것이 가진 것에 이어지지 않으면 마지막 턴들(wholeTurns)로, 그래도 안 되면 처음부터 받는다.
    private func fetchTimeline(_ agentId: String, mode: FetchMode = .rows) async {
        let existing = timelines[agentId] ?? []
        let mode: FetchMode = existing.isEmpty || epochs[agentId] == nil ? .full : mode
        // 바뀔 수 있는 첫 줄: 아직 실행 중인 도구. 없으면 마지막 줄
        let changeable = existing.firstIndex { e in if case .toolCall(.running) = e.item { return true }; return false } ?? max(0, existing.count - 1)
        let limit: Int
        let wholeTurns: Bool
        switch mode {
        case .rows: limit = min(400, existing.count - changeable + 6); wholeTurns = false
        case .turns: limit = 40; wholeTurns = true
        case .full: limit = limits[agentId] ?? 400; wholeTurns = true
        }
        let started = Date()
        do {
            let res = try await conn.request({ id in
                FetchAgentTimelineRequestMessage(
                    wholeTurns: wholeTurns, agentId: agentId, requestId: id,
                    direction: "tail", limit: limit, projection: "projected"
                )
            }, as: FetchAgentTimelineResponseMessage.self)
            fetchCount += 1
            fetchEntries += res.payload.entries.count
            fetchSeconds += Date().timeIntervalSince(started)
            let tail = res.payload.entries
            var next: [TimelineEntry]
            if mode == .full {
                next = tail
                hasOlder[agentId] = res.payload.hasOlder
            } else {
                guard res.payload.epoch == epochs[agentId] else { await fetchTimeline(agentId, mode: .full); return }
                guard let first = tail.first else { return }
                // 받은 것이 가진 것의 끝에 이어지고(사이가 비지 않고), 바뀔 수 있는 줄까지 거슬러 올라가야 한다
                let joins = (existing.last.map { $0.seqEnd + 1 >= first.seqStart } ?? false)
                    && (mode == .turns || existing[changeable].seqStart >= first.seqStart)
                guard joins else { await fetchTimeline(agentId, mode: mode == .rows ? .turns : .full); return }
                next = existing.filter { $0.seqStart < first.seqStart } + tail
            }
            // 받는 동안 스트림이 더 붙였으면 받은 것이 더 오래됐다. 덮어쓰지 않는다(빈 곳이 생기면 다음 조각이 다시 받게 한다)
            if res.payload.epoch == epochs[agentId], let now = timelines[agentId]?.last?.seqEnd, let got = next.last?.seqEnd, now > got,
               (timelines[agentId]?.count ?? 0) >= next.count { return }
            epochs[agentId] = res.payload.epoch
            var changed = false
            if next != existing { timelines[agentId] = next; timelineVersion[agentId, default: 0] += 1; changed = true }
            if let a = res.payload.agent, agents[agentId]?.snapshot != a { agents[agentId]?.snapshot = a; changed = true }
            if changed { bump() }
        } catch {
            note(error)
        }
    }

    enum FetchMode { case rows, turns, full }

    /// 타임라인의 앞부분을 400줄 더 받는다.
    public func loadOlder(_ agentId: String) async {
        guard hasOlder[agentId] == true else { return }
        limits[agentId] = (limits[agentId] ?? 400) + 400
        await fetchTimeline(agentId, mode: .full)
    }

    // MARK: 시키기

    /// 받침에서 전달. `steer`면 일하는 중인 턴에 지금 끼워 넣는다.
    public func send(_ agentId: String, text: String, steer: Bool = false, images: [Image] = [], files: [Uploaded] = []) async throws {
        let behavior: String? = steer ? "steer" : nil
        let attachments: JSONValue? = files.isEmpty ? nil : try? JSONValue.from(files.map { WorkspaceCreateRequestAgentAttachment.uploadedFile($0) })
        _ = try await conn.request { id in
            (try? JSONValue.from(SendAgentMessageRequest(
                requestId: id, agentId: agentId, text: text,
                messageId: UUID().uuidString.lowercased(), activeTurnBehavior: behavior,
                images: images.isEmpty ? nil : images.map { CreateAgentRequestMessageImage(data: $0.data, mimeType: $0.mimeType) },
                attachments: attachments
            ))) ?? .null
        }
        watchTimeline(agentId)
    }

    public typealias Uploaded = WorkspaceCreateRequestAgentAttachmentUploadedFile

    public struct UploadFailure: LocalizedError {
        public let message: String
        public var errorDescription: String? { message }
        public init(message: String) { self.message = message }
    }

    /// 파일 하나를 데몬에 올린다(file.upload.request 뒤에 FileBegin·FileChunk·FileEnd 바이너리 프레임).
    /// 데몬이 자기 쪽 uploads 폴더에 둔 경로를 돌려준다. 원격 데몬이어도 에이전트가 그 파일을 읽을 수 있다.
    public func upload(_ url: URL, mimeType: String) async throws -> Uploaded {
        let data = try Data(contentsOf: url)
        let modified = ((try? url.resourceValues(forKeys: [.contentModificationDateKey]))?.contentModificationDate ?? Date())
        let iso = ISO8601DateFormatter().string(from: modified)
        final class IdBox: @unchecked Sendable { var id: String? }
        let box = IdBox()
        let name = url.lastPathComponent, size = data.count
        let response = Task { [conn] in
            try await conn.request({ id in
                box.id = id
                return FileUploadRequest(fileName: name, mimeType: mimeType, size: size, modifiedAt: iso, requestId: id)
            }, as: FileUploadResponse.self, timeout: 120)
        }
        // 요청이 먼저 닿아 데몬이 받을 자리를 만든 뒤에 프레임을 보낸다(같은 소켓이라 순서는 지켜진다)
        try await Task.sleep(for: .milliseconds(150))
        guard let rid = box.id else { response.cancel(); throw UploadFailure(message: "데몬에 연결되어 있지 않다") }
        func frame(_ op: UInt8, _ body: Data) -> Data {
            let id = Data(rid.utf8)
            var out = Data([op, UInt8(id.count)]); out.append(id); out.append(body); return out
        }
        let meta = try JSONSerialization.data(withJSONObject: ["mime": mimeType, "size": data.count, "encoding": "binary", "modifiedAt": iso, "fileName": url.lastPathComponent])
        var begin = Data([UInt8(meta.count >> 8), UInt8(meta.count & 0xff)]); begin.append(meta)
        try await conn.sendBinary(frame(0x10, begin))
        var at = 0
        while at < data.count {
            let end = min(data.count, at + 256 * 1024)
            try await conn.sendBinary(frame(0x11, data.subdata(in: at..<end)))
            at = end
        }
        try await conn.sendBinary(frame(0x12, Data()))
        let r = try await response.value
        if let f = r.payload.file { return f }
        throw UploadFailure(message: r.payload.error ?? "파일을 올리지 못했다")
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
            (try? JSONValue.from(ClearAgentAttentionMessage(agentId: .string(agentId), requestId: id))) ?? .null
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
        var response: PermissionResolution
        if allow {
            var a = PermissionResolutionAllow()
            a.selectedActionId = actionId
            a.updatedInput = updatedInput
            a.updatedPermissions = updatedPermissions
            response = .allow(a)
        } else {
            var d = PermissionResolutionDeny()
            d.selectedActionId = actionId
            d.message = message
            response = .deny(d)
        }
        // 데몬은 같은 requestId의 agent_permission_resolved로 답한다. 기다리지 않고 보낸다.
        try await conn.send(try JSONValue.from(AgentPermissionResponseMessage(agentId: agentId, requestId: request.id, response: response)))
        permissions[agentId]?.removeAll { $0.id == request.id }
        bump()
    }

    /// 새 티켓: 그 폴더에서 일할 최상위 에이전트를 만들고 첫 요청을 보낸다.
    /// `mcpServers`는 데몬이 에이전트에 그대로 넘기는 MCP 서버 설정이다(작업대 도구 등).
    public func create(cwd: String, prompt: String, provider: String = "claude", model: String? = nil,
                       modeId: String? = nil, thinking: String? = nil, title: String? = nil,
                       mcpServers: [String: CreateAgentRequestMessageConfigMcpServersValue]? = nil, labels: [String: String] = [:],
                       attachments: [JSONValue]? = nil, background: Bool = false,
                       featureValues: [String: JSONValue]? = nil, images: [Image] = [],
                       worktreeBranch: String? = nil) async throws -> String
    {
        let config = CreateAgentRequestMessageConfig(
            provider: provider, cwd: cwd, modeId: modeId, model: model, thinkingOptionId: thinking, featureValues: featureValues,
            title: title, mcpServers: mcpServers
        )
        var allLabels = labels
        if allLabels["apis"] == nil { allLabels["apis"] = "ticket" }
        let labelsNow = allLabels
        let imageList = images.isEmpty ? nil : images.map { CreateAgentRequestMessageImage(data: $0.data, mimeType: $0.mimeType) }
        let clientMessageId = UUID().uuidString.lowercased()
        if let branch = worktreeBranch {
            let agent = WorkspaceCreateRequestAgent(
                config: config, initialPrompt: prompt, clientMessageId: clientMessageId, images: imageList,
                attachments: try attachments.map { try JSONValue.array($0).decode([WorkspaceCreateRequestAgentAttachment].self) },
                labels: labelsNow
            )
            return try await createInWorktree(repo: cwd, branch: branch, agent: agent)
        }
        let res = try await conn.request({ id in
            (try? JSONValue.from(CreateAgentRequestMessage(
                config: config, initialPrompt: prompt, clientMessageId: clientMessageId, images: imageList,
                attachments: attachments.map { .array($0) }, background: background ? true : nil, labels: labelsNow, requestId: id
            ))) ?? .null
        }, timeout: 60)
        if res["payload"]?["status"]?.stringValue == "agent_create_failed", let failed = try? res["payload"]?.decode(AgentCreateFailedStatusPayload.self) {
            throw DaemonConnection.Failure.rpc(type: "create_agent_request", message: failed.error, code: failed.errorCode)
        }
        guard let payload = res["payload"] else { throw DaemonConnection.Failure.rpc(type: "create_agent_request", message: "응답이 비었다", code: nil) }
        let created = try payload.decode(AgentCreatedStatusPayload.self).agent
        agents[created.id] = agents[created.id] ?? Agent(snapshot: created, project: nil)
        watchTimeline(created.id)
        bump()
        // 만든 에이전트의 스트림을 바로 받는다(일하는 동안 대화 줄이 차오르게)
        watched.insert(created.id)
        await updateTimelineSubscription()
        return created.id
    }

    /// 새 워크트리(그 레포에서 갈라진 브랜치)를 만들고 그 안에서 일할 에이전트를 만든다.
    private func createInWorktree(repo: String, branch: String, agent: WorkspaceCreateRequestAgent) async throws -> String {
        let res = try await conn.request({ id in
            WorkspaceCreateRequest(
                agent: agent, requestId: id, idempotencyKey: id,
                source: .worktree(WorkspaceCreateRequestSourceWorktree(cwd: repo, action: "branch-off", branchName: branch))
            )
        }, as: WorkspaceCreateResponse.self, timeout: 180)
        guard let created = res.payload.agent else {
            throw DaemonConnection.Failure.rpc(type: "workspace.create.request", message: res.payload.error ?? "에이전트를 만들지 못했다", code: res.payload.errorCode)
        }
        agents[created.id] = agents[created.id] ?? Agent(snapshot: created, project: nil)
        watchTimeline(created.id)
        watched.insert(created.id)
        bump()
        await updateTimelineSubscription()
        return created.id
    }

    /// 보낼 그림(base64, image/png·jpeg·gif·webp)
    public struct Image: Sendable, Equatable {
        public let data: String
        public let mimeType: String
        public init(data: String, mimeType: String) { self.data = data; self.mimeType = mimeType }
    }

    // MARK: 티켓 관리

    public func rename(_ agentId: String, to name: String) async throws {
        let r = try await conn.request({ id in UpdateAgentRequestMessage(agentId: agentId, name: name, requestId: id) }, as: UpdateAgentResponseMessage.self)
        if let err = r.payload.error { throw DaemonConnection.Failure.rpc(type: "update_agent_request", message: err, code: nil) }
    }

    /// 에이전트를 지운다(도우미 에이전트 정리, 시험 정리).
    public func delete(_ agentId: String) async {
        try? await deleteTicket(agentId)
    }

    /// 티켓을 지운다(되돌릴 수 없다: 데몬의 기록과 대화가 지워진다). 데몬은 지운 클라이언트에 agent_deleted로만 답하므로 여기서 목록에서 뺀다.
    public func deleteTicket(_ agentId: String) async throws {
        _ = try await conn.request({ id in (try? JSONValue.from(DeleteAgentRequestMessage(agentId: agentId, requestId: id))) ?? .null }, timeout: 60)
        agents[agentId] = nil
        timelines[agentId] = nil
        timelineVersion[agentId, default: 0] += 1
        permissions[agentId] = nil
        watched.remove(agentId)
        bump()
    }

    /// 보관한 티켓을 되살린다.
    public func unarchive(_ agentId: String) async throws {
        _ = try await conn.request({ id in (try? JSONValue.from(RefreshAgentRequestMessage(agentId: agentId, requestId: id))) ?? .null }, timeout: 60)
        await loadAgents()
    }

    /// 이 Mac의 다른 도구(Claude Code 등)에서 최근에 하던 세션
    public func recentSessions(cwd: String? = nil, query: String? = nil) async throws -> [ImportableSession] {
        let q = query?.isEmpty == false ? query : nil
        let r = try await conn.request({ id in
            FetchRecentProviderSessionsRequestMessage(requestId: id, cwd: cwd, limit: 60, query: q)
        }, as: FetchRecentProviderSessionsResponseMessage.self, timeout: 60)
        return r.payload.entries.map { e in
            ImportableSession(provider: e.providerId, providerLabel: e.providerLabel, handle: e.providerHandleId, cwd: e.cwd,
                              title: e.title ?? e.firstPromptPreview ?? e.lastPromptPreview ?? "제목 없음", lastActivityAt: e.lastActivityAt)
        }
    }

    /// 그 세션을 티켓으로 가져온다.
    public func importSession(_ s: ImportableSession) async throws -> String {
        let r = try await conn.request({ id in
            (try? JSONValue.from(ImportAgentRequestMessage(providerId: s.provider, providerHandleId: s.handle, cwd: s.cwd,
                                                          labels: ["apis": "ticket"], requestId: id))) ?? .null
        }, timeout: 120)
        if r["payload"]?["status"]?.stringValue == "agent_create_failed", let failed = try? r["payload"]?.decode(AgentCreateFailedStatusPayload.self) {
            throw DaemonConnection.Failure.rpc(type: "import_agent_request", message: failed.error, code: failed.errorCode)
        }
        await loadAgents()
        return r["payload"]?["agentId"]?.stringValue ?? ""
    }

    /// 그 에이전트의 대화를 다른 에이전트에 넘길 첨부로 받는다(사이드 채팅).
    /// 그 사용자 메시지 앞으로 되감는다(mode: conversation · files · both). 데몬이 타임라인을 바꿔 보낸다
    public func rewind(_ agentId: String, messageId: String, mode: String) async throws {
        let r = try await conn.request({ id in AgentRewindRequestMessage(agentId: agentId, messageId: messageId, mode: mode, requestId: id) },
                                       as: AgentRewindResponseMessage.self, timeout: 120)
        if !r.payload.ok { throw DaemonConnection.Failure.rpc(type: "agent.rewind.request", message: r.payload.error ?? "되감지 못했다", code: nil) }
        timelines[agentId] = []
        epochs[agentId] = nil
        timelineVersion[agentId, default: 0] += 1
        scheduleRefetch(agentId, delay: 0)
        bump()
    }

    public func forkContext(_ agentId: String) async throws -> JSONValue? {
        let r = try await conn.request({ id in AgentForkContextRequestMessage(agentId: agentId, requestId: id) }, as: AgentForkContextResponseMessage.self)
        if let err = r.payload.error { throw DaemonConnection.Failure.rpc(type: "agent.fork_context.request", message: err, code: nil) }
        return try r.payload.attachment.map { try JSONValue.from($0) }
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

    /// 그 티켓의 대화에서 찾는 말이 든 자리(사용자·에이전트 줄의 seq)
    public func searchTimeline(_ agentId: String, query: String) async throws -> [Int] {
        let r = try await conn.request({ id in AgentTimelineSearchRequestMessage(agentId: agentId, requestId: id, query: query) },
                                       as: AgentTimelineSearchResponseMessage.self, timeout: 20)
        if let err = r.payload.error { throw DaemonConnection.Failure.rpc(type: "agent.timeline.search.request", message: err, code: nil) }
        return r.payload.locations.map(\.seq)
    }

    /// 데몬에 아무 요청이나 보낸다(생성하지 않은 메시지: 변경, 파일, 터미널).
    public func raw(_ build: @escaping @Sendable (String) -> JSONValue, timeout: TimeInterval = 30) async throws -> JSONValue {
        try await conn.request(build, timeout: timeout)
    }
}
