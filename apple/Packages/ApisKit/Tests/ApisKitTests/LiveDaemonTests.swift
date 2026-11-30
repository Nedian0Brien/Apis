import Foundation
import Testing
@testable import ApisConnection
@testable import ApisProtocol

/// 개발 데몬(APIS_DAEMON_URL, 예: ws://127.0.0.1:6768/ws)이 떠 있을 때만 돈다.
@Suite(.enabled(if: ProcessInfo.processInfo.environment["APIS_DAEMON_URL"] != nil))
struct LiveDaemonTests {
    let url = URL(string: ProcessInfo.processInfo.environment["APIS_DAEMON_URL"] ?? "ws://127.0.0.1:6768/ws")!

    @Test func helloAndFetchAgents() async throws {
        let conn = DaemonConnection(url: url)
        await conn.start()
        var connected = false
        for await s in conn.states {
            if case .connected = s { connected = true; break }
            if case .disconnected(let r) = s { Issue.record("disconnected: \(r)"); break }
        }
        #expect(connected)
        let res = try await conn.request({ id in FetchAgentsRequestMessage(requestId: id) }, as: FetchAgentsResponseMessage.self)
        print("agents:", res.payload.entries.map { "\($0.agent.id.prefix(8)) \($0.agent.status) \($0.agent.title ?? "-")" })
        await conn.stop()
    }
}
