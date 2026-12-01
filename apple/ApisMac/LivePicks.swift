import Foundation

/// 오른쪽 칸의 탭에서 짚은 것: 다음 요청에 함께 간다(시안의 PANE_PICKS). 작업대에서 짚은 것과 같은 줄에 놓인다.
struct LivePick: Identifiable, Equatable {
    let id = UUID()
    var line: CtxLine
    /// 요청에 붙일 내용
    var content: String
}

extension ZoomModel {
    /// 지금 티켓에서 짚은 것
    var picks: [LivePick] { livePicks[ticketID] ?? [] }

    func pick(_ line: CtxLine, content: String) {
        guard !ticketID.isEmpty else { return }
        var list = livePicks[ticketID] ?? []
        if list.contains(where: { $0.line == line }) { return }
        list.append(LivePick(line: line, content: content))
        livePicks[ticketID] = list
        landings += 1
        busy(0.6)
        if !dock.trayShown { dockAsk(dock.working ? DockState.more : DockState.ask, soft: dock.working) }
    }

    /// 전해질 줄을 눌렀다: 짚은 것을 내려놓는다
    func unpick(at index: Int) {
        guard var list = livePicks[ticketID], index < list.count else { return }
        list.remove(at: index)
        livePicks[ticketID] = list
    }

    /// 보낼 요청에 짚은 것을 붙이고, 붙인 것을 그 턴의 요청 아래 줄로 남긴다.
    func attachPicks(to text: String, turn: Int) -> String {
        let list = picks
        guard !list.isEmpty else { return text }
        livePicks[ticketID] = []
        sentPicks[ticketID, default: [:]][turn] = list.map(\.line)
        var out = text + "\n\n[오른쪽 칸에서 함께 전한 것]"
        for p in list {
            out += "\n- " + p.line.text + (p.line.addr.isEmpty ? "" : " (" + p.line.addr + ")")
            if !p.content.isEmpty { out += "\n```\n" + p.content + "\n```" }
        }
        return out
    }
}
