import Foundation
import ApisConnection
import ApisProtocol

/// 데몬의 터미널: 목록, 만들기, 구독(슬롯), 입력과 크기. 출력은 이진 프레임으로 온다.
/// 프레임: [opcode, slot, payload…]. 1 출력, 4 스냅숏, 5 복원(한 번에), 6 다시 그리기 시작(JSON), 7 다시 그리기 데이터, 8 끝.
@MainActor
public final class TerminalHub {
    public struct Info: Identifiable, Sendable, Equatable {
        public let id: String
        public let name: String
        public let cwd: String
    }

    public enum Event: Sendable {
        case output(Data)
        /// 처음 붙을 때 지금까지의 화면을 다시 그린다. 시작에 화면을 지우고, 데이터를 그대로 쓴다.
        case replayBegin(rows: Int?, cols: Int?)
        case replayData(Data)
        case replayEnd
    }

    private let conn: DaemonConnection
    private var receivers: [UInt8: (terminalId: String, receive: (Event) -> Void)] = [:]
    private var pumping = false

    public init(conn: DaemonConnection) {
        self.conn = conn
    }

    private func pump() {
        guard !pumping else { return }
        pumping = true
        Task { [weak self] in
            guard let stream = self?.conn.binary else { return }
            for await frame in stream {
                guard let self, frame.count >= 2 else { continue }
                let bytes = [UInt8](frame.prefix(2))
                guard let r = self.receivers[bytes[1]] else { continue }
                let payload = frame.dropFirst(2)
                switch bytes[0] {
                case 0x01: r.receive(.output(Data(payload)))
                case 0x05:
                    r.receive(.replayBegin(rows: nil, cols: nil)); r.receive(.replayData(Data(payload))); r.receive(.replayEnd)
                case 0x06:
                    let meta = (try? JSONDecoder().decode(JSONValue.self, from: Data(payload)))
                    r.receive(.replayBegin(rows: meta?["rows"]?.numberValue.map(Int.init), cols: meta?["cols"]?.numberValue.map(Int.init)))
                case 0x07: r.receive(.replayData(Data(payload)))
                case 0x08: r.receive(.replayEnd)
                default: break
                }
            }
        }
    }

    public func list(cwd: String) async throws -> [Info] {
        let raw = try await conn.request { id in ["type": "list_terminals_request", "cwd": .string(cwd), "requestId": .string(id)] }
        return (raw["payload"]?["terminals"]?.arrayValue ?? []).compactMap(Self.info)
    }

    public func create(cwd: String, rows: Int, cols: Int) async throws -> Info {
        let raw = try await conn.request { id in
            ["type": "create_terminal_request", "cwd": .string(cwd), "requestId": .string(id),
             "size": ["rows": .number(Double(rows)), "cols": .number(Double(cols))]]
        }
        if let err = raw["payload"]?["error"]?.stringValue { throw DaemonConnection.Failure.rpc(type: "create_terminal_request", message: err, code: nil) }
        guard let t = raw["payload"]?["terminal"], let info = Self.info(t) else {
            throw DaemonConnection.Failure.rpc(type: "create_terminal_request", message: "터미널을 만들지 못했다", code: nil)
        }
        return info
    }

    /// 터미널에 붙는다. 지금까지의 화면을 다시 그린 뒤 출력이 이어진다. 돌려주는 함수로 뗀다.
    public func subscribe(_ terminalId: String, rows: Int, cols: Int, receive: @escaping (Event) -> Void) async throws -> () -> Void {
        pump()
        let raw = try await conn.request { id in
            ["type": "subscribe_terminal_request", "terminalId": .string(terminalId), "requestId": .string(id),
             "restore": ["mode": "full-snapshot", "scrollbackLines": 2000, "size": ["rows": .number(Double(rows)), "cols": .number(Double(cols))]]]
        }
        if let err = raw["payload"]?["error"]?.stringValue { throw DaemonConnection.Failure.rpc(type: "subscribe_terminal_request", message: err, code: nil) }
        guard let slot = raw["payload"]?["slot"]?.numberValue else {
            throw DaemonConnection.Failure.rpc(type: "subscribe_terminal_request", message: "슬롯을 받지 못했다", code: nil)
        }
        let key = UInt8(Int(slot) & 0xff)
        receivers[key] = (terminalId, receive)
        return { [weak self] in
            guard let self else { return }
            if self.receivers[key]?.terminalId == terminalId { self.receivers[key] = nil }
            Task { try? await self.conn.send(["type": "unsubscribe_terminal_request", "terminalId": .string(terminalId)]) }
        }
    }

    public func input(_ terminalId: String, _ text: String) {
        Task { try? await conn.send(["type": "terminal_input", "terminalId": .string(terminalId), "message": ["type": "input", "data": .string(text)]]) }
    }

    public func resize(_ terminalId: String, rows: Int, cols: Int) {
        Task {
            try? await conn.send(["type": "terminal_input", "terminalId": .string(terminalId),
                                  "message": ["type": "resize", "rows": .number(Double(rows)), "cols": .number(Double(cols)), "intent": "claim"]])
        }
    }

    /// 터미널 화면의 글(색 코드를 걷은 줄)
    public func capture(_ terminalId: String) async -> [String] {
        let raw = try? await conn.request { id in
            ["type": "capture_terminal_request", "terminalId": .string(terminalId), "stripAnsi": true, "requestId": .string(id)]
        }
        return raw?["payload"]?["lines"]?.arrayValue?.compactMap(\.stringValue) ?? []
    }

    public func kill(_ terminalId: String) async {
        _ = try? await conn.request { id in ["type": "kill_terminal_request", "terminalId": .string(terminalId), "requestId": .string(id)] }
    }

    static func info(_ t: JSONValue) -> Info? {
        guard let id = t["id"]?.stringValue else { return nil }
        return Info(id: id, name: t["title"]?.stringValue ?? t["name"]?.stringValue ?? "zsh", cwd: t["cwd"]?.stringValue ?? "")
    }
}
