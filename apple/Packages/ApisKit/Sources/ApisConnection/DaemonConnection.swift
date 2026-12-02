import Foundation
import ApisProtocol

/// 데몬 하나와의 WebSocket 연결. hello, RPC(requestId로 응답 짝짓기), ping, 끊기면 다시 붙기를 맡는다.
public actor DaemonConnection {
    public enum State: Sendable, Equatable {
        case idle
        case connecting
        case connected(serverId: String, version: String?)
        case disconnected(reason: String)
    }

    public enum Failure: Error, Sendable, LocalizedError {
        case rpc(type: String?, message: String, code: String?)
        case notConnected
        case timeout(String)
        case rejected(String)

        public var errorDescription: String? {
            switch self {
            case .rpc(let type, let message, _): return "\(type ?? "요청") 실패: \(message)"
            case .notConnected: return "데몬에 연결되어 있지 않다"
            case .timeout(let what): return "\(what) 응답이 오지 않았다"
            case .rejected(let reason): return "데몬이 연결을 거절했다: \(reason)"
            }
        }
    }

    public nonisolated let url: URL
    public nonisolated let clientId: String
    public nonisolated let events: AsyncStream<SessionMessage>
    public nonisolated let states: AsyncStream<State>
    /// 이진 프레임(터미널 출력 등). 첫 바이트가 종류, 둘째가 슬롯이다.
    public nonisolated let binary: AsyncStream<Data>
    private let binarySink: AsyncStream<Data>.Continuation

    private let eventSink: AsyncStream<SessionMessage>.Continuation
    private let stateSink: AsyncStream<State>.Continuation
    private let session: URLSession
    private var task: URLSessionWebSocketTask?
    private var pending: [String: CheckedContinuation<Data, Error>] = [:]
    private var helloWaiter: CheckedContinuation<ServerInfoStatusPayload, Error>?
    private var running = false
    private var generation = 0
    public private(set) var state: State = .idle
    public private(set) var serverInfo: ServerInfoStatusPayload?
    /// 릴레이를 거쳐 붙는지(페어링 정보). 있으면 끝에서 끝 암호화 채널을 연 뒤 hello를 보낸다.
    public nonisolated let relay: PairingOffer?
    private var channel: RelaySecureChannel?
    private var channelWaiter: CheckedContinuation<Void, Error>?

    public init(url: URL, clientId: String = "apis-mac-" + UUID().uuidString.prefix(8).lowercased()) {
        self.url = url
        self.relay = nil
        self.clientId = clientId
        (events, eventSink) = AsyncStream.makeStream(of: SessionMessage.self, bufferingPolicy: .unbounded)
        (states, stateSink) = AsyncStream.makeStream(of: State.self, bufferingPolicy: .bufferingNewest(8))
        (binary, binarySink) = AsyncStream.makeStream(of: Data.self, bufferingPolicy: .unbounded)
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 30
        session = URLSession(configuration: config)
    }

    /// 릴레이를 거쳐 데몬에 붙는다(iPhone·iPad).
    public init(offer: PairingOffer, clientId: String = "apis-mobile-" + UUID().uuidString.prefix(8).lowercased()) {
        self.url = offer.clientURL ?? URL(string: "ws://invalid/ws")!
        self.relay = offer
        self.clientId = clientId
        (events, eventSink) = AsyncStream.makeStream(of: SessionMessage.self, bufferingPolicy: .unbounded)
        (states, stateSink) = AsyncStream.makeStream(of: State.self, bufferingPolicy: .bufferingNewest(8))
        (binary, binarySink) = AsyncStream.makeStream(of: Data.self, bufferingPolicy: .unbounded)
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 30
        session = URLSession(configuration: config)
    }

    /// 연결을 시작하고, 끊기면 다시 붙는다. 첫 연결이 되거나 실패하면 돌아온다.
    public func start() async {
        guard !running else { return }
        running = true
        Task { await self.loop() }
    }

    public func stop() {
        running = false
        task?.cancel(with: .goingAway, reason: nil)
        task = nil
        setState(.idle)
    }

    private func setState(_ s: State) {
        state = s
        stateSink.yield(s)
    }

    private func loop() async {
        var delay: UInt64 = 300_000_000
        while running {
            do {
                try await connectOnce()
                delay = 300_000_000
                await receiveUntilClosed()
            } catch {
                setState(.disconnected(reason: error.localizedDescription))
            }
            // 이 소켓은 끝났다: 닫아 두어 다음 연결과 겹치지 않게 한다
            task?.cancel(with: .goingAway, reason: nil)
            task = nil
            failPending(Failure.notConnected)
            guard running else { break }
            try? await Task.sleep(nanoseconds: delay)
            delay = min(delay * 2, 5_000_000_000)
        }
    }

    private func connectOnce() async throws {
        setState(.connecting)
        generation += 1
        // 지난 연결의 닫힘 표시가 남아 있으면 새 연결이 곧바로 끝난 것으로 잘못 읽힌다
        closed = false
        task?.cancel(with: .goingAway, reason: nil)
        lastReceived = Date()
        let request = URLRequest(url: url)
        let t = session.webSocketTask(with: request)
        t.maximumMessageSize = 64 * 1024 * 1024
        task = t
        t.resume()
        let gen = generation
        Task { await self.receiveLoop(t) }
        if let relay {
            // 끝에서 끝 암호화: hello를 1초마다 다시 보내며 ready를 기다린다
            var ch = try RelaySecureChannel(daemonPublicKeyB64: relay.daemonPublicKeyB64)
            channel = ch
            let helloText = ch.helloText
            Task {
                for _ in 0..<15 {
                    guard gen == self.generation, await !self.channelIsOpen else { return }
                    try? await t.send(.string(helloText))
                    try? await Task.sleep(nanoseconds: 1_000_000_000)
                }
            }
            try await withCheckedThrowingContinuation { (c: CheckedContinuation<Void, Error>) in
                channelWaiter = c
                Task {
                    try? await Task.sleep(nanoseconds: 15_000_000_000)
                    self.expireChannel()
                }
            }
            _ = ch
        }
        let hello = WSHelloMessage(
            clientId: clientId,
            clientType: relay == nil ? "browser" : "mobile",
            protocolVersion: 1,
            appVersion: Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String,
            capabilities: WSHelloMessageCapabilities(explicit_event_subscriptions: true)
        )
        try await sendFrame(try OutboundFrame.hello(hello), on: t)
        Task { await self.pingLoop(gen) }
        let info = try await withCheckedThrowingContinuation { (c: CheckedContinuation<ServerInfoStatusPayload, Error>) in
            helloWaiter = c
            Task {
                try? await Task.sleep(nanoseconds: 10_000_000_000)
                self.expireHello()
            }
        }
        serverInfo = info
        setState(.connected(serverId: info.serverId, version: info.version?.stringValue))
    }

    var channelIsOpen: Bool { channel?.isOpen == true }

    private func expireChannel() {
        if let w = channelWaiter {
            channelWaiter = nil
            w.resume(throwing: Failure.timeout("릴레이 암호화"))
            task?.cancel(with: .goingAway, reason: nil)
        }
    }

    /// JSON 프레임 하나를 보낸다. 릴레이면 암호화한 레코드로.
    private func sendFrame(_ data: Data, on t: URLSessionWebSocketTask) async throws {
        if relay != nil {
            guard var ch = channel, ch.isOpen else { throw Failure.notConnected }
            let message = try ch.seal(text: true, data)
            channel = ch
            try await t.send(message)
        } else {
            try await t.send(.data(data))
        }
    }

    private func expireHello() {
        if let w = helloWaiter {
            helloWaiter = nil
            w.resume(throwing: Failure.timeout("hello"))
            task?.cancel(with: .goingAway, reason: nil)
        }
    }

    private var closedWaiter: CheckedContinuation<Void, Never>?
    private var closed = false

    private func receiveUntilClosed() async {
        if closed { closed = false; return }
        await withCheckedContinuation { c in closedWaiter = c }
        closed = false
    }

    private func markClosed(_ reason: String) {
        if let w = helloWaiter {
            helloWaiter = nil
            w.resume(throwing: Failure.rejected(reason))
        }
        setState(.disconnected(reason: reason))
        if let c = closedWaiter {
            closedWaiter = nil
            c.resume()
        } else {
            closed = true
        }
    }

    private func receiveLoop(_ t: URLSessionWebSocketTask) async {
        while true {
            do {
                let message = try await t.receive()
                // 지난 소켓에서 늦게 온 프레임은 버린다(이벤트가 두 번 들어오지 않게)
                guard t === task else { return }
                lastReceived = Date()
                if relay != nil {
                    try receiveRelay(message)
                    continue
                }
                switch message {
                case .data(let d):
                    // JSON은 「{」로 시작한다. 그 밖은 이진 프레임이다
                    if let first = d.first, first != UInt8(ascii: "{") { binarySink.yield(d) } else { handle(d) }
                case .string(let s):
                    handle(Data(s.utf8))
                @unknown default:
                    continue
                }
            } catch {
                if t === task { markClosed(error.localizedDescription) }
                return
            }
        }
    }

    /// 릴레이의 프레임: 열리기 전에는 ready를 기다리고, 열린 뒤에는 레코드를 푼다.
    private func receiveRelay(_ message: URLSessionWebSocketTask.Message) throws {
        guard var ch = channel else { return }
        if !ch.isOpen {
            if case .string(let text) = message, try ch.accept(text) {
                channel = ch
                channelWaiter?.resume()
                channelWaiter = nil
            }
            return
        }
        guard let frame = try ch.open(message) else { return }
        channel = ch
        if frame.text { handle(frame.data) } else { binarySink.yield(frame.data) }
    }

    private var lastReceived = Date()

    /// 20초마다 ping을 보낸다. 50초 동안 아무것도 오지 않으면(잠자기에서 깬 뒤의 죽은 연결) 끊고 다시 붙는다.
    private func pingLoop(_ gen: Int) async {
        while running, gen == generation {
            try? await Task.sleep(nanoseconds: 20_000_000_000)
            guard gen == generation, let t = task else { return }
            if Date().timeIntervalSince(lastReceived) > 50 {
                t.cancel(with: .goingAway, reason: nil)
                markClosed("응답이 없다")
                return
            }
            try? await self.sendFrame(try OutboundFrame.ping(), on: t)
        }
    }

    private func handle(_ data: Data) {
        guard let frame = try? InboundFrame.decode(data) else { return }
        switch frame {
        case .pong, .unknown:
            return
        case .helloRejected(let r):
            markClosed(r.reason)
        case .session(let message, let requestId):
            if case .serverInfo(let info) = message, let w = helloWaiter {
                helloWaiter = nil
                w.resume(returning: info)
            }
            if let id = requestId, let c = pending.removeValue(forKey: id) {
                if case .rpcError(let e) = message {
                    c.resume(throwing: Failure.rpc(type: e.payload.requestType, message: e.payload.error, code: e.payload.code))
                } else if case .agentCreateFailed(let f) = message {
                    c.resume(throwing: Failure.rpc(type: "create_agent_request", message: f.error, code: f.errorCode))
                } else {
                    // 응답의 원본 바이트를 넘긴다: 기다리던 쪽이 바라는 타입으로 한 번만 푼다
                    c.resume(returning: data)
                }
                // 응답은 이벤트로 흘리지 않는다(아무도 보지 않는 큰 응답을 다시 풀지 않게)
                if case .other = message { return }
            }
            eventSink.yield(message)
        }
    }

    private func failPending(_ error: Error) {
        let all = pending
        pending.removeAll()
        for c in all.values { c.resume(throwing: error) }
    }

    // MARK: 요청

    /// 요청을 보내고 같은 requestId의 응답(세션 메시지 원본)을 기다린다.
    public func request(_ build: @Sendable (String) -> JSONValue, timeout: TimeInterval = 30) async throws -> JSONValue {
        let message = try await send(build, what: { $0["type"]?.stringValue ?? "요청" }, encode: { try OutboundFrame.session($0) }, timeout: timeout)
        return try InboundFrame.message(JSONValue.self, from: message)
    }

    /// 보내고 같은 requestId의 응답 원본을 기다린다.
    private func send<Q>(_ build: @Sendable (String) -> Q, what: (Q) -> String, encode: (Q) throws -> Data, timeout: TimeInterval) async throws -> Data {
        guard let t = task, case .connected = state else { throw Failure.notConnected }
        let id = UUID().uuidString.lowercased()
        let message = build(id)
        let label = what(message)
        let frame = try encode(message)
        return try await withCheckedThrowingContinuation { c in
            pending[id] = c
            Task {
                do {
                    try await self.sendFrame(frame, on: t)
                } catch {
                    self.resolve(id, error: error)
                }
                try? await Task.sleep(nanoseconds: UInt64(timeout * 1_000_000_000))
                self.resolve(id, error: Failure.timeout(label))
            }
        }
    }

    private func resolve(_ id: String, error: Error) {
        pending.removeValue(forKey: id)?.resume(throwing: error)
    }

    /// 타입이 있는 요청. 응답을 R로 푼다.
    public func request<Q: Encodable & Sendable, R: Decodable>(
        _ build: @Sendable (String) -> Q, as: R.Type, timeout: TimeInterval = 30
    ) async throws -> R {
        let data = try await send(build, what: { _ in String(describing: Q.self) }, encode: { try OutboundFrame.session(typed: $0) }, timeout: timeout)
        return try InboundFrame.message(R.self, from: data)
    }

    /// 바이너리 프레임 하나(파일 올리기 등). 릴레이면 암호화한 바이너리 레코드로.
    public func sendBinary(_ data: Data) async throws {
        guard let t = task else { throw Failure.notConnected }
        if relay != nil {
            guard var ch = channel, ch.isOpen else { throw Failure.notConnected }
            let message = try ch.seal(text: false, data)
            channel = ch
            try await t.send(message)
        } else {
            try await t.send(.data(data))
        }
    }

    /// 응답을 기다리지 않는 메시지.
    public func send(_ message: JSONValue) async throws {
        guard let t = task else { throw Failure.notConnected }
        try await sendFrame(try OutboundFrame.session(message), on: t)
    }
}
