import Foundation
import Testing
@testable import ApisConnection
@testable import ApisSync

/// APIS_RECOVERY=<레포 루트>: 6769에 데몬을 띄우고, 티켓을 만든 뒤 데몬을 죽였다 다시 띄워 다시 붙는지 본다.
@MainActor
@Suite(.enabled(if: ProcessInfo.processInfo.environment["APIS_RECOVERY"] != nil))
struct LiveRecoveryTests {
    func daemon(_ root: String) throws -> Process {
        let p = Process()
        p.executableURL = URL(fileURLWithPath: "/opt/homebrew/bin/node")
        p.arguments = [root + "/packages/server/dist/scripts/supervisor-entrypoint.js"]
        var env = ProcessInfo.processInfo.environment
        env["PASEO_HOME"] = "/tmp/apis-rec-home"; env["PASEO_LISTEN"] = "127.0.0.1:6769"
        env["PASEO_DICTATION_ENABLED"] = "false"; env["PASEO_NODE_ENV"] = "development"
        p.environment = env
        p.standardOutput = FileHandle.nullDevice; p.standardError = FileHandle.nullDevice
        try p.run()
        return p
    }

    func wait(_ s: Double, _ cond: () -> Bool) async -> Bool {
        let end = Date().addingTimeInterval(s)
        while Date() < end { if cond() { return true }; try? await Task.sleep(for: .milliseconds(200)) }
        return false
    }

    @Test func reconnectAfterDaemonRestart() async throws {
        let root = ProcessInfo.processInfo.environment["APIS_RECOVERY"]!
        var d = try daemon(root)
        defer { d.terminate() }
        let store = AgentStore(url: URL(string: "ws://127.0.0.1:6769/ws")!)
        store.start()
        #expect(await wait(30) { if case .connected = store.connection { return true }; return false })
        let id = try await store.create(cwd: "/tmp/apis-git", prompt: "Reply with exactly: before", model: "claude-haiku-5-5")
        #expect(await wait(60) { store.agents[id]?.snapshot.status == "idle" })
        var updates = 0
        let counter = Task { for await m in store.conn.events { if case .agentUpdate = m { updates += 1 } } }
        // 데몬을 죽인다(감독 프로세스와 일꾼 모두)
        d.interrupt(); try? await Task.sleep(for: .seconds(1)); d.terminate()
        let kill = Process(); kill.executableURL = URL(fileURLWithPath: "/usr/bin/pkill"); kill.arguments = ["-f", "apis-rec-home"]; try? kill.run(); kill.waitUntilExit()
        #expect(await wait(10) { if case .connected = store.connection { return false }; return true })
        print("끊김 확인:", store.connection)
        d = try daemon(root)
        let back = await wait(60) { if case .connected = store.connection { return true }; return false }
        print("다시 붙음:", back, store.connection)
        #expect(back)
        try? await Task.sleep(for: .seconds(2))
        print("티켓 남음:", store.agents[id] != nil, store.agents[id]?.snapshot.status ?? "-")
        #expect(store.agents[id] != nil)
        // 다시 붙은 뒤에 한 번 보내 두 번 받지 않는지(같은 턴이 하나만 생기는지)
        try await store.send(id, text: "Reply with exactly: after")
        #expect(await wait(60) { store.agents[id]?.snapshot.status == "idle" && (store.timelines[id] ?? []).count >= 4 })
        store.watchTimeline(id)
        try? await Task.sleep(for: .seconds(2))
        let users = (store.timelines[id] ?? []).filter { if case .userMessage = $0.item { return true }; return false }.count
        print("사용자 말 수:", users, "agent_update 받은 수:", updates)
        #expect(users == 2)
        counter.cancel()
        _ = try? await store.raw { rid in ["type": "delete_agent_request", "agentId": .string(id), "requestId": .string(rid)] }
    }
}
