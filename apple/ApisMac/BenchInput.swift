import SwiftUI

// 작업대를 손으로 다루기(design `src/canvas.js`의 pointerdown·move·up, dblclick, keydown, 도구 줄).
// 빈 곳을 끌면 캔버스가 움직이고, 것을 끌면 그것이 움직인다. 도구에 따라 댓글, 화살표, 글, 도형을 더한다.
// 누가 놓았든 지울 수 있고, 지운 것은 되돌릴 수 있다.

extension ZoomModel {
    private func benchNow(_ size: CGSize) -> (BenchState, BenchCam) {
        let s = bench.state(run: benchRun, now: now, size: size)
        return (s, Bench.camera(s, at: now))
    }

    /// 고정한 것의 화면 자리(그리는 쪽과 같은 규칙)
    private func trayRect(_ s: BenchState, _ id: String, cam: BenchCam, size: CGSize) -> CGRect? {
        let pins = s.order.filter { s.items[$0]?.pinned == true }
        guard let i = pins.firstIndex(of: id), let it = s.items[id] else { return nil }
        let k = min(1, max(0.7, cam.s)), sz = it.size
        let x = it.px > 0 ? it.px : size.width - sz.width * k - 16
        let y = it.py > 0 ? it.py : size.height - 74 - (sz.height + 28) * k - Double(i) * 24
        return CGRect(x: x, y: y, width: sz.width * k, height: (sz.height + 28) * k)
    }

    /// 한 점(세계 좌표) 아래의 것: 위 층(댓글, 글) → 가운데(종이, 이름표 포함) → 아래(도형의 테두리와 이름).
    private func hit(_ s: BenchState, _ w: CGPoint) -> BenchItem? {
        let list = s.order.compactMap { s.items[$0] }.filter { !$0.pinned }
        for it in list.reversed() where it.kind == .comment || it.kind == .text { if Bench.box(it).contains(w) { return it } }
        for it in list.reversed() where it.isSheet { if Bench.box(it).insetBy(dx: 0, dy: 0).union(CGRect(x: it.x, y: it.y - 28, width: Bench.sheetW, height: 28)).contains(w) { return it } }
        for it in list.reversed() where it.kind == .shape {
            let b = Bench.box(it)
            let label = CGRect(x: b.maxX - 18 - TextMeasure.width(it.text, size: 12.5, weight: .semibold) - 14, y: b.minY - 11, width: TextMeasure.width(it.text, size: 12.5, weight: .semibold) + 14, height: 22)
            if (b.insetBy(dx: -8, dy: -8).contains(w) && !b.insetBy(dx: 8, dy: 8).contains(w)) || (!it.text.isEmpty && label.contains(w)) { return it }
        }
        return nil
    }
    /// 종이 안에서 누른 줄(코드)이나 요소(웹페이지)
    private func part(_ it: BenchItem, _ w: CGPoint) -> (row: Int?, spot: String?) {
        let local = CGPoint(x: w.x - it.x, y: w.y - it.y)
        if it.kind == .code { for i in it.rows.indices where it.rowRect(i).contains(local) { return (i, nil) } }
        if it.kind == .web { for sp in ["title", "btn"] { if let r = it.spot(sp), r.contains(local) { return (nil, sp) } } }
        return (nil, nil)
    }
    private func newID() -> String { defer { bench.nextUser += 1 }; return "u\(bench.nextUser)" }

    /// 포인터가 올라간 종이(이름표 포함)
    func benchHover(_ p: CGPoint, size: CGSize) {
        let (s, cam) = benchNow(size)
        let w = CGPoint(x: (p.x - cam.x) / cam.s, y: (p.y - cam.y) / cam.s)
        let id = s.order.last { id in
            guard let it = s.items[id], it.isSheet, !it.pinned else { return false }
            return Bench.box(it).union(CGRect(x: it.x, y: it.y - 28, width: Bench.sheetW, height: 28)).contains(w)
        }
        if bench.hoverItem != id { bench.hoverItem = id }
    }

    func benchDown(_ p: CGPoint, size: CGSize) {
        let (s, cam) = benchNow(size)
        bench.downAt = p
        bench.busy(until: now + 3600)
        // 이름표 끝의 고정 단추(24): 고정한 것은 화면 자리에서, 캔버스의 것은 세계 좌표에서 판정한다
        for id in s.order {
            guard let it = s.items[id], it.isSheet else { continue }
            if it.pinned, let r = trayRect(s, id, cam: cam, size: size) {
                let k = min(1, max(0.7, cam.s))
                if CGRect(x: r.minX + (Bench.sheetW - 26) * k, y: r.minY + 2 * k, width: 24 * k, height: 24 * k).contains(p) { benchTogglePin(id, size: size); bench.drag = nil; return }
            } else if !it.pinned {
                let w = CGPoint(x: (p.x - cam.x) / cam.s, y: (p.y - cam.y) / cam.s)
                if CGRect(x: it.x + Bench.sheetW - 26, y: it.y - 26, width: 24, height: 24).contains(w), bench.hoverItem == id || bench.selected == id || bench.tool == "select" {
                    benchTogglePin(id, size: size); bench.drag = nil; return
                }
            }
        }
        if let id = s.order.last(where: { trayRect(s, $0, cam: cam, size: size)?.contains(p) == true }), let r = trayRect(s, id, cam: cam, size: size) {
            bench.selected = id
            bench.drag = .pinned(id: id, dx: p.x - r.minX, dy: p.y - r.minY)
            return
        }
        let w = CGPoint(x: (p.x - cam.x) / cam.s, y: (p.y - cam.y) / cam.s)
        let it = hit(s, w), shown = s.shown
        switch bench.tool {
        case "comment":
            let id = newID()
            if let it, it.made == "mark", it.kind != .comment {
                // 마크가 올린 것 위에서 누르면 그것(코드라면 그 줄, 화면이라면 그 요소)을 가리키는 댓글이 된다
                let pt = part(it, w)
                let x = it.x + it.size.width + 48
                let y = pt.row.map { it.y + it.rowRect($0).minY - 7 } ?? pt.spot.flatMap { it.spot($0) }.map { it.y + $0.minY - 7 } ?? w.y - 17
                let target = it.id
                bench.edit { s in
                    var c = BenchItem(id: id, kind: .comment, x: x, y: Bench.clearSpot(s, x: x, y: y, w: 280, h: 44, self: id), turn: shown, made: "user")
                    c.by = "user"; s.add(c)
                    s.conns.append(BenchConn(a: id, b: target, row: pt.row, spot: pt.row == nil ? pt.spot : nil))
                }
            } else {
                bench.edit { s in s.add(BenchItem(id: id, kind: .comment, x: w.x - 6, y: w.y - 17, turn: shown, made: "user")) }
            }
            bench.selected = id; bench.editing = id; bench.tool = "select"
        case "text":
            let id = newID()
            bench.edit { s in s.add(BenchItem(id: id, kind: .text, x: w.x - 5, y: w.y - 13, turn: shown, made: "user")) }
            bench.selected = id; bench.editing = id; bench.tool = "select"
        case "shape", "oval":
            let id = newID(), form = bench.tool == "oval" ? "oval" : "rect"
            bench.edit { s in var sh = BenchItem(id: id, kind: .shape, x: w.x, y: w.y, turn: shown, made: "user"); sh.form = form; sh.w = 1; sh.h = 1; s.add(sh) }
            bench.drag = .shape(id: id, x0: w.x, y0: w.y)
        case "link":
            if let it { bench.drag = .link(from: it.id, to: w) }
        default:
            if let it {
                bench.selected = it.id
                bench.drag = .move(id: it.id, dx: w.x - it.x, dy: w.y - it.y)
            } else {
                bench.selected = nil
                bench.drag = .pan(x0: p.x, y0: p.y, cam: cam)
            }
        }
    }

    func benchMoved(_ p: CGPoint, size: CGSize) {
        guard let drag = bench.drag else { return }
        let (s, cam) = benchNow(size)
        let w = CGPoint(x: (p.x - cam.x) / cam.s, y: (p.y - cam.y) / cam.s)
        switch drag {
        case .pan(let x0, let y0, let c0):
            bench.setCam(BenchCam(x: c0.x + p.x - x0, y: c0.y + p.y - y0, s: c0.s), at: now, animated: false)
        case .move(let id, let dx, let dy):
            bench.dragPos = (id, w.x - dx, w.y - dy, 0, 0)
        case .pinned(let id, let dx, let dy):
            bench.dragPos = (id, p.x - dx, p.y - dy, 0, 0)
        case .shape(let id, let x0, let y0):
            bench.dragPos = (id, min(x0, w.x), min(y0, w.y), max(1, abs(w.x - x0)), max(1, abs(w.y - y0)))
        case .link(let from, _):
            guard let a = s.items[from] else { return }
            let b = Bench.box(a)
            bench.draftLink = (CGPoint(x: b.midX, y: b.minY + min(b.height, 36) / 2), w)
            bench.drag = .link(from: from, to: w)
        }
    }

    func benchUp(_ p: CGPoint, size: CGSize) {
        defer { bench.drag = nil; bench.downAt = nil; bench.dragPos = nil; bench.draftLink = nil; bench.busy(until: now + 0.6, reset: true) }
        guard let drag = bench.drag else { return }
        let (s, cam) = benchNow(size)
        switch drag {
        case .move(let id, _, _), .pinned(let id, _, _):
            guard let d = bench.dragPos, d.id == id else { return }
            let pinned = s.items[id]?.pinned == true
            bench.edit { s in if pinned { s.items[id]?.px = d.x; s.items[id]?.py = d.y } else { s.items[id]?.x = d.x; s.items[id]?.y = d.y } }
        case .shape(let id, _, _):
            let d = bench.dragPos
            let small = d == nil || d!.w < 16 || d!.h < 16
            bench.edit { s in
                if let d, !small { s.items[id]?.x = d.x; s.items[id]?.y = d.y; s.items[id]?.w = d.w; s.items[id]?.h = d.h }
                else { s.items[id]?.w = 240; s.items[id]?.h = 150 }
            }
            bench.selected = id; bench.tool = "select"
        case .link(let from, _):
            let w = CGPoint(x: (p.x - cam.x) / cam.s, y: (p.y - cam.y) / cam.s)
            if let to = hit(s, w), to.id != from, !to.pinned {
                let pt = part(to, w), target = to.id
                bench.edit { s in s.conns.append(BenchConn(a: from, b: target, row: pt.row, spot: pt.row == nil ? pt.spot : nil)) }
            }
            bench.tool = "select"
        case .pan: break
        }
    }

    /// 두 번 누르면 글을 고친다(댓글, 글, 도형의 이름)
    func benchDouble(_ p: CGPoint, size: CGSize) {
        let (s, cam) = benchNow(size)
        let w = CGPoint(x: (p.x - cam.x) / cam.s, y: (p.y - cam.y) / cam.s)
        if let it = hit(s, w), it.kind == .comment || it.kind == .text || it.kind == .shape { bench.editing = it.id }
    }

    /// 고친 글을 놓는다. 비었으면(도형 말고) 지운다(되돌릴 목록에 남기지 않는다).
    func benchCommit(_ id: String, _ text: String) {
        guard bench.editing == id else { return }
        bench.editing = nil
        let t = text.trimmingCharacters(in: .whitespacesAndNewlines)
        bench.edit { s in
            guard let it = s.items[id] else { return }
            if t.isEmpty && it.kind != .shape { s.items[id] = nil; s.order.removeAll { $0 == id }; s.conns.removeAll { $0.a == id || $0.b == id } }
            else { s.items[id]?.text = t }
        }
    }

    func benchRemove(_ id: String) {
        bench.edit(true) { s in s.items[id] = nil; s.order.removeAll { $0 == id }; s.conns.removeAll { $0.a == id || $0.b == id } }
        if bench.selected == id { bench.selected = nil }
    }

    /// 고정: 캔버스에서 떠올라 화면에 붙는다. 풀면 캔버스의 제자리로 내려간다.
    func benchTogglePin(_ id: String, size: CGSize) {
        bench.edit { s in
            guard s.items[id] != nil else { return }
            s.items[id]!.pinned.toggle(); s.items[id]!.px = 0; s.items[id]!.py = 0
        }
    }

    /// 턴을 고르면 화면이 그 턴의 자리로 옮겨 간다.
    func benchShow(_ index: Int, size pane: CGSize) {
        let (s, cam) = benchNow(pane)
        guard index >= 0, index < s.turns else { return }
        bench.shownOverride = index; bench.shownAt = now
        bench.setCam(Bench.look(Bench.frameBox(s, index), in: pane, floor: 0.85), at: now, animated: true, from: cam)
    }
    func benchZoom(_ f: Double, size: CGSize) {
        let (_, cam) = benchNow(size)
        let px = size.width / 2, py = size.height / 2, ns = min(2, max(0.2, cam.s * f))
        bench.setCam(BenchCam(x: px - (px - cam.x) * (ns / cam.s), y: py - (py - cam.y) * (ns / cam.s), s: ns), at: now, animated: false)
    }
    func benchFit(size: CGSize) {
        let (s, cam) = benchNow(size)
        bench.setCam(Bench.fitAll(s, in: size), at: now, animated: true, from: cam)
    }

    /// 글자가 아니라 자판의 자리로 본다: 한글 입력 상태에서도 같은 키가 듣는다(ㅍ=V, ㅊ=C, ㅣ=L, ㅅ=T, ㄱ=R, ㅐ=O).
    func benchKey(_ press: KeyPress) -> Bool {
        if bench.editing != nil { return false }
        if press.modifiers.contains(.command), press.characters.lowercased() == "z" || press.characters == "ㅋ" { bench.undo(); return true }
        if !press.modifiers.isDisjoint(with: [.command, .control, .option]) { return false }
        let keys: [String: String] = ["v": "select", "ㅍ": "select", "c": "comment", "ㅊ": "comment", "l": "link", "ㅣ": "link", "t": "text", "ㅅ": "text", "r": "shape", "ㄱ": "shape", "o": "oval", "ㅐ": "oval"]
        if let t = keys[press.characters.lowercased()] { bench.tool = t; return true }
        if press.key == .escape { bench.tool = "select"; bench.selected = nil; return true }
        if press.key == .delete || press.key == .deleteForward, let id = bench.selected { benchRemove(id); return true }
        return false
    }
}

extension ZoomModel {
    /// 대화 줄 끝의 전해질 줄을 눌렀다: 그림을 누르면 빼거나 다시 넣고(늘 전해지는 것은 그대로), 글을 누르면 그 표시가 있는 턴으로 가서 고른다.
    func benchPendingTap(_ index: Int, onIcon: Bool, size: CGSize) {
        guard let pane = benchRect(size) else { return }
        let s = bench.state(run: benchRun, now: now, size: pane.size)
        let list = Bench.pending(s)
        guard list.indices.contains(index) else { return }
        let p = list[index]
        if onIcon {
            guard !p.line.fixed else { return }
            if let c = p.conn { bench.edit { s in if s.conns.indices.contains(c) { s.conns[c].skip.toggle() } } }
            else { let id = p.id; bench.edit { s in s.items[id]?.skip.toggle() } }
        } else if let it = s.items[p.id] {
            if !it.pinned { benchShow(it.turn, size: pane.size) }
            bench.selected = it.id
        }
    }
}
