import AppKit
import Foundation

/// 실제 데몬에 붙었을 때(LiveLink)의 받침·칸반 동작. 화면의 움직임(받침이 나오고 감기기, 카드가 미끄러지기)은 예시 때와 같다.
extension ZoomModel {
    var isLive: Bool { live != nil }

    /// 칸반과 사이드바의 줄을 데몬의 상태로 바꾼다. 상태가 바뀐 카드는 새 열로 미끄러지고 그 마크가 한 번 몸짓한다.
    func liveBoard(_ rows: [TicketRow]) {
        let before = Dictionary(boardTickets.map { ($0.name, $0.state) }, uniquingKeysWith: { a, _ in a })
        let changed = rows.contains { before[$0.name] != nil && before[$0.name] != $0.state }
        if changed {
            let layout = KanbanLayout(tickets: boardTickets, size: boardSize)
            for c in layout.cards { boardMoves[c.ticket.name] = (c.rect, now) }
            boardBusyUntil = max(boardBusyUntil, now + 0.6)
            for r in rows where before[r.name] != nil && before[r.name] != r.state { boardHops[r.name, default: 0] += 1 }
            let until = boardBusyUntil
            Task { [weak self] in
                try? await Task.sleep(for: .seconds(0.65))
                if self?.boardBusyUntil == until { self?.boardBusyUntil = 0 }
            }
        }
        for r in rows where before[r.name] == nil && !before.isEmpty { boardBorn[r.name] = now }
        boardTickets = rows
    }

    /// 프로젝트 줄의 순서: 칸반과 사이드바가 같이 쓴다.
    var projects: [String] {
        guard isLive else { return Tickets.projects }
        var out: [String] = []
        for t in boardTickets where !t.project.isEmpty && !out.contains(t.project) { out.append(t.project) }
        return out
    }

    /// 마크가 묻는다(허가 요청, 결정 요청). 물음이 여럿이면 차례로 받침에 오른다.
    func liveAsk(_ specs: [AskSpec]) {
        asks = []
        askedOne = 0
        askedAll = 0
        askThen = nil
        askFor(specs) { _ in }
    }

    func liveClearAsk() {
        asks = []; askedOne = 0; askedAll = 0; askThen = nil
        dock.asking = nil; dock.chosen = []; dock.note = ""
        if dock.working { dock.trayShown = false; dock.question = "" }
        busy(0.6)
    }

    /// 데몬이 일을 시작하거나 끝냈다.
    func liveWorking(_ running: Bool, finished: Bool) {
        dock.working = running
        if running {
            if dock.asking == nil {
                if dock.trayShown, dock.text.isEmpty { dock.question = DockState.more; dock.soft = true }
            }
            busy(0.4)
            return
        }
        busy(2.2)
        if finished {
            landings += 1
            doneUntil = now + 1.5
            // 받침 위에 쌓인 것이 있으면 위에서부터 하나가 마크에게 가서 다음 턴이 된다
            if let next = dock.queue.first(where: { $0.goneAt == nil }) {
                let id = ticketID
                liveHand(next.id) { m in m.live?.send(next.text, to: id) }
                return
            }
        }
        if dock.asking == nil {
            if !dock.trayShown { dockAsk(DockState.ask) } else { dock.question = DockState.ask; dock.soft = false }
        }
    }

    private func liveHand(_ id: Int, _ then: @escaping @MainActor (ZoomModel) -> Void) {
        guard let k = dock.queue.firstIndex(where: { $0.id == id }) else { return }
        dock.queue[k].goneAt = now
        busy(0.4)
        Task { [weak self] in
            try? await Task.sleep(for: .seconds(0.26))
            guard let self else { return }
            self.dock.queue.removeAll { $0.id == id }
            self.gulps += 1
            then(self)
        }
    }

    /// 받침 위의 꼬리표: 모델, 프로바이더, 권한
    func liveCaption(model: String?, provider: String, mode: String?) {
        let name = model.map(Self.modelLabel) ?? dock.model
        let prov = provider == "codex" ? "Codex" : provider == "claude" ? "Claude Code" : provider
        let rest = " · " + prov + (mode.map { " · " + Self.modeLabel($0) } ?? "")
        if dock.model != name { dock.model = name }
        if dock.captionRest != rest { dock.captionRest = rest }
    }

    static func modelLabel(_ id: String) -> String {
        // claude-opus-5-5 → Opus 5.5, claude-fable-5-2 → Fable 5.2, gpt-5.5-codex → gpt-5.5-codex
        let parts = id.split(separator: "-")
        if parts.first == "claude", parts.count >= 3 {
            let family = parts[1].prefix(1).uppercased() + parts[1].dropFirst()
            let version = parts.dropFirst(2).filter { $0.allSatisfy(\.isNumber) && $0.count <= 2 }.joined(separator: ".")
            return version.isEmpty ? family : "\(family) \(version)"
        }
        return id
    }

    static func modeLabel(_ id: String) -> String {
        switch id {
        case "default": "고칠 때 물음"
        case "acceptEdits": "고칠 때 묻지 않음"
        case "bypassPermissions", "full-access": "묻지 않음"
        case "plan": "계획만"
        default: id
        }
    }

    func liveError(_ message: String) {
        liveMessage = message
        Task { [weak self] in
            try? await Task.sleep(for: .seconds(6))
            if self?.liveMessage == message { self?.liveMessage = nil }
        }
    }

    /// 판 아래에서 만든 새 티켓에 들어간다.
    func liveCreated(_ id: String) {
        live?.open(id)
        if tickets.contains(where: { $0.id == id }) {
            boardSpark = (ticket(id)?.title ?? "", now)
        }
    }

    func ticket(_ id: String) -> Ticket? { tickets.first { $0.id == id } }

    /// 새 티켓(⌘N): 칸반으로 가서 판 아래의 받침을 꺼낸다.
    func newTicket() {
        snap(to: 0)
        boardDock.question = "무엇을 할까요?"
        boardDock.drawAt = now
        focusTick += 1
    }

    /// 프로젝트 추가: 폴더를 고르면 판 아래에서 시키는 새 티켓이 그 폴더에서 일한다.
    func addProject() {
        guard let live else { return }
        let panel = NSOpenPanel()
        panel.canChooseDirectories = true
        panel.canChooseFiles = false
        panel.allowsMultipleSelection = false
        panel.prompt = "이 폴더에서 일하기"
        panel.message = "새 티켓이 일할 프로젝트 폴더를 고르세요"
        guard panel.runModal() == .OK, let url = panel.url else { return }
        live.addProject(url.path)
        newTicket()
    }

    /// 사이드바의 「이 Mac」 옆: 데몬과의 연결
    var connectionLabel: String {
        guard let live else { return "연결됨" }
        switch live.store.connection {
        case .connected: return "연결됨"
        case .connecting, .idle: return "연결 중"
        case .disconnected: return "끊김"
        }
    }

    /// 커진 마크의 모델 면: 실제 데몬에서는 데몬의 Claude 모델 목록에 있는 것만
    var modelChoices: [String] {
        let provider = setting("provider")
        if isLive, provider == "Claude Code" {
            // 데몬 목록에서 계열(Opus, Sonnet 등)마다 맨 앞(최신)의 것만. 지금 고른 것이 빠지면 함께 둔다
            if let list = live?.store.models["claude"], !list.isEmpty {
                var seen: Set<String> = []
                var out = list.filter { seen.insert(String($0.label.split(separator: " ").first ?? "")).inserted }.map(\.label)
                if let cur = settings["model"], !out.contains(cur), list.contains(where: { $0.label == cur }) { out.append(cur) }
                return out
            }
            return ["Opus 5.5", "Sonnet 5.5", "Haiku 5.5"]
        }
        return MarkRole.models[provider] ?? []
    }

    /// 지금 티켓의 마지막 답을 클립보드에
    func copyLastAnswer() {
        guard let t = ticket.turns.last(where: { $0.answer != nil }), let a = t.answer else { liveError("복사할 답이 없다"); return }
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(a, forType: .string)
    }

    /// 지금 티켓의 대화 전체(요청, 도구, 답)를 마크다운으로 클립보드에
    func copyTranscript() {
        var out = "# " + ticket.title + "\n"
        for t in ticket.turns {
            out += "\n## 요청\n\n" + t.request + "\n"
            for step in t.steps {
                switch step {
                case .say(_, let text): out += "\n" + text + "\n"
                case .user(_, let text): out += "\n> " + text + "\n"
                case .tool(let s): out += "\n- " + s.name + " `" + s.target + "`" + (s.brief.isEmpty ? "" : " — " + s.brief) + "\n"
                }
            }
        }
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(out, forType: .string)
    }

    /// 제목 줄의 브랜치
    var branchName: String? {
        if let live { return live.branch(ticketID) }
        #if APIS_DEMO
        if ticketID == "summary-api" { return "fix/empty-summary" }
        return TicketChats.chat(currentName)?.branch
        #else
        return nil
        #endif
    }
}
