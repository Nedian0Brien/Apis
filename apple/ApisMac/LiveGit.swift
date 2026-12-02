import ApisProtocol
import ApisSync
import Foundation

/// 변경 탭의 브랜치·가져오기·고른 파일 커밋.
/// - 브랜치 목록·바꾸기·pull은 데몬 요청(branch_suggestions, checkout_switch_branch, checkout_pull)으로 한다.
/// - 데몬에 없는 것(새 브랜치 만들기, 고른 파일만 커밋)은 데몬이 이 Mac에 있을 때만 이 Mac의 git으로 한다.
extension PaneData {
    /// 데몬이 이 Mac에서 돈다(같은 파일 시스템): 로컬 git을 써도 된다
    var localGit: Bool {
        guard AppTools.remoteHost == nil else { return false }
        guard let url = UserDefaults.standard.string(forKey: "daemon") else { return true }
        // 직접 준 주소라도 이 Mac(루프백)이면 같은 파일 시스템이다
        let host = URL(string: url)?.host ?? ""
        return ["127.0.0.1", "localhost", "::1"].contains(host)
    }

    func loadBranches() async {
        guard !cwd.isEmpty else { return }
        let cwd = self.cwd
        await readCurrent()
        let r = try? await store.conn.request({ id in BranchSuggestionsRequest(cwd: cwd, limit: 30, requestId: id) }, as: BranchSuggestionsResponse.self)
        // 데몬은 ref 전체(refs/heads/main, refs/remotes/origin/x)를 준다. 고르고 바꿀 때는 짧은 이름을 쓴다
        var seen: Set<String> = []
        branches = (r?.payload.branches ?? []).map { b in
            for p in ["refs/heads/", "refs/remotes/"] where b.hasPrefix(p) { return String(b.dropFirst(p.count)) }
            return b
        }.filter { seen.insert($0).inserted }
    }

    /// 이 Mac의 git으로 지금 브랜치를 읽는다(원격 데몬이면 데몬의 값을 쓴다)
    func readCurrent() async {
        guard localGit, !cwd.isEmpty else { current = nil; return }
        let cwd = self.cwd
        let cur = await Task.detached { Self.git(["branch", "--show-current"], in: cwd) }.value
        current = cur.ok && !cur.out.isEmpty ? cur.out : nil
    }

    func switchBranch(_ branch: String) async {
        await runGit("브랜치 바꾸기") { store, cwd in
            let r = try await store.conn.request({ id in CheckoutSwitchBranchRequest(cwd: cwd, branch: branch, requestId: id) },
                                                 as: CheckoutSwitchBranchResponse.self, timeout: 60)
            return r.payload.error?.message
        }
        await loadBranches(); await loadDiff()
    }

    func pull() async {
        await runGit("가져오기") { store, cwd in
            let r = try await store.conn.request({ id in CheckoutPullRequest(cwd: cwd, requestId: id) }, as: CheckoutPullResponse.self, timeout: 120)
            return r.payload.error?.message
        }
        await loadDiff()
    }

    /// 새 브랜치를 만들어 옮긴다(지금 변경은 그대로 따라온다)
    func newBranch(_ name: String) async {
        let clean = name.trimmingCharacters(in: .whitespaces)
        guard !clean.isEmpty else { return }
        let cwd = self.cwd
        await runGit("새 브랜치") { _, _ in
            let r = Self.git(["switch", "-c", clean], in: cwd)
            return r.ok ? nil : r.out
        }
        await loadBranches()
    }

    /// 커밋: 모두 고른 채면 데몬의 커밋(addAll), 몇 개를 뺐으면 고른 파일만 이 Mac의 git으로
    func commitPicked() async {
        let picked = files.map(\.path).filter { !excluded.contains($0) }
        if excluded.isEmpty || picked.count == files.count { await commit(); return }
        let msg = message.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !msg.isEmpty else { note = "커밋 메시지를 적으세요"; return }
        guard !picked.isEmpty else { note = "커밋할 파일을 고르세요"; return }
        guard localGit else { note = "원격 데몬에서는 고른 파일만 커밋할 수 없다. 모두 고른 뒤 커밋한다"; return }
        let cwd = self.cwd
        await runGit("커밋") { _, _ in
            let add = Self.git(["add", "-A", "--"] + picked, in: cwd)
            guard add.ok else { return add.out }
            let c = Self.git(["commit", "-m", msg, "--"] + picked, in: cwd)
            return c.ok ? nil : c.out
        }
        if note?.contains("실패") != true { message = ""; excluded = [] }
        await loadDiff()
    }

    private func runGit(_ what: String, _ body: @escaping @Sendable (AgentStore, String) async throws -> String?) async {
        busy = what
        note = nil
        defer { busy = nil }
        do {
            if let err = try await body(store, cwd) { note = "\(what) 실패: " + err } else { note = "\(what) 완료" }
        } catch {
            note = "\(what) 실패: " + error.localizedDescription
        }
    }

    nonisolated static func git(_ args: [String], in cwd: String) -> (ok: Bool, out: String) {
        let p = Process()
        p.executableURL = URL(fileURLWithPath: "/usr/bin/git")
        p.arguments = ["-C", cwd] + args
        let pipe = Pipe(); p.standardOutput = pipe; p.standardError = pipe
        do { try p.run() } catch { return (false, error.localizedDescription) }
        p.waitUntilExit()
        let out = String(data: pipe.fileHandleForReading.readDataToEndOfFile(), encoding: .utf8)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        return (p.terminationStatus == 0, out.split(separator: "\n").last.map(String.init) ?? out)
    }
}
