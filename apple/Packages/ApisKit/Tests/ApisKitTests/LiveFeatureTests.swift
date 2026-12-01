import AppKit
import Foundation
import Testing
@testable import ApisSync

/// APIS_FEATURES=1: 모델 목록, 이름 바꾸기, 보관·되살리기, 세션 목록, 그림 보내기, 워크트리 티켓, 앞부분 불러오기를 실제 데몬(6780)에서 본다.
@MainActor
@Suite(.enabled(if: ProcessInfo.processInfo.environment["APIS_FEATURES"] == "1"), .serialized)
struct LiveFeatureTests {
    func wait(_ s: Double, _ cond: () -> Bool) async -> Bool {
        let end = Date().addingTimeInterval(s)
        while Date() < end { if cond() { return true }; try? await Task.sleep(for: .milliseconds(300)) }
        return false
    }

    func connected() async -> AgentStore {
        let store = AgentStore(url: URL(string: "ws://127.0.0.1:6780/ws")!)
        store.start()
        _ = await wait(10) { if case .connected = store.connection { return true }; return false }
        return store
    }

    /// 빨간 사각형 PNG(그림 보내기용)
    func redSquare() -> AgentStore.Image {
        let img = NSImage(size: NSSize(width: 64, height: 64), flipped: false) { r in NSColor.systemRed.setFill(); r.fill(); return true }
        let rep = NSBitmapImageRep(data: img.tiffRepresentation!)!
        return AgentStore.Image(data: rep.representation(using: .png, properties: [:])!.base64EncodedString(), mimeType: "image/png")
    }

    @Test func features() async throws {
        let store = await connected()
        // 모델 목록
        _ = await wait(15) { !(store.models["claude"] ?? []).isEmpty }
        let labels = (store.models["claude"] ?? []).map(\.label)
        print("모델:", labels)
        #expect(labels.contains("Haiku 5.5"))

        // 그림과 함께 새 티켓
        let a = try await store.create(cwd: "/tmp/apis-feat", prompt: "What single color fills this image? Reply with one lowercase word.",
                                       model: "claude-haiku-5-5", modeId: "default", images: [redSquare()])
        let okA = await wait(90) { store.agents[a]?.snapshot.status == "idle" }
        let answer = (store.timelines[a] ?? []).reversed().compactMap { if case .assistantMessage(let m) = $0.item { return m.text } else { return nil } }.first ?? ""
        print("그림 답:", okA, answer)
        #expect(answer.lowercased().contains("red"))

        // 이어서 그림 보내기
        try await store.send(a, text: "And this one? One word.", images: [redSquare()])
        _ = await wait(5) { store.agents[a]?.snapshot.status == "running" }
        _ = await wait(90) { store.agents[a]?.snapshot.status == "idle" }

        // 이름 바꾸기
        try await store.rename(a, to: "그림 색 묻기")
        let renamed = await wait(10) { store.agents[a]?.snapshot.title == "그림 색 묻기" }
        print("이름:", renamed, store.agents[a]?.snapshot.title ?? "-")
        #expect(renamed)

        // 보관과 되살리기
        try await store.archive(a)
        _ = await wait(10) { store.agents[a]?.snapshot.archivedAt != nil }
        try await store.unarchive(a)
        let back = await wait(10) { store.agents[a]?.snapshot.archivedAt == nil }
        print("되살림:", back)
        #expect(back)

        // 워크트리 티켓
        let b = try await store.create(cwd: "/tmp/apis-feat", prompt: "Reply with exactly: wt", model: "claude-haiku-5-5", modeId: "default",
                                       worktreeBranch: "apis/feature-test")
        let cwdB = store.agents[b]?.snapshot.cwd ?? ""
        _ = await wait(90) { store.agents[b]?.snapshot.status == "idle" }
        let branch = store.agents[b]?.project?.checkout["currentBranch"]?.stringValue ?? "-"
        let mainRoot = store.agents[b]?.project?.checkout["mainRepoRoot"]?.stringValue ?? "-"
        print("워크트리:", cwdB, branch, mainRoot, store.agents[b]?.project?.projectName ?? "-")
        #expect(cwdB != "/tmp/apis-feat" && !cwdB.isEmpty)

        // 세션 목록
        let sessions = try await store.recentSessions()
        print("가져올 세션:", sessions.count, sessions.first.map { "\($0.providerLabel) \($0.title.prefix(40)) \($0.cwd)" } ?? "-")

        // 앞부분 불러오기(짧은 티켓은 앞부분이 없다)
        print("앞부분 있음:", store.hasOlder[a] ?? false)

        if ProcessInfo.processInfo.environment["APIS_KEEP"] != "1" {
            for id in [a, b] { _ = try? await store.raw { rid in ["type": "delete_agent_request", "agentId": .string(id), "requestId": .string(rid)] } }
        }
    }
}
