import Foundation

/// 데몬이 보내는 WebSocket 프레임 하나.
public enum InboundFrame: Sendable {
    case pong
    case helloRejected(WSHelloRejectedMessage)
    case session(SessionMessage)
    case unknown(JSONValue)

    public static func decode(_ data: Data) throws -> InboundFrame {
        let raw = try JSONDecoder().decode(JSONValue.self, from: data)
        switch raw["type"]?.stringValue {
        case "pong":
            return .pong
        case "hello.rejected":
            return .helloRejected(try raw.decode(WSHelloRejectedMessage.self))
        case "session":
            guard let message = raw["message"] else { return .unknown(raw) }
            return .session(SessionMessage(message))
        default:
            return .unknown(raw)
        }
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

    public static func ping() throws -> Data {
        try JSONEncoder().encode(JSONValue.object(["type": "ping"]))
    }
}
