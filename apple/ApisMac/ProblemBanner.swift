import AppKit
import ApisSync
import SwiftUI

/// 일을 막는 문제 하나: 무엇이 안 되는지와 할 수 있는 일.
/// 데몬이 뜨지 않음 · 연결이 끊김 · SSH 터널이 닫힘 · 고른 에이전트 CLI가 없음(또는 로그인 만료) · 지금 티켓의 오류 순으로 하나만 보인다.
struct Problem: Equatable {
    enum Action: Equatable {
        case restartDaemon, openLog, retryProviders, openURL(String), chooseHost, dismissTicket(String)
    }

    let key: String
    let title: String
    let detail: String?
    let actions: [(String, Action)]

    /// 공급자가 설치 안내 주소를 주지 않을 때(공식 안내 페이지)
    static func installURL(_ provider: String) -> String {
        switch provider {
        case "codex": "https://github.com/openai/codex"
        case "opencode": "https://opencode.ai"
        default: "https://claude.com/product/claude-code"
        }
    }

    static func == (a: Problem, b: Problem) -> Bool {
        a.key == b.key && a.title == b.title && a.detail == b.detail && a.actions.map(\.0) == b.actions.map(\.0)
    }
}

extension ZoomModel {
    /// 지금 보일 문제(없으면 nil). 첫 실행 안내 중에는 보이지 않는다.
    var problem: Problem? {
        guard guide == nil else { return nil }
        let store = live.store
        let host = DaemonHost.shared
        if AppTools.remoteHost == nil, case .failed(let why) = host.status {
            return Problem(key: "daemon", title: "데몬을 띄우지 못했다", detail: why,
                           actions: [("데몬 다시 시작", .restartDaemon), ("로그 보기", .openLog)])
        }
        if let err = AppHealth.shared.tunnelError {
            return Problem(key: "tunnel", title: "원격 데몬에 붙지 못했다", detail: err,
                           actions: [("다른 곳에 연결", .chooseHost)])
        }
        if store.connectionLost {
            var reason = ""
            if case .disconnected(let r) = store.connection { reason = r }
            let remote = AppTools.remoteHost
            return Problem(key: "conn", title: remote == nil ? "데몬과 연결이 끊겼다" : "\(remote!)의 데몬과 연결이 끊겼다",
                           detail: reason.isEmpty ? "다시 붙는 중이다" : reason + " · 다시 붙는 중이다",
                           actions: remote != nil ? [("다른 곳에 연결", .chooseHost)]
                               : UserDefaults.standard.string(forKey: "daemon") != nil ? [] : [("데몬 다시 시작", .restartDaemon), ("로그 보기", .openLog)])
        }
        let id = ["Codex": "codex", "OpenCode": "opencode"][setting("provider")] ?? "claude"
        if let p = store.providers[id], p.status == "unavailable" || p.status == "error" {
            let name = setting("provider").isEmpty ? p.label : setting("provider")
            let missing = p.status == "unavailable"
            var actions: [(String, Problem.Action)] = [("다시 확인", .retryProviders)]
            if missing { actions.insert(("설치 안내", .openURL(p.docsUrl ?? Problem.installURL(id))), at: 0) }
            return Problem(key: "provider-\(id)", title: missing ? "\(name)를 이 Mac에서 찾지 못했다" : "\(name)를 쓸 수 없다",
                           detail: p.error.map(Self.shortReason) ?? (missing ? "설치한 뒤 다시 확인한다" : nil), actions: actions)
        }
        if let t = store.agents[ticketID], t.snapshot.status == "error", let err = t.snapshot.lastError, dismissedProblem != "ticket-\(ticketID)-\(err.hashValue)" {
            let login = Self.looksLikeAuth(err)
            return Problem(key: "ticket-\(ticketID)-\(err.hashValue)", title: login ? "에이전트의 로그인이 풀렸다" : "이 티켓이 오류로 멈췄다",
                           detail: Self.shortReason(err) + (login ? " · 터미널에서 다시 로그인한 뒤 이어서 시킨다" : ""),
                           actions: [("닫기", .dismissTicket("ticket-\(ticketID)-\(err.hashValue)"))])
        }
        return nil
    }

    func perform(_ action: Problem.Action) {
        switch action {
        case .restartDaemon: Task { await DaemonHost.shared.restart() }
        case .openLog: DaemonHost.shared.openLog()
        case .retryProviders: Task { await live.store.loadProviders() }
        case .openURL(let s): if let url = URL(string: s) { NSWorkspace.shared.open(url) }
        case .chooseHost: AppTools.chooseHost()
        case .dismissTicket(let key): dismissedProblem = key
        }
    }

    static func looksLikeAuth(_ text: String) -> Bool {
        let t = text.lowercased()
        return ["401", "unauthorized", "authentication", "not logged in", "login", "oauth", "token expired", "invalid api key", "/login"].contains { t.contains($0) }
    }

    /// 긴 오류에서 첫 줄만(스택은 뺀다)
    static func shortReason(_ text: String) -> String {
        let line = text.split(whereSeparator: \.isNewline).first.map(String.init) ?? text
        return line.count > 180 ? String(line.prefix(180)) + "…" : line
    }
}

/// 제목 줄 아래에 붙는 얇은 띠. 무엇이 안 되는지 한 줄, 할 수 있는 일은 오른쪽 글 단추.
struct ProblemBanner: View {
    let problem: Problem
    let model: ZoomModel
    @State private var pressed: String?

    var body: some View {
        let busy = DaemonHost.shared.restarting
        HStack(spacing: 8) {
            Circle().fill(Tok.minus).frame(width: 6, height: 6)
            Text(problem.title).font(.system(size: 12, weight: .medium)).foregroundStyle(Tok.fg).lineLimit(1).layoutPriority(1)
            if let d = problem.detail {
                Text(d).font(.system(size: 11.5)).foregroundStyle(Tok.muted).lineLimit(1).truncationMode(.tail)
            }
            Spacer(minLength: 6)
            ForEach(problem.actions, id: \.0) { label, action in
                Button {
                    model.perform(action)
                } label: {
                    HStack(spacing: 4) {
                        if busy, action == .restartDaemon { ProgressView().controlSize(.mini) }
                        Text(label).font(.system(size: 11.5, weight: .medium))
                    }
                    .foregroundStyle(Tok.fg)
                    .padding(.horizontal, 8).frame(height: 20)
                    .background(Tok.panel, in: RoundedRectangle(cornerRadius: 6))
                    .overlay(RoundedRectangle(cornerRadius: 6).strokeBorder(Tok.line, lineWidth: 1))
                }
                .buttonStyle(.plain)
                .disabled(busy && action == .restartDaemon)
                .fixedSize()
            }
        }
        .padding(.leading, 11).padding(.trailing, 4).frame(height: 28)
        .background(Tok.delBg, in: RoundedRectangle(cornerRadius: 8))
        .background(Tok.panel, in: RoundedRectangle(cornerRadius: 8))
        .overlay(RoundedRectangle(cornerRadius: 8).strokeBorder(Tok.line, lineWidth: 1))
        .frame(maxWidth: 560)
    }
}
