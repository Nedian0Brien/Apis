import Foundation
import Testing
@testable import ApisSync
@testable import ApisProtocol

@MainActor
@Suite(.enabled(if: ProcessInfo.processInfo.environment["APIS_DAEMON_URL"] != nil))
struct LiveStoreTests {
    let url = URL(string: ProcessInfo.processInfo.environment["APIS_DAEMON_URL"] ?? "ws://127.0.0.1:6768/ws")!

    func wait(_ store: AgentStore, _ cond: () -> Bool, seconds: Double = 10) async {
        let end = Date().addingTimeInterval(seconds)
        while !cond(), Date() < end { try? await Task.sleep(for: .milliseconds(100)) }
    }

    @Test func loadsAgentsAndTimeline() async throws {
        let store = AgentStore(url: url)
        store.start()
        await wait(store, { !store.agents.isEmpty })
        let t = try #require(store.tickets.first)
        print("ticket", t.id.prefix(8), t.snapshot.status, t.snapshot.title ?? "-", "perms", store.permissions[t.id]?.count ?? 0)
        store.watchTimeline(t.id)
        await wait(store, { !(store.timelines[t.id] ?? []).isEmpty })
        for e in store.timelines[t.id] ?? [] {
            switch e.item {
            case .userMessage(let m): print("user:", m.text.prefix(60))
            case .assistantMessage(let m): print("assistant:", m.text.prefix(60))
            case .toolCall(let c): print("tool:", c)
            default: print("other", e.seqStart)
            }
        }
        if ProcessInfo.processInfo.environment["APIS_ANSWER"] == "1", let p = store.permissions[t.id]?.first {
            try await store.answer(t.id, request: p, allow: true)
            await wait(store, { store.agents[t.id]?.snapshot.status != "running" }, seconds: 40)
            print("after answer:", store.agents[t.id]?.snapshot.status ?? "?", (store.timelines[t.id] ?? []).count)
        }
    }
}
