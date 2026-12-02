import AppKit
import ApisProtocol
import ApisConnection
import ApisSync

/// 워크트리 티켓 끝맺기. 같은 레포에서 동시에 연 티켓은 데몬이 만든 워크트리에서 일한다.
/// 일을 마치면 마크가 받침에서 기준 브랜치에 합칠지 묻고(합치기 · PR 만들기 · 나중에), 합치지 않은 채 보관하면 그때 한 번 더 묻는다.
extension LiveLink {
    /// 턴이 끝났거나 그 티켓을 열었을 때: 기준 브랜치보다 앞선 커밋이 있으면 받침에서 묻는다
    func offerMerge(_ agentId: String) {
        guard let a = store.agents[agentId], a.snapshot.status != "running" else { return }
        let cwd = a.snapshot.cwd
        Task { @MainActor [weak self] in
            guard let self, let model = self.model else { return }
            guard let st = try? await self.store.worktreeStatus(cwd), st.ahead > 0, !st.dirty else { return }
            // 턴이 끝나는 순간에는 허가 물음이 막 거둬지는 중일 수 있다: 받침이 빌 때까지 잠깐 기다린다
            for _ in 0..<12 where model.ticketID == agentId && (model.dock.asking != nil || model.dock.working) {
                try? await Task.sleep(for: .milliseconds(500))
            }
            guard model.ticketID == agentId, model.dock.asking == nil, !model.dock.working,
                  self.mergeLater[agentId] != Self.mergeKey(st) else { return }
            model.pendingMerge = (agentId, st)
            let repo = URL(fileURLWithPath: st.mainRepoRoot).lastPathComponent
            model.liveAsk([AskSpec(kind: "merge", question: "\(st.base)에 합칠까요?",
                                   place: "\(repo) · \(st.branch) → \(st.base)", code: "커밋 \(st.ahead)개")])
        }
    }

    static func mergeKey(_ st: AgentStore.WorktreeStatus) -> String { "\(st.branch)#\(st.ahead)" }

    /// 합치기: 기준 브랜치에 합치고, 워크트리를 정리하고(티켓 보관, 폴더 지움), 합쳐진 브랜치를 지운다
    func mergeAndClean(_ st: AgentStore.WorktreeStatus, ticket agentId: String) {
        Task { @MainActor [weak self] in
            guard let self else { return }
            do {
                try await self.store.mergeToBase(st, squash: UserDefaults.standard.string(forKey: "mergeStrategy") == "squash")
            } catch {
                self.model?.liveError("\(st.base)에 합치지 못했다: " + Self.reason(error))
                return
            }
            do {
                try await self.store.archiveWorktree(st.cwd)
                // 데몬의 워크트리 정리는 폴더만 지운다: 티켓도 보관한다
                try? await self.store.archive(agentId)
                if let why = await self.deleteBranch(st) {
                    self.model?.liveError("합치고 워크트리를 정리했지만 브랜치 \(st.branch)를 지우지 못했다: " + why)
                } else {
                    self.model?.liveError("\(st.branch)를 \(st.base)에 합치고 워크트리를 정리했다")
                }
            } catch {
                self.model?.liveError("합쳤지만 워크트리를 정리하지 못했다: " + Self.reason(error))
            }
        }
    }

    /// PR 만들기: 브랜치를 푸시하고 PR을 연다. 워크트리는 PR이 끝날 때까지 둔다
    func openPullRequest(_ st: AgentStore.WorktreeStatus) {
        Task { @MainActor [weak self] in
            guard let self else { return }
            do {
                let push = try await self.store.conn.request({ id in CheckoutPushRequest(cwd: st.cwd, requestId: id) }, as: CheckoutPushResponse.self, timeout: 120)
                if let e = push.payload.error { self.model?.liveError("푸시하지 못했다: " + e.message); return }
                let pr = try await self.store.conn.request({ id in CheckoutPrCreateRequest(cwd: st.cwd, requestId: id) }, as: CheckoutPrCreateResponse.self, timeout: 120)
                if let e = pr.payload.error { self.model?.liveError("PR을 만들지 못했다: " + e.message); return }
                if let s = pr.payload.url, let url = URL(string: s) { NSWorkspace.shared.open(url) }
                self.model?.liveError("PR을 열었다: \(st.branch) → \(st.base)")
            } catch {
                self.model?.liveError("PR을 만들지 못했다: " + Self.reason(error))
            }
        }
    }

    /// 티켓 보관: 워크트리 티켓이면 정리까지 한다. 합치지 않은 것이 있으면 어떻게 할지 묻는다
    func archiveTicket(_ agentId: String) {
        guard let cwd = store.agents[agentId]?.snapshot.cwd else { return }
        Task { @MainActor [weak self] in
            guard let self else { return }
            guard let st = try? await self.store.worktreeStatus(cwd) else { self.finish(agentId); return }
            if st.ahead == 0, !st.dirty {
                do {
                    try await self.store.archiveWorktree(cwd)
                    try? await self.store.archive(agentId)
                    if let why = await self.deleteBranch(st) { self.model?.liveError("브랜치 \(st.branch)를 지우지 못했다: " + why) }
                } catch { self.model?.liveError("워크트리를 정리하지 못했다: " + Self.reason(error)) }
                return
            }
            let what = st.dirty ? "커밋하지 않은 변경이 있습니다." : "\(st.base)에 합치지 않은 커밋이 \(st.ahead)개 있습니다."
            let choice = AppTools.choose("이 티켓의 워크트리를 어떻게 할까요?", what + " 워크트리: \(st.branch)",
                                         buttons: st.dirty ? ["버리고 정리", "워크트리 남기기", "취소"] : ["합치고 정리", "버리고 정리", "워크트리 남기기", "취소"])
            switch choice {
            case "합치고 정리": self.mergeAndClean(st, ticket: agentId)
            case "버리고 정리":
                // 브랜치와 커밋은 남는다(합치지 않은 브랜치는 지우지 않고, 데몬이 커밋을 refs/paseo/kept-commits에 둔다)
                do { try await self.store.archiveWorktree(cwd); try? await self.store.archive(agentId) } catch { self.model?.liveError("워크트리를 정리하지 못했다: " + Self.reason(error)) }
            case "워크트리 남기기": self.finish(agentId)
            default: break
            }
        }
    }

    /// 합쳐진 워크트리 브랜치를 지운다. 워크트리를 막 지운 직후에는 git이 아직 그 브랜치를 쓰는 중으로 볼 수 있어 세 번까지 다시 해 본다.
    /// 지우지 못하면 마지막 이유를 돌려준다.
    func deleteBranch(_ st: AgentStore.WorktreeStatus) async -> String? {
        var why: String?
        for attempt in 0..<3 {
            if attempt > 0 { try? await Task.sleep(for: .seconds(1)) }
            do {
                try await store.deleteMergedBranch(st.branch, in: st.mainRepoRoot, mergedInto: st.base)
                return nil
            } catch { why = Self.reason(error) }
        }
        return why
    }

    static func reason(_ error: Error) -> String {
        if case DaemonConnection.Failure.rpc(_, let message, _) = error { return message }
        return error.localizedDescription
    }
}

extension ZoomModel {
    /// 받침의 「합칠까요?」에 답했다
    func answerMerge(_ label: String) {
        guard let (agentId, st) = pendingMerge else { unask(); return }
        let typed = dock.text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !label.isEmpty || !typed.isEmpty else { return }
        pendingMerge = nil
        withdraw { m in
            m.gulps += 1
            m.dock.asking = nil; m.dock.chosen = []; m.dock.note = ""; m.dock.text = ""
            m.busy(1.5)
            m.askedOne = 0; m.askedAll = 0
            if !m.dock.working { m.dockAsk(DockState.ask) }
        }
        switch label {
        case "합치기": live.mergeAndClean(st, ticket: agentId)
        case "PR 만들기": live.openPullRequest(st)
        case "나중에": live.mergeLater[agentId] = LiveLink.mergeKey(st)
        default: live.send(typed, to: agentId)
        }
    }
}
