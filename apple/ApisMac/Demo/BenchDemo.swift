import Foundation
import SwiftUI

#if APIS_DEMO

extension Bench {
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


    /// 데모의 작업대: 예시의 두 턴 위에 새 턴의 걸음을 그 시각까지 밟는다(재생이 없으면 다 끝난 모습).
    @MainActor static func demoState(run: BenchRun?, now: Double, size: CGSize) -> BenchState {
        var s = Bench.seed()
        if let run {
            run.apply(&s, tau: now - run.start, size: size)
        } else {
            let done = BenchRun(script: DemoScript(base: Scenario.turns[2])!, start: -1000)
            done.apply(&s, tau: 1e6, size: size)
            s.flyOut = false; s.flyOutAt = -1e9; s.camAt = -1e9; s.camFrom = s.camTo
            for id in s.order { s.items[id]?.bornAt = nil }
            s.pecks = []; s.hops = []; s.gazes = []; s.blinks = []
            Bench.show(&s, 2, in: size, at: 0, animated: false)
        }
        return s
    }
}

/// 새 턴의 걸음을 캔버스에 놓는 시각표(시안 canvas.js의 run). DemoScript와 같은 시각을 쓴다.
@MainActor
struct BenchRun {
    let script: DemoScript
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
        at(DemoScript.askAt * 1000) { s, t in s.asking = true; s.askAt = t }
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

#else

/// 배포 빌드에는 데모의 작업대 재생이 없다(늘 nil로 넘긴다).
struct BenchRun {}

#endif
