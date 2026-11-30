import Foundation
import Testing
@testable import ApisSync

/// APIS_CREATE_CWD 폴더에 짧은 티켓 하나를 만든다(화면 확인용).
@MainActor
@Suite(.enabled(if: ProcessInfo.processInfo.environment["APIS_CREATE_CWD"] != nil))
struct LiveCreateOnly {
    @Test func create() async throws {
        let env = ProcessInfo.processInfo.environment
        let store = AgentStore(url: URL(string: env["APIS_DAEMON_URL"] ?? "ws://127.0.0.1:6768/ws")!)
        store.start()
        let end = Date().addingTimeInterval(10)
        while Date() < end { if case .connected = store.connection { break }; try? await Task.sleep(for: .milliseconds(100)) }
        let id = try await store.create(cwd: env["APIS_CREATE_CWD"]!, prompt: env["APIS_CREATE_PROMPT"] ?? "Reply with exactly: ok",
                                        model: env["APIS_CREATE_MODEL"] ?? "claude-haiku-5-5", modeId: env["APIS_CREATE_MODE"],
                                        thinking: env["APIS_CREATE_THINKING"], title: env["APIS_CREATE_TITLE"])
        let end2 = Date().addingTimeInterval(90)
        while Date() < end2, store.agents[id]?.snapshot.status != "idle" { try? await Task.sleep(for: .milliseconds(300)) }
        print("created", id, store.agents[id]?.snapshot.status ?? "?", store.agents[id]?.snapshot.model ?? "-",
              store.agents[id]?.snapshot.currentModeId ?? "-", store.agents[id]?.snapshot.effectiveThinkingOptionId ?? "-",
              "title:", store.agents[id]?.snapshot.title ?? "-", "error:", store.agents[id]?.snapshot.lastError ?? "-")
        if env["APIS_CREATE_ARCHIVE"] == "1" { try await store.archive(id) }
    }
}
