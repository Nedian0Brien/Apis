import Foundation

/// 실제 데몬의 티켓 작업대.
/// - 마크가 올린 종이: 타임라인의 도구 기록(수정 → 코드 종이, 터미널 → 터미널 종이)에서 턴의 자리마다 만든다.
/// - 사람이 더한 것(댓글, 글, 도형, 화살표, 고정): 티켓마다 파일에 남는다(`~/Library/Application Support/Apis/bench/<id>.json`).
/// - 마크가 작업대 도구(apis-bench MCP)로 남긴 것(체크, 답, 메모): 같은 폴더의 `<id>.events.jsonl`에서 읽어 얹는다.
@MainActor
enum LiveBench {
    static var folder: URL {
        FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("Apis/bench", isDirectory: true)
    }
    static func userFile(_ id: String) -> URL { folder.appendingPathComponent("\(id).json") }
    static func eventsFile(_ id: String) -> URL { folder.appendingPathComponent("\(id).events.jsonl") }

    // MARK: 저장하는 모양

    struct StoredItem: Codable {
        var id: String, kind: String, x: Double, y: Double, turn: Int
        var text = "", form = "rect", w = 0.0, h = 0.0, chk = false
        var sent: Int?, skip = false, pinned = false, px = 0.0, py = 0.0, pk = 1.0
        var replies: [[String]] = []
        var addr = "", name = ""
    }
    struct StoredConn: Codable {
        var a: String, b: String, row: Int?, spot: String?, part = false, label = "", by = "user", sent: Int?, skip = false
    }
    struct Stored: Codable {
        var items: [StoredItem] = []
        var conns: [StoredConn] = []
        var nextId = 1
        /// 고정한 종이(마크의 종이는 타임라인에서 다시 만들므로 id만 남긴다)
        var pinned: [String: [Double]] = [:]
    }

    static func load(_ id: String) -> Stored {
        guard let data = try? Data(contentsOf: userFile(id)), let s = try? JSONDecoder().decode(Stored.self, from: data) else { return Stored() }
        return s
    }

    /// 지금 작업대에서 사람이 더한 것을 파일에 남긴다.
    static func save(_ id: String, state s: BenchState) {
        var out = Stored()
        out.nextId = s.nextId
        for key in s.order {
            guard let it = s.items[key] else { continue }
            if it.made == "user" {
                out.items.append(StoredItem(
                    id: it.id, kind: it.kind.rawValue, x: it.x, y: it.y, turn: it.turn, text: it.text, form: it.form, w: it.w, h: it.h,
                    chk: it.chk, sent: it.sent, skip: it.skip, pinned: it.pinned, px: it.px, py: it.py, pk: it.pk,
                    replies: it.replies.map { [$0.by, $0.text] }, addr: it.addr, name: it.name))
            } else if it.pinned {
                out.pinned[it.id] = [it.px, it.py, it.pk]
            }
        }
        for c in s.conns where c.by != "mark" {
            out.conns.append(StoredConn(a: c.a, b: c.b, row: c.row, spot: c.spot, part: c.part, label: c.label, by: c.by, sent: c.sent, skip: c.skip))
        }
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        if let data = try? JSONEncoder().encode(out) { try? data.write(to: userFile(id), options: .atomic) }
    }

    struct Event: Decodable { let type: String; let id: String?; let text: String?; let path: String?; let line: Int? }

    nonisolated(unsafe) private static var eventsCache: [String: (stamp: Date, events: [Event])] = [:]

    /// 마크의 작업대 도구 기록. 파일이 바뀌었을 때만 다시 읽는다.
    static func events(_ id: String) -> [Event] {
        let url = eventsFile(id)
        guard let stamp = (try? FileManager.default.attributesOfItem(atPath: url.path))?[.modificationDate] as? Date else { return [] }
        if let hit = eventsCache[id], hit.stamp == stamp { return hit.events }
        guard let text = try? String(contentsOf: url, encoding: .utf8) else { return [] }
        let list = text.split(separator: "\n").compactMap { try? JSONDecoder().decode(Event.self, from: Data($0.utf8)) }
        eventsCache[id] = (stamp, list)
        return list
    }

    /// 기록이 마지막으로 바뀐 때(작업대 바탕을 다시 만들지 정한다)
    static func eventsStamp(_ id: String) -> Date? {
        (try? FileManager.default.attributesOfItem(atPath: eventsFile(id).path))?[.modificationDate] as? Date
    }

    // MARK: 만들기

    /// 티켓의 작업대 바탕: 턴의 자리, 마크의 종이, 저장한 사람의 것, 마크의 도구 기록.
    static func base(for id: String, turns: [Turn], stored: Stored) -> BenchState {
        var s = BenchState()
        s.labels = turns.enumerated().map { ($0.offset, $0.element.request) }
        s.turns = max(1, turns.count)
        s.shown = max(0, turns.count - 1)
        for (i, turn) in turns.enumerated() {
            for step in turn.tools.suffix(6) {
                let pid = "p-" + step.id
                if step.kind == .edit, let diff = step.diff, !diff.isEmpty {
                    let rows = codeRows(diff)
                    guard !rows.isEmpty else { continue }
                    let path = step.target
                    let dir = (path as NSString).deletingLastPathComponent
                    Bench.sheet(&s, .code, dir: dir.isEmpty ? "" : dir + "/", name: (path as NSString).lastPathComponent,
                                meta: step.brief, turn: i, rows: rows, addr: path, id: pid)
                } else if step.kind == .terminal || step.kind == .git, step.out != nil || step.code != nil {
                    let lines = (step.out ?? []).suffix(6).map { (" ", $0.text) }
                    Bench.sheet(&s, .term, name: "터미널", meta: step.summary, turn: i, addr: "$ " + step.target, id: pid) {
                        $0.command = step.target
                        $0.termLines = Array(lines) + (step.code.map { [($0 == 0 ? "k" : "e", "종료 코드 \($0)")] } ?? [])
                    }
                }
            }
        }
        // 사람이 더한 것
        s.nextId = max(s.nextId, stored.nextId)
        for st in stored.items {
            var it = BenchItem(id: st.id, kind: BenchKind(rawValue: st.kind) ?? .text, x: st.x, y: st.y, turn: st.turn, made: "user")
            it.text = st.text; it.form = st.form; it.w = st.w; it.h = st.h; it.chk = st.chk; it.sent = st.sent; it.skip = st.skip
            it.pinned = st.pinned; it.px = st.px; it.py = st.py; it.pk = st.pk; it.addr = st.addr; it.name = st.name
            it.replies = st.replies.compactMap { $0.count == 2 ? .init(by: $0[0], text: $0[1]) : nil }
            s.add(it)
            if let n = Int(st.id.dropFirst()), st.id.hasPrefix("i") { s.nextId = max(s.nextId, n + 1) }
        }
        for (pid, p) in stored.pinned where s.items[pid] != nil && p.count == 3 {
            s.items[pid]?.pinned = true; s.items[pid]?.px = p[0]; s.items[pid]?.py = p[1]; s.items[pid]?.pk = p[2]
        }
        for c in stored.conns where s.items[c.a] != nil && s.items[c.b] != nil {
            s.conns.append(BenchConn(a: c.a, b: c.b, row: c.row, spot: c.spot, part: c.part, label: c.label, by: c.by, sent: c.sent, skip: c.skip))
        }
        let c = BenchCam(x: 36 - Bench.frameX, y: 36 - (Bench.frameY - 86), s: 1)
        s.camFrom = c; s.camTo = c
        return s
    }

    /// 마크가 작업대 도구로 남긴 것(체크, 답, 메모)을 얹는다. 사람이 다룬 것보다 뒤에 얹어야 방금 적은 글에도 체크가 붙는다.
    static func applyEvents(_ s: inout BenchState, events list: [Event], turnCount: Int) {
        let turns = Array(repeating: 0, count: max(1, turnCount))
        var notes = 0
        for e in list {
            switch e.type {
            case "check":
                if let target = e.id, s.items[target]?.made == "user" { s.items[target]?.chk = true }
            case "reply":
                if let target = e.id, let text = e.text, s.items[target]?.kind == .comment {
                    s.items[target]?.replies.append(.init(by: "mark", text: text))
                }
            case "note":
                guard let text = e.text else { continue }
                notes += 1
                let turn = max(0, turns.count - 1)
                // 가리킬 종이: 같은 파일의 가장 나중 종이, 그 안의 같은 줄
                let paper = s.order.last { k in
                    guard let it = s.items[k], it.kind == .code, let p = e.path else { return false }
                    return it.addr == p || it.addr.hasSuffix("/" + p) || p.hasSuffix(it.addr)
                }
                let x = paper.flatMap { s.items[$0].map { $0.x + Bench.sheetW + 48 } } ?? Bench.frameX + Double(turn) * Bench.frameW + Bench.sheetW + 48
                let y0 = paper.flatMap { s.items[$0]?.y } ?? Bench.frameY
                var q = BenchItem(id: "n\(notes)", kind: .comment, x: x, y: 0, turn: paper.flatMap { s.items[$0]?.turn } ?? turn, made: "mark")
                q.by = "mark"; q.text = text
                q.y = Bench.clearSpot(s, x: x, y: y0, w: 280, h: 60, self: q.id)
                s.add(q)
                if let paper {
                    let row = e.line.flatMap { line in s.items[paper]?.rows.firstIndex { $0.ln == line && $0.sg != "-" } }
                    s.conns.append(BenchConn(a: q.id, b: paper, row: row, by: "mark"))
                }
            default:
                break
            }
        }
    }

    /// 도구 카드의 바뀐 줄을 코드 종이의 줄로: @@의 새 줄 번호를 따라 번호를 매기고 앞뒤를 줄인다.
    static func codeRows(_ diff: [CodeLine]) -> [CodeRow] {
        var rows: [CodeRow] = []
        var oldLn = 1, newLn = 1
        for l in diff {
            switch l.kind {
            case "h":
                if let m = l.text.firstMatch(of: /-(\d+)(?:,\d+)? \+(\d+)/) { oldLn = Int(m.1) ?? 1; newLn = Int(m.2) ?? 1 }
            case "a":
                rows.append(CodeRow(sg: "+", ln: newLn, text: String(l.text.dropFirst()))); newLn += 1
            case "d":
                rows.append(CodeRow(sg: "-", ln: oldLn, text: String(l.text.dropFirst()))); oldLn += 1
            default:
                rows.append(CodeRow(sg: " ", ln: newLn, text: l.text.hasPrefix(" ") ? String(l.text.dropFirst()) : l.text)); oldLn += 1; newLn += 1
            }
        }
        // 바뀐 줄 둘레만(최대 12줄)
        guard let first = rows.firstIndex(where: { $0.sg != " " }) else { return Array(rows.prefix(8)) }
        let start = max(0, first - 2)
        return Array(rows[start..<min(rows.count, start + 12)])
    }

    /// 그 턴의 요청과 함께 전해진 것(요청 말풍선 아래의 줄)
    static func sentLines(_ s: BenchState, turn: Int) -> [CtxLine] {
        var out: [CtxLine] = []
        for id in s.order {
            guard let it = s.items[id], it.made == "user", it.sent == turn else { continue }
            let text = it.text.trimmingCharacters(in: .whitespaces)
            switch it.kind {
            case .comment where !text.isEmpty:
                let c = s.conns.first { $0.a == id && $0.by != "mark" }
                let a = c.flatMap { c in s.items[c.b].map { Bench.addr($0, row: c.row, spot: c.spot) } } ?? ""
                out.append(CtxLine(icon: "comment", text: text, addr: a))
            case .text where !text.isEmpty:
                out.append(CtxLine(icon: "text", text: text))
            case .shape:
                out.append(CtxLine(icon: it.form == "oval" ? "oval" : "shape", text: text.isEmpty ? "이름 없는 묶음" : text, addr: Bench.inside(s, it).joined(separator: ", ")))
            default:
                break
            }
        }
        return out
    }

    /// 다음 요청에 함께 보낼 글: 작업대에서 사람이 짚은 것. 에이전트가 id로 답하고 체크할 수 있다.
    static func attachment(_ s: BenchState) -> (text: String, items: [Bench.Pending])? {
        let list = Bench.pending(s).filter { !$0.off }
        guard !list.isEmpty else { return nil }
        var lines: [String] = []
        for p in list {
            let l = p.line
            let addr = l.addr.isEmpty ? "" : " → " + l.addr
            switch l.icon {
            case "comment": lines.append("- [댓글 \(p.id)] \(l.text)\(addr)")
            case "text": lines.append("- [글 \(p.id)] \(l.text)")
            case "shape", "oval": lines.append("- [묶음 \(p.id)] \(l.text)\(l.addr.isEmpty ? "" : ": " + l.addr)")
            case "pin": lines.append("- [고정] \(l.text)")
            case "link": lines.append("- [연결] \(l.text)\(l.addr.isEmpty ? "" : " (" + l.addr + ")")")
            default: lines.append("- \(l.text)\(addr)")
            }
        }
        let text = "\n\n[작업대에서 함께 전한 것]\n" + lines.joined(separator: "\n")
            + "\n작업대 도구(apis-bench)가 있으면 댓글에는 bench_reply로 답하고, 마친 글에는 bench_check로 체크한다."
        return (text, list)
    }
}
