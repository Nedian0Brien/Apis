import SwiftUI

// 오른쪽 칸의 배치: 칸(탭 묶음)을 좌우·상하로 나눈 나무. 종류(작업대, 브라우저, 터미널 …)는 한 벌의 상태라 나무 전체에 하나씩만 열린다.
// 처음에는 세션 정보 하나만 있고, 칸 머리줄의 +로 골라 연다(intent_right-panes).

enum PaneAxis: String, Codable, Sendable {
    /// 좌우로 나란히
    case h
    /// 위아래로
    case v
}

/// 탭을 놓는 칸의 가장자리: 그쪽으로 나누어 새 칸을 만든다
enum PaneEdge: String, Sendable {
    case left, right, top, bottom
    var axis: PaneAxis { self == .left || self == .right ? .h : .v }
    /// 새 칸이 앞(왼쪽·위)에 서는지
    var before: Bool { self == .left || self == .top }
}

/// 끈 탭이 놓일 자리: 칸의 탭 줄 몇 번째(`into`), 칸의 가장자리(`edge`)
enum PaneDrop: Equatable, Sendable {
    case into(UUID, index: Int)
    case edge(UUID, PaneEdge)
}

/// 끌고 있는 탭: 종류, 처음 칸, 지금 손끝(창 좌표), 놓일 자리
struct PaneDragState: Equatable {
    var kind: String
    var from: UUID
    var point: CGPoint
    var drop: PaneDrop?
    /// 손끝이 대화 창 밖이고 뗄 수 있는 탭이다: 놓으면 새 창이 된다
    var out = false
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

    /// 그 칸 옆에 새 칸을 둔다(오른쪽·아래, `before`면 왼쪽·위)
    func splitting(_ id: UUID, axis: PaneAxis, with new: PaneGroup, before: Bool = false) -> PaneNode {
        switch self {
        case .group(let g):
            guard g.id == id else { return self }
            return .split(id: UUID(), axis: axis, ratio: 0.5, a: .group(before ? new : g), b: .group(before ? g : new))
        case .split(let sid, let ax, let r, let a, let b):
            return .split(id: sid, axis: ax, ratio: r, a: a.splitting(id, axis: axis, with: new, before: before), b: b.splitting(id, axis: axis, with: new, before: before))
        }
    }

    /// 탭을 칸에서 뺀다(고른 탭이면 옆 탭을 고른다)
    func removing(_ kind: String) -> PaneNode {
        guard let g = group(holding: kind) else { return self }
        return updating(g.id) { g in
            let i = g.tabs.firstIndex(of: kind) ?? 0
            g.tabs.removeAll { $0 == kind }
            if g.current == kind { g.current = g.tabs.isEmpty ? nil : g.tabs[min(i, g.tabs.count - 1)] }
        }
    }

    /// 탭을 그 칸의 index 자리에 넣는다(다른 칸에 있으면 옮기고, 비게 된 칸은 걷는다). index는 옮기기 전 탭 줄 기준이다
    func inserting(_ kind: String, into gid: UUID, at index: Int) -> PaneNode {
        guard group(gid) != nil else { return self }
        let from = group(holding: kind)
        var i = index
        if let from, from.id == gid, let old = from.tabs.firstIndex(of: kind), old < i { i -= 1 }
        var next = removing(kind).updating(gid) { g in
            g.tabs.insert(kind, at: min(max(0, i), g.tabs.count))
            g.current = kind
        }
        if let from, from.id != gid { next = next.pruned([from.id]) ?? next }
        return next
    }

    /// 탭을 칸의 가장자리에 놓는다: 그쪽에 새 칸을 만들어 옮긴다. 칸의 하나뿐인 탭을 자기 칸에 놓으면 그대로다
    func dropping(_ kind: String, at gid: UUID, edge: PaneEdge, new: PaneGroup = PaneGroup()) -> PaneNode {
        guard let from = group(holding: kind), group(gid) != nil else { return self }
        if from.id == gid && from.tabs.count == 1 { return self }
        let split = splitting(gid, axis: edge.axis, with: new, before: edge.before)
        return split.inserting(kind, into: new.id, at: 0)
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
        detachedPanes.contains(kind) || rightShown && panes.groups.contains { $0.current == kind }
    }

    /// 탭을 칸에서 떼어 따로 띄운 창으로 옮긴다(화면 자리에). 칸이 비면 정리하고, 오른쪽 칸 전체가 비면 세션 정보로 돌아간다
    func detachPane(_ kind: String, at point: NSPoint) {
        guard PaneWindows.canDetach(self, kind) else { return }
        if let g = panes.group(holding: kind) {
            panes = panes.updating(g.id) { g in
                let i = g.tabs.firstIndex(of: kind) ?? 0
                g.tabs.removeAll { $0 == kind }
                if g.current == kind { g.current = g.tabs.isEmpty ? nil : g.tabs[min(i, g.tabs.count - 1)] }
            }
            panes = panes.pruned([g.id]) ?? .initial
            if panes.group(focusedGroup) == nil { focusedGroup = panes.groups[0].id }
            savePanes()
        }
        if !detachedPanes.contains(kind) { detachedPanes.append(kind) }
        PaneWindows.shared.open(self, kind, at: point)
    }

    /// 연다: 다른 칸에 열려 있으면 그 탭을 이 칸으로 옮긴다. 칸을 주지 않으면 이미 열린 곳에서 고르고, 없으면 고른 칸에 연다.
    func openPane(_ kind: String, in target: UUID? = nil) {
        guard PaneNode.known.contains(kind) else { return }
        rightShown = true
        // 따로 띄운 창에 있으면 창을 닫고 칸으로 가져온다
        if detachedPanes.contains(kind) {
            detachedPanes.removeAll { $0 == kind }
            PaneWindows.shared.close(kind)
        }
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

    /// 끈 탭을 놓는다
    func dropPane(_ kind: String, _ drop: PaneDrop) {
        rightShown = true
        switch drop {
        case .into(let gid, let index):
            panes = panes.inserting(kind, into: gid, at: index)
            focusedGroup = gid
        case .edge(let gid, let edge):
            let new = PaneGroup()
            let next = panes.dropping(kind, at: gid, edge: edge, new: new)
            guard next != panes else { return }
            panes = next
            focusedGroup = new.id
        }
        if panes.group(focusedGroup) == nil { focusedGroup = panes.groups[0].id }
        savePanes()
    }

    /// 손끝 자리(창 좌표)에 놓으면 어디로 가는지: 칸의 탭 줄이면 그 자리, 칸 몸통의 가장자리 1/4이면 그쪽으로 나누기, 가운데면 그 칸으로.
    /// 나눌 수 없을 만큼 좁은 칸의 가장자리는 그 칸으로 읽는다. 아무 일도 없는 자리면 nil
    func paneDrop(at p: CGPoint, kind: String) -> PaneDrop? {
        let from = panes.group(holding: kind)
        for g in panes.groups {
            guard let bar = paneBarRects[g.id], bar.contains(p) else { continue }
            let index = g.tabs.filter { paneTabRects[$0].map { $0.midX < p.x } ?? false }.count
            if from?.id == g.id, let old = g.tabs.firstIndex(of: kind), index == old || index == old + 1 { return nil }
            return .into(g.id, index: index)
        }
        for g in panes.groups {
            guard let body = paneBodyRects[g.id], body.contains(p), body.width > 0, body.height > 0 else { continue }
            let alone = from?.id == g.id && g.tabs.count == 1
            let bar: Double = paneBarRects[g.id].map { Double($0.height) } ?? PaneSize.bar
            let canH = body.width >= PaneSize.minW * 2 + PaneSize.gap
            let canV = body.height + bar >= PaneSize.minH * 2 + PaneSize.gap
            let fx: Double = (p.x - body.minX) / body.width
            let fy: Double = (p.y - body.minY) / body.height
            let all: [(PaneEdge, Double)] = [(.left, fx), (.right, 1 - fx), (.top, fy), (.bottom, 1 - fy)]
            let sides = all.filter { $0.0.axis == .h ? canH : canV }
            if !alone, let near = sides.min(by: { $0.1 < $1.1 }), near.1 < 0.25 { return .edge(g.id, near.0) }
            if from?.id == g.id { return nil }
            return .into(g.id, index: g.tabs.count)
        }
        return nil
    }

    /// 확인용 끌기 장면: `term>1:left`는 터미널 탭을 둘째 칸 몸통의 왼쪽 끝으로 끄는 중, 자리는 left·right·top·bottom·center·bar(탭 줄 맨 앞)·end(탭 줄 끝)
    func shotDrag(_ spec: String) {
        let parts = spec.split(separator: ">")
        guard parts.count == 2, let from = panes.group(holding: String(parts[0])) else { return }
        let kind = String(parts[0])
        // `term>out`: 창 오른쪽 밖으로 끄는 중, `term>window`: 창 밖에 놓았다(새 창)
        if parts[1] == "out" || parts[1] == "window" {
            let p = CGPoint(x: winSize.width + 90, y: winSize.height * 0.4)
            guard let screen = PaneWindows.shared.screenPoint(p) else { return }
            if parts[1] == "window" { detachPane(kind, at: screen); return }
            paneDrag = PaneDragState(kind: kind, from: from.id, point: p, drop: nil, out: true)
            PaneWindows.shared.showGhost(self, kind, at: screen)
            return
        }
        let target = parts[1].split(separator: ":")
        guard target.count == 2, let i = Int(target[0]), panes.groups.indices.contains(i) else { return }
        let g = panes.groups[i]
        guard let body = paneBodyRects[g.id], let bar = paneBarRects[g.id] else { return }
        let p: CGPoint
        switch target[1] {
        case "left": p = CGPoint(x: body.minX + body.width * 0.1, y: body.midY)
        case "right": p = CGPoint(x: body.maxX - body.width * 0.1, y: body.midY)
        case "top": p = CGPoint(x: body.midX, y: body.minY + body.height * 0.1)
        case "bottom": p = CGPoint(x: body.midX, y: body.maxY - body.height * 0.1)
        case "bar": p = CGPoint(x: (g.tabs.first.flatMap { paneTabRects[$0]?.minX } ?? bar.minX) + 4, y: bar.midY + 3)
        case "end": p = CGPoint(x: (g.tabs.last.flatMap { paneTabRects[$0]?.maxX } ?? bar.minX) + 6, y: bar.midY + 3)
        default: p = CGPoint(x: body.midX, y: body.midY)
        }
        paneDrag = PaneDragState(kind: kind, from: from.id, point: p, drop: paneDrop(at: p, kind: kind))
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
