import Foundation

/// 데몬이 보내는 WebSocket 프레임 하나.
public enum InboundFrame: Sendable {
    case pong
    case helloRejected(WSHelloRejectedMessage)
    /// 세션 메시지. RPC 응답이면 그 요청의 id가 함께 온다(응답의 본문은 기다리던 쪽이 원본에서 바로 푼다)
    case session(SessionMessage, requestId: String?)
    case unknown

    /// 프레임의 머리만 먼저 읽는다: 종류, 세션 메시지의 종류, 상태, 요청 id.
    private struct Head: Decodable {
        struct Message: Decodable {
            struct Payload: Decodable { let requestId: String?; let status: String? }
            let type: String?
            let requestId: String?
            let payload: Payload?
        }
        let type: String?
        let message: Message?
    }

    /// 봉투 안의 메시지를 원본 바이트에서 바로 푼다(JSONValue를 거치지 않는다)
    private struct Envelope<T: Decodable>: Decodable { let message: T }
    private struct Payload<T: Decodable>: Decodable { let payload: T }

    public static func decode(_ data: Data) throws -> InboundFrame {
        let head = try JSONDecoder().decode(Head.self, from: data)
        switch head.type {
        case "pong":
            return .pong
        case "hello.rejected":
            return .helloRejected(try JSONDecoder().decode(WSHelloRejectedMessage.self, from: data))
        case "session":
            guard let m = head.message else { return .unknown }
            let requestId = m.payload?.requestId ?? m.requestId
            return .session(SessionMessage(type: m.type ?? "", status: m.payload?.status, data: data, isReply: requestId != nil), requestId: requestId)
        default:
            return .unknown
        }
    }

    /// 세션 봉투 안의 메시지를 T로 푼다(RPC 응답을 기다리던 쪽이 쓴다)
    public static func message<T: Decodable>(_ type: T.Type, from data: Data) throws -> T {
        try JSONDecoder().decode(Envelope<T>.self, from: data).message
    }

    static func payload<T: Decodable>(_ type: T.Type, from data: Data) throws -> T {
        try JSONDecoder().decode(Envelope<Payload<T>>.self, from: data).message.payload
    }
}

/// `session` 봉투 안의 메시지. 앱이 쓰는 것만 타입으로 풀고 나머지는 원본을 둔다.
public enum SessionMessage: Sendable {
    case serverInfo(ServerInfoStatusPayload)
    case agentCreated(AgentCreatedStatusPayload)
    case agentCreateFailed(AgentCreateFailedStatusPayload)
    case status(String, JSONValue)
    case agentUpdate(AgentUpdateMessage)
    case agentStream(AgentStreamMessage)
    case permissionRequest(AgentPermissionRequestMessage)
    case permissionResolved(AgentPermissionResolvedMessage)
    case rpcError(RpcErrorMessage)
    /// 그 밖의 응답과 이벤트. RPC 응답은 `requestId`로 기다리던 쪽에 넘어간다.
    case other(type: String, raw: JSONValue)

    /// 원본 바이트에서 종류에 맞는 타입으로 바로 푼다. 못 풀면 원본(JSONValue)으로 둔다.
    init(type: String, status: String?, data: Data, isReply: Bool) {
        func raw() -> JSONValue { (try? InboundFrame.message(JSONValue.self, from: data)) ?? .null }
        do {
            switch type {
            case "status":
                switch status ?? "" {
                case "server_info": self = .serverInfo(try InboundFrame.payload(ServerInfoStatusPayload.self, from: data))
                case "agent_created": self = .agentCreated(try InboundFrame.payload(AgentCreatedStatusPayload.self, from: data))
                case "agent_create_failed": self = .agentCreateFailed(try InboundFrame.payload(AgentCreateFailedStatusPayload.self, from: data))
                default: self = .status(status ?? "", raw()["payload"] ?? .null)
                }
            case "agent_update": self = .agentUpdate(try InboundFrame.message(AgentUpdateMessage.self, from: data))
            case "agent_stream": self = .agentStream(try InboundFrame.message(AgentStreamMessage.self, from: data))
            case "agent_permission_request": self = .permissionRequest(try InboundFrame.message(AgentPermissionRequestMessage.self, from: data))
            case "agent_permission_resolved": self = .permissionResolved(try InboundFrame.message(AgentPermissionResolvedMessage.self, from: data))
            case "rpc_error": self = .rpcError(try InboundFrame.message(RpcErrorMessage.self, from: data))
            // RPC 응답(큰 타임라인 등)은 기다리던 쪽이 원본에서 바로 푼다. 여기서 다시 풀지 않는다
            default: self = .other(type: type, raw: isReply ? .null : raw())
            }
        } catch {
            self = .other(type: type, raw: raw())
        }
    }

    public init(_ raw: JSONValue) {
        let type = raw["type"]?.stringValue ?? ""
        do {
            switch type {
            case "status":
                let status = raw["payload"]?["status"]?.stringValue ?? ""
                let payload = raw["payload"] ?? .null
                switch status {
                case "server_info": self = .serverInfo(try payload.decode(ServerInfoStatusPayload.self))
                case "agent_created": self = .agentCreated(try payload.decode(AgentCreatedStatusPayload.self))
                case "agent_create_failed":
                    self = .agentCreateFailed(try payload.decode(AgentCreateFailedStatusPayload.self))
                default: self = .status(status, payload)
                }
            case "agent_update": self = .agentUpdate(try raw.decode(AgentUpdateMessage.self))
            case "agent_stream": self = .agentStream(try raw.decode(AgentStreamMessage.self))
            case "agent_permission_request": self = .permissionRequest(try raw.decode(AgentPermissionRequestMessage.self))
            case "agent_permission_resolved":
                self = .permissionResolved(try raw.decode(AgentPermissionResolvedMessage.self))
            case "rpc_error": self = .rpcError(try raw.decode(RpcErrorMessage.self))
            default: self = .other(type: type, raw: raw)
            }
        } catch {
            self = .other(type: type, raw: raw)
        }
    }

    /// RPC 응답이면 그 요청의 id.
    public static func requestId(of raw: JSONValue) -> String? {
        raw["payload"]?["requestId"]?.stringValue ?? raw["requestId"]?.stringValue
    }
}

/// 데몬에 보내는 프레임.
public enum OutboundFrame {
    public static func hello(_ hello: WSHelloMessage) throws -> Data {
        try JSONEncoder().encode(hello)
    }

    public static func session(_ message: JSONValue) throws -> Data {
        try JSONEncoder().encode(JSONValue.object(["type": "session", "message": message]))
    }

    private struct Session<T: Encodable>: Encodable { let type = "session"; let message: T }

    /// 타입이 있는 메시지를 JSONValue를 거치지 않고 봉투에 싼다
    public static func session<T: Encodable>(typed message: T) throws -> Data {
        try JSONEncoder().encode(Session(message: message))
    }

    public static func ping() throws -> Data {
        try JSONEncoder().encode(JSONValue.object(["type": "ping"]))
    }
}
