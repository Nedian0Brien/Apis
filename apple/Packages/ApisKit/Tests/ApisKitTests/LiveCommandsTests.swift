import Foundation
import Testing
@testable import ApisSync

/// APIS_COMMANDS=1: 첫 티켓의 명령 목록과 빠른 모드 설정을 확인한다.
@MainActor
@Suite(.enabled(if: ProcessInfo.processInfo.environment["APIS_COMMANDS"] == "1"))
struct LiveCommandsTests {
    @Test func commandsAndFastMode() async throws {
        let store = AgentStore(url: URL(string: ProcessInfo.processInfo.environment["APIS_DAEMON_URL"] ?? "ws://127.0.0.1:6780/ws")!)
        store.start()
        let end = Date().addingTimeInterval(10)
        while Date() < end, store.tickets.isEmpty { try? await Task.sleep(for: .milliseconds(200)) }
        let a = try #require(store.tickets.first)
        let raw = try await store.raw { rid in ["type": "list_commands_request", "agentId": .string(a.id), "requestId": .string(rid)] }
        let names = (raw["payload"]?["commands"]?.arrayValue ?? []).compactMap { $0["name"]?.stringValue }
        print("commands:", names.count, names.prefix(12))
        let f = try await store.raw { rid in ["type": "set_agent_feature_request", "agentId": .string(a.id), "featureId": "fast_mode", "value": true, "requestId": .string(rid)] }
        print("fast_mode:", f["payload"] ?? .null)
        _ = try await store.raw { rid in ["type": "set_agent_feature_request", "agentId": .string(a.id), "featureId": "fast_mode", "value": false, "requestId": .string(rid)] }
    }
}
