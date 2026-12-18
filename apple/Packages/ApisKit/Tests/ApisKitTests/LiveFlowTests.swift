import Foundation
import Testing
@testable import ApisSync
@testable import ApisProtocol

/// 실제 데몬에서 새 티켓을 만들고, 이어서 시키고, 끝나는지 본다. APIS_FLOW=1일 때만(실제 모델을 부른다).
@MainActor
@Suite(.enabled(if: ProcessInfo.processInfo.environment["APIS_FLOW"] == "1"))
struct LiveFlowTests {
    let url = URL(string: ProcessInfo.processInfo.environment["APIS_DAEMON_URL"] ?? "ws://127.0.0.1:6768/ws")!

    func wait(_ seconds: Double = 60, _ cond: () -> Bool) async {
        let end = Date().addingTimeInterval(seconds)
        while !cond(), Date() < end { try? await Task.sleep(for: .milliseconds(200)) }
    }

    @Test func createSendFinish() async throws {
        let store = AgentStore(url: url)
        store.start()
        await wait(10) { if case .connected = store.connection { return true }; return false }
        // 앞서 멈춰 있던 테스트 에이전트는 거절하고 보관한다
        for a in store.tickets where !(store.permissions[a.id] ?? []).isEmpty {
            for p in store.permissions[a.id] ?? [] { try await store.answer(a.id, request: p, allow: false, message: "test cleanup") }
            try? await store.cancel(a.id)
        }
        let id = try await store.create(cwd: "/tmp/apis-sandbox", prompt: "Reply with exactly: ok", model: "claude-haiku-5-5", title: "흐름 확인")
        #expect(!id.isEmpty)
        await wait(90) { store.agents[id]?.snapshot.status == "idle" && !(store.timelines[id] ?? []).isEmpty }
        let first = store.timelines[id] ?? []
        print("after create:", store.agents[id]?.snapshot.status ?? "?", first.count)
        try await store.send(id, text: "Now reply with exactly: done")
        await wait(5) { store.agents[id]?.snapshot.status == "running" }
        // 데몬은 턴이 끝난 상태를 답 줄보다 먼저 보낼 수 있다. 보낸 말 뒤에 답이 올 때까지 기다린다.
        await wait(90) {
            guard store.agents[id]?.snapshot.status == "idle" else { return false }
            let items = store.timelines[id] ?? []
            guard let sent = items.lastIndex(where: { if case .userMessage = $0.item { return true }; return false }), items.count > first.count else { return false }
            return items[(sent + 1)...].contains { if case .assistantMessage = $0.item { return true }; return false }
        }
        for e in store.timelines[id] ?? [] {
            switch e.item {
            case .userMessage(let m): print("user:", m.text)
            case .assistantMessage(let m): print("assistant:", m.text, e.turnMetrics?.map { "\($0.label)=\($0.value)" } ?? [])
            default: print("item", e.seqStart)
            }
        }
        #expect((store.timelines[id] ?? []).count >= 4)
        try await store.archive(id)
    }
}
