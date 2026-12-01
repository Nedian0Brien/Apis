import SwiftUI

// 작업대: 끝없는 캔버스. 기준: design `src/canvas.js`, `src/canvas.css`, `src/canvas_hand.css`, `src/layout_bench.js`.
// 세계 좌표 위에 마크가 올린 것(코드, 웹페이지, 터미널)과 사람이 더한 것(댓글, 화살표, 글, 도형)이 놓인다.
// 누가 놓았는지는 권한이 아니라 표시다. 사람의 손은 고리와 펜 색, 마크의 손은 찬 점과 금속 색이다.
// 턴마다 자리가 오른쪽으로 하나씩 생기고(860), 그 턴에 올라온 것은 위에서 아래로 쌓인다. 고정한 것은 캔버스에서 떠올라 화면에 붙는다.
//
// 상태는 시각의 함수다: 처음 놓인 것(seed) 위에 새 턴의 걸음을 그 시각까지 밟고(`BenchRun`), 사람이 다룬 것(`edits`)을 얹는다.
// 그래서 재생과 멈춰 찍은 그림이 같고, 재생 중에도 사람이 캔버스를 다룰 수 있다.

enum BenchKind: String { case code, term, web, comment, text, shape }

/// 코드 종이의 한 줄: 표시(공백, +, -, w: 바뀌는 낱말이 든 단추 줄), 줄 번호, 글. w 줄의 낱말은 old(지움), new(새 낱말)로 바뀐다.
struct CodeRow: Equatable {
    var sg: String
    var ln: Int
    var text: String
    var word = ""
    var wordState = ""
}

struct BenchItem: Identifiable, Equatable {
    let id: String
    var kind: BenchKind
    var x: Double
    var y: Double
    var turn: Int
    var made = "mark"
    var name = ""
    var dir = ""
    var meta = ""
    var addr = ""
    var sent: Int?
    var skip = false
    var pinned = false
    var px = 0.0, py = 0.0, pk = 1.0
    // 종이
    var rows: [CodeRow] = []
    var command = ""
    var termLines: [(String, String)] = []
    var label = ""
    var btnGood = false
    // 댓글·글·도형
    var text = ""
    var by = "user"
    var replies: [Reply] = []
    var form = "rect"
    var w = 0.0, h = 0.0
    var chk = false
    /// 막 올라온 때(종이가 내려앉는 움직임)
    var bornAt: Double?
    /// 마크가 보고 있는 곳: "sheet", "title", "btn", "row2" 등
    var seen: Set<String> = []
    var seenGood = false

    struct Reply: Equatable { var by: String; var text: String }

    static func == (a: BenchItem, b: BenchItem) -> Bool { a.id == b.id && a.x == b.x && a.y == b.y && a.text == b.text && a.pinned == b.pinned && a.seen == b.seen && a.rows == b.rows && a.replies == b.replies && a.w == b.w && a.h == b.h && a.chk == b.chk && a.label == b.label }

    var isSheet: Bool { kind == .code || kind == .term || kind == .web }

    /// 놓인 것의 크기(종이는 이름표 28을 뺀 몸통).
    @MainActor var size: CGSize {
        switch kind {
        case .code: return CGSize(width: Bench.sheetW, height: 16 + Double(rows.count) * 22 + 2)
        case .term: return CGSize(width: Bench.sheetW, height: 20 + Double(termLines.count + 1) * 22 + 2)
        case .web: return CGSize(width: Bench.sheetW, height: 246)
        case .comment: return CommentMetrics(item: self).size
        case .text:
            let t = (chk ? "✓ " : "") + (text.isEmpty ? "글" : text)
            return CGSize(width: max(20, min(320, TextMeasure.width(t, size: 15, weight: .semibold) + 10)), height: 26)
        case .shape: return CGSize(width: w, height: h)
        }
    }

    /// 웹페이지 종이 안의 요소 자리(종이의 왼쪽 위가 원점)
    @MainActor func spot(_ name: String) -> CGRect? {
        switch (kind, name) {
        case (.web, "title"): return CGRect(x: 26, y: 61, width: TextMeasure.width("긴 글을 세 줄로", size: 22, weight: .semibold) - 0.3, height: 28.6)
        case (.web, "btn"): return CGRect(x: 26, y: 186, width: TextMeasure.width(label, size: 13.5, weight: .medium) + 32, height: 34)
        case (.code, "word"):
            guard let i = rows.firstIndex(where: { $0.sg == "w" }) else { return nil }
            let lead = TextMeasure.width("    <Button>", size: 12.5, mono: true) + 13.5 * 0 + Double("    <Button>".count) * TextMeasure.monoTracking(12.5)
            return CGRect(x: 1 + 38 + 16 + lead, y: 9 + Double(i) * 22 + 3.5, width: TextMeasure.width(rows[i].word, size: 12.5, mono: true), height: 15)
        default: return nil
        }
    }
    /// 코드 종이의 줄 자리
    func rowRect(_ i: Int) -> CGRect { CGRect(x: 1, y: 9 + Double(i) * 22, width: Bench.sheetW - 2, height: 22) }
}

/// 댓글의 치수: 말 묶음(.cs) 최대 262, 첫 말(.cb) 안쪽 8·13, 13.5/1.5, 답(.re) 안쪽 8·13·9·11, 점 9 + 사이 8, 13/1.5.
struct CommentMetrics {
    let csW: Double
    let cbH: Double
    let reH: [Double]
    @MainActor init(item: BenchItem) {
        let first = item.text.isEmpty ? "댓글" : item.text
        let cbNat = TextMeasure.width(first, size: 13.5) + 26
        let reNat = item.replies.map { TextMeasure.width($0.text, size: 13, weight: .regular) + 24 + 17 }
        csW = min(262, max(44, ([cbNat] + reNat).max()! + 2))
        let inner = csW - 2
        cbH = 16 + Double(TextMeasure.lines(first, size: 13.5, width: inner - 26)) * 20.25
        reH = item.replies.map { 1 + 17 + Double(TextMeasure.lines($0.text, size: 13, width: inner - 24 - 17)) * 19.5 }
    }
    var csH: Double { 2 + cbH + reH.reduce(0, +) }
    var size: CGSize { CGSize(width: 20 + csW, height: max(csH, 23)) }
}

/// 연결과 가리키기: 화살표는 것과 것을 잇거나, 코드의 한 줄이나 화면의 한 요소를 가리킨다. part는 마크의 답(.re)에서 나가는 화살표다.
struct BenchConn: Equatable {
    var a: String
    var b: String
    var row: Int?
    var spot: String?
    var part = false
    var label = ""
    var by = "user"
    var sent: Int?
    var skip = false
}

/// 카메라: 화면 = 세계 × s + (x, y).
struct BenchCam: Equatable {
    var x = 0.0, y = 0.0, s = 1.0
    static func lerp(_ a: BenchCam, _ b: BenchCam, _ t: Double) -> BenchCam {
        BenchCam(x: a.x + (b.x - a.x) * t, y: a.y + (b.y - a.y) * t, s: a.s + (b.s - a.s) * t)
    }
}

/// 작은 마크가 가는 자리: 받침의 레일 마크 자리, 또는 캔버스의 어떤 것 안의 한 점(세계 좌표로 따라간다).
enum FlySpot: Equatable {
    case home
    case at(item: String, part: String, dx: Double, dy: Double)
}

/// 한 시각의 작업대.
struct BenchState {
    var items: [String: BenchItem] = [:]
    var order: [String] = []
    var conns: [BenchConn] = []
    var labels: [(index: Int, text: String)] = []
    var colY: [Int: Double] = [:]
    var shown = 0
    var shownAt = -1e9
    var turns = 3
    // 카메라의 움직임: 어디에서 어디로, 언제부터(0.5초 glide). to가 nil이면 멈춰 있다.
    var camFrom = BenchCam()
    var camTo = BenchCam()
    var camAt = -1e9
    // 작은 마크
    var flyOut = false
    var flyOutAt = -1e9
    var flyFrom: FlySpot = .home
    var flyTo: FlySpot = .home
    var flyAt = -1e9
    var flyHow = "jump"
    var pecks: [Double] = []
    var hops: [Double] = []
    var gazes: [(Double, CGSize)] = []
    var blinks: [Double] = []
    // 물음(캔버스 쪽)
    var asking = false
    var askAt = -1e9
    var checkNote: String?

    var nextId = 1

    mutating func add(_ it: BenchItem) { items[it.id] = it; order.append(it.id) }
    mutating func newId() -> String { defer { nextId += 1 }; return "i\(nextId)" }
}

@MainActor
enum Bench {
    nonisolated static let frameW = 860.0, frameX = 80.0, frameY = 130.0, sheetW = 420.0, gap = 58.0

    // MARK: 처음 놓인 것

    /// 예시: 두 턴이 끝난 상태. 첫 턴에 사람이 한 줄을 가리켜 댓글을 달았고, 둘째 턴에 마크가 그 댓글에 답하며 고친 줄을 가리켰다.
    /// 그 뒤에 사람이 둘째 턴 자리를 네모로 감싸 「서버 쪽은 여기까지」라고 이름 붙이고, 「다음은 화면의 단추 글자」라고 적었다(셋째 요청과 함께 전해진다).
    static func seed() -> BenchState {
        var s = BenchState()
        let x1 = frameX + frameW
        s.labels = [(0, Scenario.turns[0].request), (1, Scenario.turns[1].request)]
        let c1 = sheet(&s, .code, dir: "server/", name: "summary.py", meta: "+3 −1", turn: 0, rows: [
            CodeRow(sg: " ", ln: 21, text: "def summarize(body: str) -> Summary:"), CodeRow(sg: "-", ln: 22, text: "    return call_model(body)"),
            CodeRow(sg: "+", ln: 22, text: "    if not body:"), CodeRow(sg: "+", ln: 23, text: "        return Summary.empty()"), CodeRow(sg: "+", ln: 24, text: "    return call_model(body)")])
        _ = term(&s, turn: 0, meta: "14개 통과", lines: [("d", "collected 14 items"), (" ", "tests/test_summary.py ..............  [100%]"), ("k", "14 passed in 0.41s")])
        var cm = BenchItem(id: s.newId(), kind: .comment, x: frameX + sheetW + 48, y: frameY + 40, turn: 0, made: "user")
        cm.text = "빈 문자열만 걸러도 될까? 공백만 있는 글도 들어올 텐데"
        cm.sent = 1
        s.add(cm)
        s.conns.append(BenchConn(a: cm.id, b: c1, row: 2, sent: 1))
        let c2 = sheet(&s, .code, dir: "server/", name: "summary.py", meta: "+1 −1", turn: 1, rows: [
            CodeRow(sg: " ", ln: 21, text: "def summarize(body: str) -> Summary:"), CodeRow(sg: "-", ln: 22, text: "    if not body:"),
            CodeRow(sg: "+", ln: 22, text: "    if not body.strip():"), CodeRow(sg: " ", ln: 23, text: "        return Summary.empty()"), CodeRow(sg: " ", ln: 24, text: "    return call_model(body)")])
        _ = term(&s, turn: 1, meta: "16개 통과", lines: [("d", "collected 16 items"), (" ", "tests/test_summary.py ................  [100%]"), ("k", "16 passed in 0.44s")])
        s.items[cm.id]!.replies.append(.init(by: "mark", text: "strip()으로 걸렀습니다. 탭과 줄바꿈만 있는 글도 걸러집니다."))
        s.conns.append(BenchConn(a: cm.id, b: c2, row: 2, part: true, by: "mark"))
        var sh = BenchItem(id: s.newId(), kind: .shape, x: x1 - 24, y: frameY - 40, turn: 1, made: "user")
        sh.w = sheetW + 48; sh.h = (s.colY[1] ?? 0) - gap + 22 - (frameY - 40); sh.text = "서버 쪽은 여기까지"
        s.add(sh)
        var nt = BenchItem(id: s.newId(), kind: .text, x: x1 - 18, y: (s.colY[1] ?? 0) - gap + 38, turn: 1, made: "user")
        nt.text = "다음은 화면의 단추 글자"
        s.add(nt)
        s.checkNote = nt.id
        s.turns = 2
        s.shown = 1
        return s
    }

    /// 마크가 올린 것: 그 턴의 자리에 위에서 아래로 쌓인다. 놓을 자리가 이미 있는 것과 겹치면 아래로 비킨다.
    @discardableResult
    static func sheet(_ s: inout BenchState, _ kind: BenchKind, dir: String = "", name: String, meta: String = "", turn: Int, rows: [CodeRow] = [], addr: String = "", id: String? = nil, born: Double? = nil, configure: (inout BenchItem) -> Void = { _ in }) -> String {
        var it = BenchItem(id: id ?? s.newId(), kind: kind, x: frameX + Double(turn) * frameW, y: s.colY[turn] ?? frameY, turn: turn)
        it.dir = dir; it.name = name; it.meta = meta; it.rows = rows; it.addr = addr.isEmpty ? dir + name : addr; it.bornAt = born
        configure(&it)
        let h = it.size.height
        it.y = clearSpot(s, x: it.x, y: it.y - 28, w: sheetW, h: h + 28, self: it.id) + 28
        s.colY[turn] = it.y + h + gap
        s.add(it)
        return it.id
    }
    static func term(_ s: inout BenchState, turn: Int, meta: String, lines: [(String, String)]) -> String {
        sheet(&s, .term, name: "터미널", meta: meta, turn: turn, addr: "$ pytest tests/test_summary.py") {
            $0.command = "pytest tests/test_summary.py"; $0.termLines = lines
        }
    }

    static func box(_ it: BenchItem) -> CGRect { CGRect(origin: CGPoint(x: it.x, y: it.y), size: it.size) }

    static func clearSpot(_ s: BenchState, x: Double, y: Double, w: Double, h: Double, self me: String) -> Double {
        var y = y
        for _ in 0..<30 {
            var hit: CGRect?
            for id in s.order {
                guard hit == nil, id != me, let it = s.items[id], it.kind != .shape, !it.pinned else { continue }
                var b = box(it)
                if it.isSheet { b.origin.y -= 28; b.size.height += 28 }
                if x < b.maxX + 12, x + w + 12 > b.minX, y < b.maxY + 12, y + h + 12 > b.minY { hit = b }
            }
            guard let hit else { break }
            y = hit.maxY + 20
        }
        return y
    }

    // MARK: 카메라

    /// 한 턴의 자리: 그 턴에 놓인 것을 모두 감싸는 네모.
    static func frameBox(_ s: BenchState, _ index: Int) -> CGRect {
        let fx = frameX + Double(index) * frameW
        var b = CGRect(x: fx, y: frameY - 92, width: sheetW, height: 392)
        for id in s.order { if let it = s.items[id], it.turn == index, !it.pinned { b = b.union(box(it)) } }
        return b
    }
    /// 한 자리로 옮겨 간다. 글자가 읽히는 크기 아래로는 줄이지 않고, 넘치면 왼쪽 위부터 보인다.
    static func look(_ b: CGRect, in size: CGSize, floor: Double) -> BenchCam {
        let pad = 36.0, w = size.width, h = size.height - 62
        let s = min(1, max(floor, min((w - pad * 2) / b.width, (h - pad * 2) / b.height)))
        let x = (b.width * s <= w - pad * 2 ? (w - b.width * s) / 2 : pad) - b.minX * s
        let y = (floor < 0.5 && b.height * s <= h - pad * 2 ? (h - b.height * s) / 2 : pad) - b.minY * s
        return BenchCam(x: x, y: y, s: s)
    }
    static func fitAll(_ s: BenchState, in size: CGSize) -> BenchCam {
        var b: CGRect?
        for i in 0..<s.turns { let f = frameBox(s, i); b = b.map { $0.union(f) } ?? f }
        return look(b ?? .zero, in: size, floor: 0.2)
    }
    /// 카메라를 옮긴다. animated면 0.5초 동안 미끄러진다(cubic-bezier(.22,1,.36,1)).
    static func move(_ s: inout BenchState, to cam: BenchCam, at t: Double, animated: Bool) {
        s.camFrom = animated ? camera(s, at: t) : cam
        s.camTo = cam
        s.camAt = animated ? t : -1e9
    }
    static let glide = UnitCurve.bezier(startControlPoint: UnitPoint(x: 0.22, y: 1), endControlPoint: UnitPoint(x: 0.36, y: 1))
    static func camera(_ s: BenchState, at t: Double) -> BenchCam {
        let p = min(1, max(0, (t - s.camAt) / 0.5))
        return BenchCam.lerp(s.camFrom, s.camTo, glide.value(at: p))
    }
    static func show(_ s: inout BenchState, _ index: Int, in size: CGSize, at t: Double, animated: Bool) {
        s.shown = index
        s.shownAt = t
        move(&s, to: look(frameBox(s, index), in: size, floor: 0.85), at: t, animated: animated)
    }
    /// 새로 올라온 것이 화면 아래로 벗어나면 그만큼 올려 보인다.
    static func reveal(_ s: inout BenchState, _ id: String, in size: CGSize, at t: Double) {
        guard let it = s.items[id] else { return }
        var cam = s.camTo
        let bottom = cam.y + (it.y + it.size.height) * cam.s, limit = size.height - 86
        if bottom > limit { cam.y -= bottom - limit; move(&s, to: cam, at: t, animated: true) }
    }

    // MARK: 마크가 읽는 구조

    /// 사람이 캔버스에 남긴 표시를 주소와 관계로 푼다. 다음 요청에 이 줄들이 함께 전해진다.
    static func addr(_ it: BenchItem, row: Int?, spot: String?) -> String {
        var a = it.addr.isEmpty ? it.name : it.addr
        if let row, row < it.rows.count { a += ":\(it.rows[row].ln)" + (it.rows[row].sg == "-" ? "−" : it.rows[row].sg == "+" ? "+" : "") }
        if let spot { a += " “" + (spot == "btn" ? it.label : spot == "title" ? "긴 글을 세 줄로" : spot) + "”" }
        return a
    }
    static func inside(_ s: BenchState, _ frame: BenchItem) -> [String] {
        let f = box(frame)
        return s.order.compactMap { id in
            guard let it = s.items[id], it.id != frame.id, it.kind != .shape, !it.pinned else { return nil }
            let b = box(it)
            guard b.midX > f.minX, b.midX < f.maxX, b.midY > f.minY, b.midY < f.maxY else { return nil }
            return it.name.isEmpty ? String(it.text.prefix(12)) : it.name
        }
    }
    struct Pending { var line: CtxLine; var id: String; var conn: Int?; var off: Bool }
    static func pending(_ s: BenchState) -> [Pending] {
        var out: [Pending] = []
        for id in s.order { if let it = s.items[id], it.pinned { out.append(Pending(line: CtxLine(icon: "pin", text: it.addr.isEmpty ? it.name : it.addr, none: "고정", fixed: true), id: id, conn: nil, off: false)) } }
        for id in s.order {
            guard let it = s.items[id], it.made == "user", it.sent == nil else { continue }
            let text = it.text.trimmingCharacters(in: .whitespaces)
            if it.kind == .comment, !text.isEmpty {
                let c = s.conns.first { $0.a == id && $0.by != "mark" }
                let a = c.flatMap { c in s.items[c.b].map { addr($0, row: c.row, spot: c.spot) } } ?? ""
                out.append(Pending(line: CtxLine(icon: "comment", text: text, addr: a, none: c == nil ? "가리키는 곳 없음" : ""), id: id, conn: nil, off: it.skip))
            } else if it.kind == .text, !text.isEmpty {
                out.append(Pending(line: CtxLine(icon: "text", text: text), id: id, conn: nil, off: it.skip))
            } else if it.kind == .shape {
                let names = inside(s, it)
                out.append(Pending(line: CtxLine(icon: it.form == "oval" ? "oval" : "shape", text: text.isEmpty ? "이름 없는 묶음" : text, addr: names.joined(separator: ", "), none: names.isEmpty ? "감싼 것 없음" : ""), id: id, conn: nil, off: it.skip))
            }
        }
        for (i, c) in s.conns.enumerated() {
            guard c.by != "mark", c.sent == nil, let A = s.items[c.a], let B = s.items[c.b], A.kind != .comment else { continue }
            let an = A.name.isEmpty ? String(A.text.prefix(14)) : A.name
            out.append(Pending(line: CtxLine(icon: "link", text: an + " → " + addr(B, row: c.row, spot: c.spot), addr: c.label), id: c.a, conn: i, off: c.skip))
        }
        return out
    }
}

/// 새 턴의 걸음을 캔버스에 놓는 시각표(시안 canvas.js의 run). LiveScript와 같은 시각을 쓴다.
@MainActor
struct BenchRun {
    let script: LiveScript
    let start: Double
    /// 답을 받침에서 했는지(캔버스 쪽 물음을 거둔다)
    var answeredInDock = false

    /// seed에서 시작해 시각 τ까지 걸음을 밟는다.
    func apply(_ s: inout BenchState, tau: Double, size: CGSize) {
        let index = 2, t0 = start
        let x = Bench.frameX + Double(index) * Bench.frameW
        func at(_ ms: Double, _ f: (inout BenchState, Double) -> Void) { if tau >= ms / 1000 { f(&s, t0 + ms / 1000) } }
        func go(_ s: inout BenchState, _ to: FlySpot, _ t: Double) { s.flyFrom = s.flyTo; s.flyTo = to; s.flyAt = t; s.flyHow = "fly" }
        func unsee(_ s: inout BenchState) { for id in s.order { s.items[id]?.seen = []; s.items[id]?.seenGood = false } }
        func find(_ s: BenchState, _ kind: BenchKind, turn: Int, name: String = "") -> String? { s.order.first { s.items[$0]?.kind == kind && s.items[$0]?.turn == turn && (name.isEmpty || s.items[$0]?.name == name) } }

        // 시작: 셋째 자리가 생기고, 전해질 것(네모, 글)이 셋째 요청과 함께 전해진다. 작은 마크가 레일 마크에서 갈라져 나온다
        at(0) { s, t in
            s.labels.append((index, script.base.request))
            s.turns = 3
            let handed = Bench.pending(s).filter { !$0.off }
            for p in handed { if let c = p.conn { s.conns[c].sent = index } else if !p.line.fixed { s.items[p.id]?.sent = index } }
            s.flyOut = true; s.flyOutAt = t; s.flyFrom = .home; s.flyTo = .home; s.flyAt = -1e9
            // 전해진 것을 읽는 동안에는 그것이 놓인 자리(둘째 턴)를 보인다
            s.shown = 1; s.shownAt = t
            Bench.move(&s, to: Bench.look(Bench.frameBox(s, 1), in: size, floor: 0.85), at: t, animated: true)
        }
        let shape = s.order.first { s.items[$0]?.kind == .shape }, note = s.checkNote
        at(420) { s, t in go(&s, .at(item: "label2", part: "", dx: -14, dy: -8), t) }
        at(600) { s, t in if let shape { go(&s, .at(item: shape, part: "", dx: 16, dy: -2), t) } }
        at(1300) { s, t in if let shape { s.items[shape]?.seen = ["sheet"] }; s.gazes.append((t, CGSize(width: 18, height: 16))) }
        at(1900) { s, t in unsee(&s); if let note { go(&s, .at(item: note, part: "", dx: 16, dy: -2), t) } }
        at(2500) { s, t in if let note { s.items[note]?.seen = ["sheet"] }; s.blinks.append(t) }
        at(2950) { s, t in unsee(&s); Bench.show(&s, index, in: size, at: t, animated: true) }
        at(3400) { s, t in
            let id = Bench.sheet(&s, .web, name: "localhost:3000", turn: index, born: t) { $0.label = "요약" }
            Bench.reveal(&s, id, in: size, at: t)
        }
        at(3900) { s, t in if let w = find(s, .web, turn: index) { go(&s, .at(item: w, part: "title", dx: -14, dy: -8), t) } }
        at(4500) { s, t in if let w = find(s, .web, turn: index) { s.items[w]?.seen = ["title"] }; s.gazes.append((t, CGSize(width: 22, height: 14))) }
        at(5500) { s, t in unsee(&s); if let w = find(s, .web, turn: index) { go(&s, .at(item: w, part: "btn", dx: -14, dy: -6), t) } }
        at(6200) { s, t in if let w = find(s, .web, turn: index) { s.items[w]?.seen = ["btn"] }; s.gazes.append((t, CGSize(width: 20, height: 16))); s.blinks.append(t) }
        at(7000) { s, t in
            unsee(&s)
            let id = Bench.sheet(&s, .code, dir: "web/", name: "hero.tsx", turn: index, rows: [
                CodeRow(sg: " ", ln: 12, text: "    <h1>긴 글을 세 줄로</h1>"), CodeRow(sg: " ", ln: 13, text: "    <p>글을 붙여 넣으면 핵심만 남깁니다.</p>"),
                CodeRow(sg: "w", ln: 14, text: "", word: "요약")], born: t)
            Bench.reveal(&s, id, in: size, at: t)
        }
        at(7500) { s, t in if let c = find(s, .code, turn: index, name: "hero.tsx") { go(&s, .at(item: c, part: "word", dx: -16, dy: -12), t) } }
        at(8300) { s, t in if let c = find(s, .code, turn: index, name: "hero.tsx") { s.items[c]?.seen = ["row2"] }; s.gazes.append((t, CGSize(width: 16, height: 18))) }
        at(8800) { s, t in s.pecks.append(t) }
        at(9100) { s, _ in if let c = find(s, .code, turn: index, name: "hero.tsx") { s.items[c]?.rows[2].wordState = "old" } }
        at(9500) { s, _ in
            if let c = find(s, .code, turn: index, name: "hero.tsx") { s.items[c]?.rows[2].wordState = "new"; s.items[c]?.rows[2].word = "요약 만들기"; s.items[c]?.meta = "+1 −1" }
        }
        at(10100) { s, t in unsee(&s); if let w = find(s, .web, turn: index) { go(&s, .at(item: w, part: "btn", dx: -14, dy: -6), t) } }
        at(10850) { s, t in if let w = find(s, .web, turn: index) { s.items[w]?.label = "요약 만들기"; s.items[w]?.seen = ["btn"]; s.items[w]?.seenGood = true }; s.hops.append(t) }
        // 물음: 방금 고친 단추 옆에 멈춰서 묻는다
        at(11900) { s, t in
            if let w = find(s, .web, turn: index), let b = s.items[w]?.spot("btn") { s.items[w]?.seenGood = false; go(&s, .at(item: w, part: "btn", dx: b.width + 30, dy: 16), t) }
        }
        at(LiveScript.askAt * 1000) { s, t in s.asking = true; s.askAt = t }
        let a = script.answerAt * 1000
        at(a) { s, t in
            s.asking = false
            unsee(&s)
            // 묻고 답한 것은 그 자리에 남는다: 마크의 말에 사람이 답한 묶음이 물은 대상을 가리킨다
            if let w = find(s, .web, turn: index), let web = s.items[w], let b = web.spot("btn") {
                let qx = web.x + Bench.sheetW + 48
                var q = BenchItem(id: s.newId(), kind: .comment, x: qx, y: 0, turn: index, made: "mark")
                q.by = "mark"; q.text = Scenario.ask; q.replies = [.init(by: "user", text: script.label)]
                q.y = Bench.clearSpot(s, x: qx, y: web.y + b.minY - 8, w: 280, h: 96, self: q.id)
                s.add(q)
                s.conns.append(BenchConn(a: q.id, b: w, spot: "btn", by: "mark"))
                if s.shown == index { Bench.show(&s, index, in: size, at: t, animated: true) }
            }
        }
        if script.choice == 0 {
            at(a + 500) { s, t in
                let id = Bench.sheet(&s, .code, dir: "web/", name: "history.tsx", meta: "+1 −1", turn: index, rows: [
                    CodeRow(sg: " ", ln: 31, text: "    <li>{item.title}</li>"), CodeRow(sg: "-", ln: 32, text: "    <Button>요약</Button>"), CodeRow(sg: "+", ln: 32, text: "    <Button>요약 만들기</Button>")], born: t)
                Bench.reveal(&s, id, in: size, at: t)
            }
            at(a + 1100) { s, t in if let h = find(s, .code, turn: index, name: "history.tsx") { go(&s, .at(item: h, part: "row2", dx: 150, dy: 0), t) } }
            at(a + 1900) { s, t in s.pecks.append(t) }
            at(a + 3000) { s, t in go(&s, .home, t) }
        } else {
            at(a + 500) { s, t in go(&s, .home, t) }
        }
        // 끝: 작은 마크가 돌아와 스며들고, 사람이 적어 둔 할 일(글)에 마크가 체크한다
        at(script.endAt * 1000) { s, t in
            unsee(&s)
            s.flyOut = false; s.flyOutAt = t
            if let note, s.items[note]?.sent == index { s.items[note]?.chk = true }
            if s.shown == index { Bench.show(&s, index, in: size, at: t, animated: true) }
        }
    }
}

/// 작업대의 상태를 시각으로 계산하고, 사람이 다룬 것을 얹는다.
@MainActor
@Observable
final class BenchModel {
    /// 사람이 다룬 것: 차례대로 상태에 얹는다. undoable이면 되돌리기로 뺄 수 있다(시안은 지우기와 마크의 체크만 되돌린다).
    struct Edit { var undoable: Bool; var apply: (inout BenchState) -> Void }
    var edits: [Edit] = []
    var tool = "select"
    var selected: String?
    /// 사람이 옮긴 카메라(시각표의 카메라보다 나중이면 이것을 쓴다): 어디에서 어디로, 언제, 미끄러지는지
    var camMove: (from: BenchCam, to: BenchCam, at: Double, animated: Bool)?
    /// 고른 턴(대화 줄이나 「지금으로」로 바꾼다)과 그 시각
    var shownOverride: Int?
    var shownAt = -1e9
    /// 끌고 있는 것(옮기기, 네모·원 그리기, 화살표 잇기, 바닥 밀기)
    var drag: Drag?
    var downAt: CGPoint?
    var dragPos: (id: String, x: Double, y: Double, w: Double, h: Double)?
    var draftLink: (CGPoint, CGPoint)?
    var editing: String?
    var uncheck = false
    var pinchBase: BenchCam?
    /// 포인터가 올라간 종이(이름표의 고정 단추가 보인다)
    var hoverItem: String?
    var nextUser = 1
    /// 움직임이 남아 있는 동안 화면을 프레임마다 다시 그린다
    var busyUntil = 0.0
    @ObservationIgnored var busyTask: Task<Void, Never>?

    enum Drag { case move(id: String, dx: Double, dy: Double), pinned(id: String, dx: Double, dy: Double), shape(id: String, x0: Double, y0: Double), link(from: String, to: CGPoint), pan(x0: Double, y0: Double, cam: BenchCam) }

    /// 이 시각의 작업대. run이 있으면 seed에서 그 시각까지 걸음을 밟고, 없으면 끝난 상태(셋째 턴까지, 「이 화면만」)다.
    /// 다른 티켓의 작업대: 마크가 캔버스에 올린 것은 예시로 만들지 않았다. 턴의 자리(고리와 요청)만 놓인 빈 캔버스다(시안 emptyBench)
    var labels: [String]?

    /// 실제 데몬의 티켓: 타임라인과 저장한 것으로 만든 바탕(LiveBench). 사람이 다룬 것이 그 위에 얹힌다.
    var liveBase: BenchState?
    /// 사람이 다룬 뒤에 부른다(티켓의 작업대를 파일에 남긴다)
    @ObservationIgnored var onEdit: (() -> Void)?
    /// 사람이 다룬 것 뒤에 얹는 것(마크의 작업대 도구 기록)
    @ObservationIgnored var liveAfter: ((inout BenchState) -> Void)?

    func state(run: BenchRun?, now: Double, size: CGSize) -> BenchState {
        if let base = liveBase {
            var s = base
            for e in edits { e.apply(&s) }
            liveAfter?(&s)
            if let p = dragPos, s.items[p.id] != nil {
                if s.items[p.id]!.pinned { s.items[p.id]!.px = p.x; s.items[p.id]!.py = p.y }
                else { s.items[p.id]!.x = p.x; s.items[p.id]!.y = p.y; if p.w > 0 { s.items[p.id]!.w = p.w; s.items[p.id]!.h = p.h } }
            }
            if let shown = shownOverride, shownAt >= s.shownAt { s.shown = shown }
            if let m = camMove, m.at >= s.camAt { s.camFrom = m.from; s.camTo = m.to; s.camAt = m.animated ? m.at : -1e9 }
            return s
        }
        if let labels {
            var s = BenchState()
            s.labels = labels.enumerated().map { ($0.offset, $0.element) }
            s.turns = labels.count; s.shown = labels.count - 1
            let c = BenchCam(x: 36 - Bench.frameX, y: 36 - (Bench.frameY - 86), s: 1)
            s.camFrom = c; s.camTo = c
            for e in edits { e.apply(&s) }
            if let shown = shownOverride, shownAt >= s.shownAt { s.shown = shown }
            if let m = camMove, m.at >= s.camAt { s.camFrom = m.from; s.camTo = m.to; s.camAt = m.animated ? m.at : -1e9 }
            return s
        }
        var s = Bench.seed()
        if let run {
            run.apply(&s, tau: now - run.start, size: size)
        } else {
            let done = BenchRun(script: LiveScript(base: Scenario.turns[2])!, start: -1000)
            done.apply(&s, tau: 1e6, size: size)
            s.flyOut = false; s.flyOutAt = -1e9; s.camAt = -1e9; s.camFrom = s.camTo
            for id in s.order { s.items[id]?.bornAt = nil }
            s.pecks = []; s.hops = []; s.gazes = []; s.blinks = []
            Bench.show(&s, 2, in: size, at: 0, animated: false)
        }
        for e in edits { e.apply(&s) }
        if uncheck, let n = s.checkNote { s.items[n]?.chk = false }
        if let p = dragPos, s.items[p.id] != nil {
            if s.items[p.id]!.pinned { s.items[p.id]!.px = p.x; s.items[p.id]!.py = p.y }
            else { s.items[p.id]!.x = p.x; s.items[p.id]!.y = p.y; if p.w > 0 { s.items[p.id]!.w = p.w; s.items[p.id]!.h = p.h } }
        }
        if let shown = shownOverride, shownAt >= s.shownAt {
            s.shown = shown
            // 고른 턴만 있고 카메라를 옮긴 적이 없으면(처음 열 때) 그 턴의 자리를 바로 보인다
            if camMove == nil { let c = Bench.look(Bench.frameBox(s, shown), in: size, floor: 0.85); s.camFrom = c; s.camTo = c; s.camAt = -1e9 }
        }
        if let m = camMove, m.at >= s.camAt { s.camFrom = m.from; s.camTo = m.to; s.camAt = m.animated ? m.at : -1e9 }
        return s
    }

    func edit(_ undoable: Bool = false, _ f: @escaping (inout BenchState) -> Void) {
        edits.append(Edit(undoable: undoable, apply: f))
        if let onEdit { Task { @MainActor in onEdit() } }
    }

    func undo() {
        defer { if let onEdit { Task { @MainActor in onEdit() } } }
        if let i = edits.lastIndex(where: { $0.undoable }) { edits.remove(at: i); return }
        uncheck = true
    }

    func reset() { edits = []; selected = nil; camMove = nil; shownOverride = nil; drag = nil; dragPos = nil; draftLink = nil; editing = nil; uncheck = false; tool = "select" }
}
