import Foundation
import Testing
@testable import ApisSync

/// APIS_CLEANUP=1: 그 데몬에서 시험으로 만든 티켓(폴더가 /tmp/apis-로 시작)을 지운다.
@MainActor
@Suite(.enabled(if: ProcessInfo.processInfo.environment["APIS_CLEANUP"] == "1"))
struct LiveCleanup {
    @Test func cleanup() async throws {
        let env = ProcessInfo.processInfo.environment
        let store = AgentStore(url: URL(string: env["APIS_DAEMON_URL"] ?? "ws://127.0.0.1:6768/ws")!)
        store.start()
        let end = Date().addingTimeInterval(10)
        while Date() < end, store.agents.isEmpty { try? await Task.sleep(for: .milliseconds(200)) }
        for a in store.agents.values where a.snapshot.cwd.hasPrefix("/tmp/apis-") || a.snapshot.cwd.hasPrefix("/private/tmp/apis-") {
            let id = a.id
            _ = try? await store.raw { rid in ["type": "delete_agent_request", "agentId": .string(id), "requestId": .string(rid)] }
            print("deleted", id.prefix(8), a.snapshot.cwd)
        }
    }
}
