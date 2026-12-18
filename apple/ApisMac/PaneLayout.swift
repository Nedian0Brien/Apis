import SwiftUI

// 오른쪽 칸의 배치: 칸(탭 묶음)을 좌우·상하로 나눈 나무. 종류(작업대, 브라우저, 터미널 …)는 한 벌의 상태라 나무 전체에 하나씩만 열린다.
// 처음에는 세션 정보 하나만 있고, 칸 머리줄의 +로 골라 연다(intent_right-panes).

enum PaneAxis: String, Codable, Sendable {
    /// 좌우로 나란히
    case h
    /// 위아래로
    case v
}

struct PaneGroup: Codable, Equatable, Identifiable, Sendable {
    var id = UUID()
    var tabs: [String] = []
    var current: String?
}

indirect enum PaneNode: Codable, Equatable, Sendable {
    case group(PaneGroup)
    case split(id: UUID, axis: PaneAxis, ratio: Double, a: PaneNode, b: PaneNode)

    static var initial: PaneNode { .group(PaneGroup(tabs: ["info"], current: "info")) }

    var groups: [PaneGroup] {
        switch self {
        case .group(let g): [g]
        case .split(_, _, _, let a, let b): a.groups + b.groups
        }
    }
    var kinds: [String] { groups.flatMap(\.tabs) }
    func group(_ id: UUID) -> PaneGroup? { groups.first { $0.id == id } }
    func group(holding kind: String) -> PaneGroup? { groups.first { $0.tabs.contains(kind) } }

    /// 그 칸을 바꾼다
    func updating(_ id: UUID, _ f: (inout PaneGroup) -> Void) -> PaneNode {
        switch self {
        case .group(var g):
            if g.id == id { f(&g) }
            return .group(g)
        case .split(let sid, let axis, let r, let a, let b):
            return .split(id: sid, axis: axis, ratio: r, a: a.updating(id, f), b: b.updating(id, f))
        }
    }

    /// 그 칸 옆에 새 칸을 둔다(오른쪽 또는 아래)
    func splitting(_ id: UUID, axis: PaneAxis, with new: PaneGroup) -> PaneNode {
        switch self {
        case .group(let g):
            return g.id == id ? .split(id: UUID(), axis: axis, ratio: 0.5, a: .group(g), b: .group(new)) : self
        case .split(let sid, let ax, let r, let a, let b):
            return .split(id: sid, axis: ax, ratio: r, a: a.splitting(id, axis: axis, with: new), b: b.splitting(id, axis: axis, with: new))
        }
    }

    func setting(ratio: Double, of id: UUID) -> PaneNode {
        switch self {
        case .group: return self
        case .split(let sid, let ax, let r, let a, let b):
            return .split(id: sid, axis: ax, ratio: sid == id ? ratio : r, a: a.setting(ratio: ratio, of: id), b: b.setting(ratio: ratio, of: id))
        }
    }

    /// 주어진 칸이 비었으면 걷어 이웃이 자리를 채운다(나눈 뒤 아직 고르지 않은 다른 빈 칸은 남는다). 다 비면 nil.
    func pruned(_ ids: Set<UUID>) -> PaneNode? {
        switch self {
        case .group(let g):
            return g.tabs.isEmpty && ids.contains(g.id) ? nil : self
        case .split(let sid, let ax, let r, let a, let b):
            switch (a.pruned(ids), b.pruned(ids)) {
            case let (x?, y?): return .split(id: sid, axis: ax, ratio: r, a: x, b: y)
            case let (x?, nil): return x
            case let (nil, y?): return y
            default: return nil
            }
        }
    }

    /// 저장값이 쓸 만한지: 아는 종류만, 종류마다 하나만, 칸이 하나 이상
    var valid: Bool {
        let k = kinds
        return !groups.isEmpty && Set(k).count == k.count && k.allSatisfy { PaneNode.known.contains($0) }
            && groups.allSatisfy { g in g.current.map { g.tabs.contains($0) } ?? true }
    }
    static let known = ["info", "bench", "browser", "files", "changes", "term", "chat"]
}

extension ZoomModel {
    /// 오른쪽 칸에 열 수 있는 것: 종류, 이름, 그림, 설명
    static let paneItems: [(kind: String, name: String, icon: String, note: String)] = [
        ("info", "세션 정보", "info", "상태, 에이전트, 작업 폴더, 사용량"),
        ("bench", "작업대", "bench", "마크와 함께 보는 캔버스"),
        ("changes", "변경", "diff", "커밋하지 않은 변경과 커밋·푸시"),
        ("files", "파일", "code", "티켓 폴더의 파일 나무"),
        ("term", "터미널", "term", "티켓 폴더의 셸"),
        ("browser", "브라우저", "web", "띄운 서버나 문서를 옆에"),
        ("chat", "사이드 채팅", "chat", "이 대화를 아는 곁의 마크에게 묻기"),
    ]

    /// 고른 칸(+로 연 것과 예전 `rightTab`이 가리키는 칸)
    var focusedPaneGroup: PaneGroup {
        panes.group(focusedGroup) ?? panes.groups[0]
    }

    /// 예전 한 칸 시절의 「고른 탭」: 읽으면 고른 칸의 탭, 쓰면 그 종류를 연다(`pick`은 고른 칸 옆에 빈 칸을 연다)
    var rightTab: String {
        get { focusedPaneGroup.current ?? "pick" }
        set {
            if newValue == "pick" { splitPane(focusedPaneGroup.id, axis: .h, moving: nil) } else { openPane(newValue) }
        }
    }

    /// 그 종류가 지금 보이는지(어느 칸에서든 고른 탭)
    func paneVisible(_ kind: String) -> Bool {
        rightShown && panes.groups.contains { $0.current == kind }
    }

    /// 연다: 다른 칸에 열려 있으면 그 탭을 이 칸으로 옮긴다. 칸을 주지 않으면 이미 열린 곳에서 고르고, 없으면 고른 칸에 연다.
    func openPane(_ kind: String, in target: UUID? = nil) {
        guard PaneNode.known.contains(kind) else { return }
        rightShown = true
        if target == nil, let g = panes.group(holding: kind) {
            panes = panes.updating(g.id) { $0.current = kind }
            focusedGroup = g.id
            savePanes(); return
        }
        let gid = target ?? focusedPaneGroup.id
        var next = panes
        let from = next.group(holding: kind)
        if let from, from.id != gid {
            next = next.updating(from.id) { g in
                let i = g.tabs.firstIndex(of: kind) ?? 0
                g.tabs.removeAll { $0 == kind }
                if g.current == kind { g.current = g.tabs.isEmpty ? nil : g.tabs[min(i, g.tabs.count - 1)] }
            }
        }
        next = next.updating(gid) { g in
            if !g.tabs.contains(kind) { g.tabs.append(kind) }
            g.current = kind
        }
        panes = from.flatMap { $0.id == gid ? nil : next.pruned([$0.id]) } ?? next
        focusedGroup = gid
        savePanes()
    }

    func selectPane(_ kind: String, in gid: UUID) {
        panes = panes.updating(gid) { $0.current = kind }
        focusedGroup = gid
        savePanes()
    }

    /// 탭을 닫는다. 칸이 비면 칸이 사라지고, 오른쪽 칸 전체가 비면 세션 정보로 돌아간다.
    func closePane(_ kind: String) {
        guard let g = panes.group(holding: kind) else { return }
        panes = panes.updating(g.id) { g in
            let i = g.tabs.firstIndex(of: kind) ?? 0
            g.tabs.removeAll { $0 == kind }
            if g.current == kind { g.current = g.tabs.isEmpty ? nil : g.tabs[min(i, g.tabs.count - 1)] }
        }
        panes = panes.pruned([g.id]) ?? .initial
        if panes.group(focusedGroup) == nil { focusedGroup = panes.groups[0].id }
        savePanes()
    }

    /// 칸을 없앤다(빈 칸이나 「이 칸 닫기」): 탭은 함께 닫힌다
    func closeGroup(_ gid: UUID) {
        panes = panes.updating(gid) { $0.tabs = []; $0.current = nil }
        panes = panes.pruned([gid]) ?? .initial
        if panes.group(focusedGroup) == nil { focusedGroup = panes.groups[0].id }
        savePanes()
    }

    /// 칸을 나눈다: 오른쪽(h) 또는 아래(v)에 새 칸. `moving`을 주면 그 탭을 새 칸으로 옮기고, 없으면 새 칸은 비어 열 것을 고르는 목록이 보인다.
    func splitPane(_ gid: UUID, axis: PaneAxis, moving kind: String?) {
        rightShown = true
        let new = PaneGroup()
        panes = panes.splitting(gid, axis: axis, with: new)
        if let kind { openPane(kind, in: new.id) } else { focusedGroup = new.id; savePanes() }
    }

    func resizePane(_ splitID: UUID, ratio: Double, save: Bool) {
        panes = panes.setting(ratio: ratio, of: splitID)
        if save { savePanes() }
    }

    func savePanes() {
        guard !Self.panesPinned, let data = try? JSONEncoder().encode(panes) else { return }
        UserDefaults.standard.set(data, forKey: "rightLayout")
    }

    /// 확인 인자(`-shotlayout`)로 배치를 줄 때는 사용자의 저장값을 덮지 않는다
    nonisolated(unsafe) static var panesPinned = false

    static func loadPanes() -> PaneNode {
        guard let data = UserDefaults.standard.data(forKey: "rightLayout"),
              let node = try? JSONDecoder().decode(PaneNode.self, from: data), node.valid else { return .initial }
        return node
    }

    /// 확인용 배치 글: 칸은 `,`로, 칸 안의 탭은 `+`로, 나누는 방향은 맨 앞의 `h:`·`v:`. 예) `h:info+changes,term` `v:bench,changes` `info`
    static func panes(spec: String) -> PaneNode {
        var axis = PaneAxis.h
        var rest = Substring(spec)
        if spec.hasPrefix("h:") || spec.hasPrefix("v:") { axis = spec.hasPrefix("v:") ? .v : .h; rest = rest.dropFirst(2) }
        let groups = rest.split(separator: ",", omittingEmptySubsequences: false).map { part -> PaneGroup in
            let tabs = part.split(separator: "+").map(String.init).filter { PaneNode.known.contains($0) }
            return PaneGroup(tabs: tabs, current: tabs.first)
        }
        guard var node = groups.first.map({ PaneNode.group($0) }) else { return .initial }
        for (i, g) in groups.dropFirst().enumerated() {
            // 셋 이상이면 차례로 반씩 나눠 고르게 둔다
            node = .split(id: UUID(), axis: axis, ratio: Double(i + 1) / Double(i + 2), a: node, b: .group(g))
        }
        return node
    }
}
