import ApisConnection
import ApisProtocol
import Foundation

/// 워크트리 티켓 끝맺기: 상태 보기, 기준 브랜치에 합치기, 워크트리 정리, 합쳐진 브랜치 지우기.
extension AgentStore {
    /// 데몬이 만든 워크트리의 상태. 데몬의 워크트리가 아니거나 git이 아니면 nil.
    public struct WorktreeStatus: Sendable, Equatable {
        public let cwd: String
        public let branch: String
        public let base: String
        /// 기준 브랜치보다 앞선 커밋 수와 커밋하지 않은 변경
        public let ahead: Int
        public let dirty: Bool
        public let mainRepoRoot: String
    }

    /// fresh: 데몬이 git 상태를 다시 읽게 한 뒤 본다(방금 한 커밋이 아직 반영되지 않았을 수 있다)
    public func worktreeStatus(_ cwd: String, fresh: Bool = true) async throws -> WorktreeStatus? {
        if fresh { _ = try? await conn.request({ id in CheckoutRefreshRequest(cwd: cwd, requestId: id) }, as: CheckoutRefreshResponse.self, timeout: 30) }
        let r = try await conn.request({ id in CheckoutStatusRequest(cwd: cwd, requestId: id) }, as: CheckoutStatusResponse.self, timeout: 30)
        let p = r.payload
        guard p["isPaseoOwnedWorktree"]?.boolValue == true, let branch = p["currentBranch"]?.stringValue,
              let base = p["baseRef"]?.stringValue, let main = p["mainRepoRoot"]?.stringValue else { return nil }
        let ahead = Int(p["aheadBehind"]?["ahead"]?.numberValue ?? 0)
        return WorktreeStatus(cwd: cwd, branch: branch, base: base.hasPrefix("origin/") ? String(base.dropFirst(7)) : base,
                              ahead: ahead, dirty: p["isDirty"]?.boolValue ?? false, mainRepoRoot: main)
    }

    /// 워크트리의 브랜치를 기준 브랜치에 합친다. 실패하면 그 까닭을 던진다(충돌 등).
    public func mergeToBase(_ status: WorktreeStatus, squash: Bool = false) async throws {
        let r = try await conn.request({ id in CheckoutMergeRequest(cwd: status.cwd, baseRef: status.base, strategy: squash ? "squash" : "merge", requireCleanTarget: true, requestId: id) },
                                       as: CheckoutMergeResponse.self, timeout: 120)
        if !r.payload.success { throw DaemonConnection.Failure.rpc(type: "checkout_merge_request", message: r.payload.error?.message ?? "합치지 못했다", code: nil) }
    }

    /// 워크트리를 정리한다: 그 워크트리의 티켓을 보관하고 폴더를 지운다(커밋은 데몬이 refs/paseo/kept-commits에 남긴다).
    public func archiveWorktree(_ path: String) async throws {
        let r = try await conn.request({ id in PaseoWorktreeArchiveRequest(worktreePath: path, scope: "worktree", requestId: id) },
                                       as: PaseoWorktreeArchiveResponse.self, timeout: 120)
        if !r.payload.success { throw DaemonConnection.Failure.rpc(type: "paseo_worktree_archive_request", message: r.payload.error?.message ?? "워크트리를 정리하지 못했다", code: nil) }
        await loadAgents()
    }

    /// 이미 합쳐진 브랜치를 지운다(합치지 않은 브랜치는 데몬이 거절한다).
    public func deleteMergedBranch(_ branch: String, in repo: String, mergedInto base: String) async throws {
        let r = try await conn.request({ id in CheckoutDeleteBranchRequest(cwd: repo, branch: branch, mergedInto: base, requestId: id) },
                                       as: CheckoutDeleteBranchResponse.self, timeout: 30)
        if !r.payload.success { throw DaemonConnection.Failure.rpc(type: "checkout.delete_branch.request", message: r.payload.error?.message ?? "브랜치를 지우지 못했다", code: nil) }
    }
}
