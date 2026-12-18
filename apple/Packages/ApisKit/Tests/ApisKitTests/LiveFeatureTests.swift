import AppKit
import ApisProtocol
import Foundation
import Testing
@testable import ApisSync

/// APIS_FEATURES=1: 모델 목록, 이름 바꾸기, 보관·되살리기, 세션 목록, 그림 보내기, 워크트리 티켓, 앞부분 불러오기를 실제 데몬(6780, APIS_DAEMON_URL로 바꿈)에서 본다.
@MainActor
@Suite(.enabled(if: ProcessInfo.processInfo.environment["APIS_FEATURES"] == "1"), .serialized)
struct LiveFeatureTests {
    func wait(_ s: Double, _ cond: () -> Bool) async -> Bool {
        let end = Date().addingTimeInterval(s)
        while Date() < end { if cond() { return true }; try? await Task.sleep(for: .milliseconds(300)) }
        return false
    }

    func connected() async -> AgentStore {
        let store = AgentStore(url: URL(string: ProcessInfo.processInfo.environment["APIS_DAEMON_URL"] ?? "ws://127.0.0.1:6780/ws")!)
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
        _ = await wait(10) { store.agents[a]?.snapshot.status == "running" }
        let okA = await wait(90) { store.agents[a]?.snapshot.status == "idle" }
        _ = await wait(5) { (store.timelines[a] ?? []).contains { if case .assistantMessage = $0.item { return true }; return false } }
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
    /// 터미널·파일·checkout·페어링 요청(생성된 타입)
    @Test func panes() async throws {
        let store = await connected()
        let t = try await store.terminals.create(cwd: "/tmp/apis-feat", rows: 24, cols: 80)
        var got = ""
        let stop = try await store.terminals.subscribe(t.id, rows: 24, cols: 80) { _ in got += "." }
        store.terminals.input(t.id, "echo apis-typed\n")
        store.terminals.resize(t.id, rows: 30, cols: 100)
        try? await Task.sleep(for: .seconds(1.5))
        let lines = await store.terminals.capture(t.id)
        let listed = try await store.terminals.list(cwd: "/tmp/apis-feat")
        print("터미널:", lines.contains { $0.contains("apis-typed") }, listed.contains { $0.id == t.id }, got.count)
        #expect(lines.contains { $0.contains("apis-typed") })
        stop()
        await store.terminals.kill(t.id)

        let dir = try await store.conn.request({ id in FileExplorerRequest(cwd: "/tmp/apis-feat", path: "", mode: "list", requestId: id) }, as: FileExplorerResponse.self)
        let file = try await store.conn.request({ id in FileExplorerRequest(cwd: "/tmp/apis-feat", path: "a.txt", mode: "file", requestId: id) }, as: FileExplorerResponse.self)
        let onDisk = try String(contentsOfFile: "/tmp/apis-feat/a.txt", encoding: .utf8)
        print("파일:", dir.payload.directory?.entries.map(\.name) ?? [], file.payload.file?.content ?? "-")
        #expect(file.payload.file?.content == onDisk)

        // 매번 다른 내용으로 바꿔 diff와 커밋이 생기게 한다
        try "changed \(UUID().uuidString)\n".write(toFile: "/tmp/apis-feat/a.txt", atomically: true, encoding: .utf8)
        let diff = try await store.conn.request({ id in CheckoutDiffGetRequest(cwd: "/tmp/apis-feat", compare: CheckoutDiffGetRequestCompare(mode: "uncommitted"), requestId: id) }, as: CheckoutDiffGetResponse.self)
        print("diff:", diff.payload.files.map { "\($0.path) +\(Int($0.additions)) -\(Int($0.deletions))" })
        #expect(diff.payload.files.count == 1)
        let commit = try await store.conn.request({ id in CheckoutCommitRequest(cwd: "/tmp/apis-feat", message: "typed commit", addAll: true, requestId: id) }, as: CheckoutCommitResponse.self)
        print("커밋:", commit.payload.success, commit.payload.error?.message ?? "-")
        #expect(commit.payload.success)

        let offer = try await store.conn.request({ id in DaemonGetPairingOfferRequest(requestId: id) }, as: DaemonGetPairingOfferResponse.self)
        print("페어링:", offer.payload.relayEnabled, offer.payload.url.prefix(30))
    }
    /// 끝부분만 받아 이어 붙인 타임라인이 처음부터 받은 것과 같다
    @Test func incrementalTimeline() async throws {
        let store = await connected()
        let a = try await store.create(cwd: "/tmp/apis-feat", prompt: "Run these as separate shell commands, one at a time, and say one short sentence between each: `ls`, `cat a.txt`, `echo one`, `echo two`, `echo three`, `date`, `pwd`, `echo done`. Then reply with one short sentence.",
                                       model: "claude-haiku-5-5", modeId: "bypassPermissions")
        _ = await wait(10) { store.agents[a]?.snapshot.status == "running" }
        _ = await wait(120) { store.agents[a]?.snapshot.status == "idle" }
        try? await Task.sleep(for: .seconds(2))
        let built = store.timelines[a] ?? []
        let fresh = await connected()
        fresh.watchTimeline(a)
        _ = await wait(15) { !(fresh.timelines[a] ?? []).isEmpty }
        let full = fresh.timelines[a] ?? []
        print("이어 붙인 것:", built.count, "줄 · 처음부터:", full.count, "줄 · 받기", store.fetchCount, "회, 평균", store.fetchCount > 0 ? store.fetchEntries / store.fetchCount : 0, "줄")
        #expect(built.count == full.count)
        #expect(built.map(\.seqStart) == full.map(\.seqStart))
        #expect(built == full)
        await store.delete(a)
    }
}
