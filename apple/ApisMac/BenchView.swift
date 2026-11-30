import SwiftUI

// 작업대 칸을 그리고 손으로 다룬다. 기준: design `src/canvas.css`, `src/canvas_hand.css`, `src/canvas.js`(손으로 다루기), `src/layout_bench.js`.

extension ZoomModel {
    /// 작업대 칸의 자리(창 좌표)
    func benchRect(_ size: CGSize) -> CGRect? {
        let m = metrics(size)
        guard m.right, rightTab == "bench", zoom > 0.98 else { return nil }
        let x = m.sideW + m.talkW
        return CGRect(x: x, y: WindowMetrics.top, width: size.width - x, height: size.height - WindowMetrics.top)
    }
    /// 재생 중이거나 재생이 끝난 뒤의 셋째 턴 시각표. 없으면 예시 그대로(끝난 상태).
    var benchRun: BenchRun? {
        guard let script = liveScript, let start = liveStart else { return nil }
        return BenchRun(script: script, start: start, answeredInDock: liveAnswer != nil)
    }
    func benchState(_ size: CGSize, at now: Date) -> BenchState {
        let r = benchRect(size) ?? CGRect(x: 0, y: 0, width: max(1, size.width - metrics(size).sideW - metrics(size).talkW), height: size.height - WindowMetrics.top)
        return bench.state(run: benchRun, now: now.timeIntervalSinceReferenceDate, size: r.size)
    }
    /// 작업대에서 짚은 것(다음 요청에 함께 전해질 줄)
    func benchPending(_ size: CGSize, at now: Date) -> [CtxLine] {
        Bench.pending(benchState(size, at: now)).map { p in var l = p.line; l.off = p.off; return l }
    }
    /// 작업대 위에서 굴린 휠: ⌘면 확대, 아니면 캔버스를 민다.
    func benchWheel(dx: Double, dy: Double, command: Bool, at p: CGPoint, in size: CGSize) {
        guard let r = benchRect(size) else { return }
        let s = benchState(size, at: clock)
        var cam = Bench.camera(s, at: now)
        if command {
            let f = exp(-dy * 0.01), px = p.x - r.minX, py = p.y - r.minY, ns = min(2, max(0.2, cam.s * f))
            cam.x = px - (px - cam.x) * (ns / cam.s); cam.y = py - (py - cam.y) * (ns / cam.s); cam.s = ns
        } else { cam.x -= dx; cam.y -= dy }
        bench.setCam(cam, at: now, animated: false)
    }
    func benchPinch(_ factor: Double, at p: CGPoint, in size: CGSize) {
        guard let r = benchRect(size) else { return }
        let s = benchState(size, at: clock)
        var cam = bench.pinchBase ?? Bench.camera(s, at: now)
        if bench.pinchBase == nil { bench.pinchBase = cam }
        let px = p.x - r.minX, py = p.y - r.minY, ns = min(2, max(0.2, cam.s * factor))
        cam.x = px - (px - cam.x) * (ns / cam.s); cam.y = py - (py - cam.y) * (ns / cam.s); cam.s = ns
        bench.setCam(cam, at: now, animated: false)
    }
}

extension BenchModel {
    func setCam(_ cam: BenchCam, at t: Double, animated: Bool, from: BenchCam? = nil) {
        camMove = (from ?? cam, cam, t, animated)
        busy(until: t + (animated ? 0.6 : 0.05))
    }
    /// reset이면 남은 시간을 새로 정한다(누르고 있는 동안 잡아 둔 긴 시간을 뗄 때 내린다)
    func busy(until t: Double, reset: Bool = false) {
        busyUntil = reset ? t : max(busyUntil, t)
        busyTask?.cancel()
        let left = max(0, busyUntil - Date().timeIntervalSinceReferenceDate)
        busyTask = Task { [weak self] in
            try? await Task.sleep(for: .seconds(left + 0.05))
            guard !Task.isCancelled else { return }
            self?.busyUntil = 0
        }
    }
}

/// 작업대 칸: 점 눈금의 바닥, 세계(아래·가운데·화살표·위 층), 고정한 것, 도구 줄, 「지금으로」.
struct BenchPane: View {
    let model: ZoomModel
    let metrics: WindowMetrics
    let now: Date
    @Environment(\.colorScheme) private var scheme
    @FocusState private var focused: Bool

    var body: some View {
        GeometryReader { g in
            let size = g.size
            let t = now.timeIntervalSinceReferenceDate
            let s = model.bench.state(run: model.benchRun, now: t, size: size)
            let cam = Bench.camera(s, at: t)
            ZStack(alignment: .topLeading) {
                DotGrid(cam: cam).fill(Tok.grid)
                World(state: s, cam: cam, now: t, bench: model.bench, editing: model.bench.editing)
                // 고정한 것: 캔버스에서 떠올라 도구 줄 위 오른쪽에 붙는다(화면 구성 시안의 benchFit)
                ForEach(Array(s.order.filter { s.items[$0]?.pinned == true }.enumerated()), id: \.element) { i, id in
                    if let it = s.items[id] {
                        let k = min(1, max(0.7, cam.s)), sz = it.size
                        let x = it.px > 0 ? it.px : size.width - sz.width * k - 16
                        let y = it.py > 0 ? it.py : size.height - 74 - (sz.height + 28) * k - Double(i) * 24
                        SheetView(item: it, now: t, selected: model.bench.selected == id, pinned: true, conns: [], onPin: { model.benchTogglePin(id, size: size) })
                            .scaleEffect(k, anchor: .topLeading)
                            .offset(x: x, y: y + 28 * k)
                    }
                }
                if s.shown != s.turns - 1 {
                    Button { model.benchShow(s.turns - 1, size: size) } label: {
                        Text("지금으로").font(.system(size: 12.5)).foregroundStyle(Tok.fg)
                            .padding(.horizontal, 12).frame(height: 30)
                            .background(Tok.card, in: RoundedRectangle(cornerRadius: 10))
                            .overlay(RoundedRectangle(cornerRadius: 10).strokeBorder(Tok.chipLine, lineWidth: 1))
                            .themeShadow(Tok.shadow, scheme)
                    }
                    .buttonStyle(.plain)
                    .frame(width: size.width - 14, alignment: .trailing).offset(y: 14)
                }
                ToolBar(model: model, cam: cam, size: size)
                    .frame(width: size.width).offset(y: size.height - 14 - 44)
            }
            .frame(width: size.width, height: size.height, alignment: .topLeading)
            .background(Tok.inset)
            .clipped()
            .contentShape(Rectangle())
            .gesture(DragGesture(minimumDistance: 0).onChanged { v in
                if model.bench.drag == nil, model.bench.downAt == nil { focused = true; model.benchDown(v.startLocation, size: size) }
                model.benchMoved(v.location, size: size)
            }.onEnded { v in model.benchUp(v.location, size: size) })
            .simultaneousGesture(SpatialTapGesture(count: 2).onEnded { v in model.benchDouble(v.location, size: size) })
            .onContinuousHover { phase in
                switch phase {
                case .active(let p): model.benchHover(p, size: size)
                case .ended: model.bench.hoverItem = nil
                }
            }
            .focusable()
            .focusEffectDisabled()
            .focused($focused)
            .onKeyPress(phases: .down) { press in model.benchKey(press) ? .handled : .ignored }
            .overlay(alignment: .topLeading) { EditField(model: model, state: s, cam: cam) }
        }
    }
}

/// 바닥의 점 눈금: 확대와 함께 벌어지고, 13보다 좁아지면 두 배로 듬성해진다.
struct DotGrid: Shape {
    let cam: BenchCam
    func path(in rect: CGRect) -> Path {
        var g = 24 * cam.s
        while g < 13 { g *= 2 }
        var p = Path()
        let ox = cam.x.truncatingRemainder(dividingBy: g), oy = cam.y.truncatingRemainder(dividingBy: g)
        var y = oy - g + g / 2
        while y < rect.height + g {
            var x = ox - g + g / 2
            while x < rect.width + g { p.addEllipse(in: CGRect(x: x - 1.2, y: y - 1.2, width: 2.4, height: 2.4)); x += g }
            y += g
        }
        return p
    }
}

/// 세계: 화면 = 세계 × s + (x, y). 아래(도형, 턴의 자리), 가운데(마크가 올린 것), 화살표, 위(댓글, 글).
struct World: View {
    let state: BenchState
    let cam: BenchCam
    let now: Double
    let bench: BenchModel
    let editing: String?

    var body: some View {
        let s = state
        let visible = s.order.compactMap { s.items[$0] }.filter { !$0.pinned }
        ZStack(alignment: .topLeading) {
            ForEach(s.labels, id: \.index) { l in
                FrameLabel(text: l.text, cur: l.index == s.shown)
                    .offset(x: Bench.frameX + Double(l.index) * Bench.frameW, y: Bench.frameY - 86)
            }
            ForEach(visible.filter { $0.kind == .shape }) { it in ShapeView(item: it, selected: bench.selected == it.id).offset(x: it.x, y: it.y) }
            ForEach(visible.filter(\.isSheet)) { it in
                SheetView(item: it, now: now, selected: bench.selected == it.id || bench.hoverItem == it.id, pinned: false, conns: s.conns.filter { $0.b == it.id && s.items[$0.a]?.pinned == false })
                    .offset(x: it.x, y: it.y)
            }
            Links(state: s, draft: bench.draftLink)
            ForEach(visible.filter { $0.kind == .comment || $0.kind == .text }) { it in
                Group {
                    if it.kind == .comment { CommentView(item: it, selected: bench.selected == it.id) } else { NoteView(item: it, selected: bench.selected == it.id) }
                }
                .opacity(editing == it.id ? 0 : 1)
                .offset(x: it.x, y: it.y)
            }
        }
        .frame(width: 1, height: 1, alignment: .topLeading)
        .scaleEffect(cam.s, anchor: .topLeading)
        .offset(x: cam.x, y: cam.y)
        .allowsHitTesting(false)
    }
}

/// 턴의 자리(.fl): 대화 줄과 같은 고리가 요청을 연다. 보고 있는 턴은 진하다.
struct FrameLabel: View {
    let text: String
    let cur: Bool
    var body: some View {
        HStack(spacing: 10) {
            Circle().strokeBorder(cur ? Tok.accentText : Tok.dim, lineWidth: 1.5).frame(width: 10, height: 10)
            Text(text).font(.system(size: 14.5, weight: .semibold)).tracking(-0.07).foregroundStyle(cur ? Tok.fg : Tok.muted).fixedSize()
        }
        .frame(height: 30)
    }
}

/// 마크가 올린 것: 종이 밖 위쪽의 이름표(그림, 이름, 수치, 고정 단추)와 종류마다 재질이 다른 종이.
struct SheetView: View {
    let item: BenchItem
    let now: Double
    let selected: Bool
    let pinned: Bool
    let conns: [BenchConn]
    var onPin: () -> Void = {}
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        let land = item.bornAt.map { min(1, max(0, (now - $0) / 0.36)) } ?? 1
        let tagIn = item.bornAt.map { min(1, max(0, (now - $0 - 0.12) / 0.3)) } ?? 1
        let e = Bench.glide.value(at: land)
        let sz = item.size
        ZStack(alignment: .topLeading) {
            body(sz)
                .opacity(e).offset(y: 12 * (1 - e)).scaleEffect(0.98 + 0.02 * e, anchor: .center)
            tag.frame(width: sz.width, height: 28).offset(y: -28).opacity(tagIn)
        }
        .frame(width: sz.width, height: sz.height, alignment: .topLeading)
    }

    private var tag: some View {
        HStack(spacing: 6) {
            SVGIcon(d: WinIcon.d(item.kind.rawValue)).frame(width: 13, height: 13)
            HStack(spacing: 0) {
                Text(item.dir)
                Text(item.name).fontWeight(.semibold).foregroundStyle(Tok.sub)
            }
            .font(.mono(12)).monoTrack(12).lineLimit(1)
            if !item.meta.isEmpty {
                HStack(spacing: 0) {
                    ForEach(Array(item.meta.split(separator: " ").enumerated()), id: \.offset) { i, w in
                        Text((i > 0 ? " " : "") + w).foregroundStyle(w.hasPrefix("+") ? Tok.plus : w.hasPrefix("−") ? Tok.minus : Tok.muted)
                    }
                }
                .font(.system(size: 11.5).monospacedDigit())
            }
            Spacer(minLength: 0)
            Button(action: onPin) {
                SVGIcon(d: WinIcon.d("pin"), filled: false).frame(width: 14, height: 14)
                    .foregroundStyle(item.pinned ? Tok.accentText : Tok.dim)
                    .frame(width: 24, height: 24).contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            // 고정 단추는 포인터를 올리거나 고른 것, 고정한 것에만 보인다(.obj:hover .pin)
            .opacity(selected || item.pinned ? 1 : 0)
            .accessibilityLabel(item.name + " 고정")
        }
        .font(.system(size: 12)).foregroundStyle(Tok.muted)
        .padding(.horizontal, 2)
    }

    @ViewBuilder
    private func body(_ sz: CGSize) -> some View {
        let shape = RoundedRectangle(cornerRadius: item.kind == .web ? 12 : 8)
        Group {
            switch item.kind {
            case .code: CodeSheet(item: item, conns: conns)
            case .term: TermSheet(item: item)
            default: WebSheet(item: item)
            }
        }
        .frame(width: sz.width, height: sz.height, alignment: .topLeading)
        .background(item.kind == .term ? Tok.term.color(scheme) : item.kind == .web ? .white : Tok.card.color(scheme))
        .clipShape(shape)
        .overlay(shape.strokeBorder(item.kind == .term ? Tok.termLine.color(scheme) : item.kind == .web ? Color(hex: 0xdfe2e6) : Tok.chipLine.color(scheme), lineWidth: 1))
        .themeShadow(pinned ? Tok.lift : Tok.shadow, scheme)
        .overlay(selected ? shape.stroke(Tok.accent, lineWidth: 1.5).padding(-2.75) : nil)
        .overlay(item.seen.contains("sheet") ? RoundedRectangle(cornerRadius: 7).stroke(Tok.accent, lineWidth: 1.5).padding(-5.75) : nil)
        // 다크 테마에서는 사용자의 밝은 화면을 조금 낮춘다(filter: brightness(.96))
        .overlay(item.kind == .web && scheme == .dark ? shape.fill(Color.black.opacity(0.04)).allowsHitTesting(false) : nil)
    }
}

/// 코드: 바뀐 줄이 보이는 종이(12.5/22). 가리킨 줄은 펜 색(마크의 화살표면 손 색) 띠와 옅은 칠.
struct CodeSheet: View {
    let item: BenchItem
    let conns: [BenchConn]
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(Array(item.rows.enumerated()), id: \.offset) { i, r in
                let add = r.sg == "+", del = r.sg == "-"
                let pointed = conns.first { $0.row == i }
                HStack(spacing: 0) {
                    Text(String(r.ln)).font(.mono(12.5)).monoTrack(12.5).foregroundStyle(Tok.dim).frame(width: 30, alignment: .trailing).padding(.trailing, 8)
                    Text(add ? "+" : del ? "−" : "").font(.mono(12.5)).foregroundStyle(add ? Tok.plus : del ? Tok.minus : Tok.dim).frame(width: 16)
                    if r.sg == "w" {
                        HStack(spacing: 0) {
                            Text("    <Button>")
                            Text(r.word)
                                .foregroundStyle(r.wordState == "old" ? Tok.minus : r.wordState == "new" ? Tok.plus : Tok.sub)
                                .strikethrough(r.wordState == "old", color: Tok.minus.color(scheme))
                                .background(r.wordState == "new" ? RoundedRectangle(cornerRadius: 4).fill(Tok.plus.color(scheme).opacity(0.14)) : nil)
                            Text("</Button>")
                        }
                        .font(.mono(12.5)).monoTrack(12.5).foregroundStyle(Tok.sub).fixedSize()
                    } else {
                        CodeText(text: r.text).foregroundStyle(add ? Tok.fg : del ? Tok.muted : Tok.sub)
                    }
                    Spacer(minLength: 0)
                }
                .frame(height: 22)
                .background(add ? Tok.plus.color(scheme).opacity(0.11) : del ? Tok.minus.color(scheme).opacity(0.09) : .clear)
                .overlay {
                    if let c = pointed {
                        let col = c.by == "mark" ? Tok.hand : Tok.pen
                        ZStack(alignment: .leading) {
                            Rectangle().fill(c.by == "mark" ? Tok.handSoft : Tok.penSoft)
                            Rectangle().fill(col).frame(width: 3)
                        }
                    }
                }
                .overlay(item.seen.contains("row\(i)") ? Rectangle().strokeBorder(Tok.accent, lineWidth: 1.5) : nil)
            }
        }
        .padding(.vertical, 8)
        .padding(.top, 1)
    }
}

/// 터미널: 두 테마 모두 어두운 판
struct TermSheet: View {
    let item: BenchItem
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 0) { Text("$ ").foregroundStyle(Tok.termDim); Text(item.command) }.frame(height: 22)
            ForEach(Array(item.termLines.enumerated()), id: \.offset) { _, l in
                Text(l.1).foregroundStyle(l.0 == "k" ? Tok.termOk : l.0 == "d" ? Tok.termDim : Tok.termFg).frame(height: 22)
            }
        }
        .font(.mono(12.5)).monoTrack(12.5).foregroundStyle(Tok.termFg).lineLimit(1).fixedSize()
        .padding(.vertical, 11).padding(.horizontal, 15)
    }
}

/// 웹페이지: 마크가 본 화면 그대로. 그 사이트의 색을 따르므로 테마가 바뀌어도 밝다.
struct WebSheet: View {
    let item: BenchItem
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 16) {
                Text("세줄").font(.system(size: 13, weight: .bold)).tracking(-0.13).foregroundStyle(Color(hex: 0x16181d))
                Text("기록"); Text("설정")
                Spacer(minLength: 0)
                Text("로그인")
            }
            .font(.system(size: 12)).foregroundStyle(Color(hex: 0x7a8089))
            .padding(.horizontal, 22).frame(height: 38)
            .overlay(alignment: .bottom) { Rectangle().fill(Color(hex: 0xeceef1)).frame(height: 1) }
            VStack(alignment: .leading, spacing: 10) {
                Text("긴 글을 세 줄로").font(.system(size: 22, weight: .semibold)).tracking(-0.33).foregroundStyle(Color(hex: 0x16181d)).frame(height: 28.6)
                    .modifier(SeenRing(on: item.seen.contains("title"), good: false))
                Text("글을 붙여 넣으면 핵심만 남깁니다.").font(.system(size: 13.5)).foregroundStyle(Color(hex: 0x4d525a)).frame(height: 20.25)
                Text("여기에 글을 붙여 넣으세요").font(.system(size: 13)).foregroundStyle(Color(hex: 0x9aa0a8))
                    .padding(.horizontal, 12).padding(.top, 10)
                    .frame(maxWidth: .infinity, alignment: .topLeading).frame(height: 46, alignment: .topLeading)
                    .overlay(RoundedRectangle(cornerRadius: 10).strokeBorder(Color(hex: 0xd8dbe0), lineWidth: 1))
                Text(item.label).font(.system(size: 13.5, weight: .medium)).foregroundStyle(.white)
                    .padding(.horizontal, 16).frame(height: 34)
                    .background(Color(hex: 0x16181d), in: RoundedRectangle(cornerRadius: 9))
                    .modifier(SeenRing(on: item.seen.contains("btn"), good: item.seenGood))
            }
            .padding(.top, 22).padding(.horizontal, 26).padding(.bottom, 24)
        }
        .padding(.top, 1)
    }
}

/// 마크가 보고 있는 곳(.seen): 포인트 색 테두리(바깥 5), 잘 된 것은 초록.
struct SeenRing: ViewModifier {
    let on: Bool
    let good: Bool
    func body(content: Content) -> some View {
        content.overlay(on ? RoundedRectangle(cornerRadius: 12).stroke(good ? Color(hex: 0x3f7d5a) : Color(hex: 0x7088a9), lineWidth: 1.5).padding(-5.75) : nil)
    }
}

/// 댓글: 사람의 말은 고리, 마크의 말은 찬 점으로 시작하고, 주고받는 말이 한 묶음(.cs)으로 쌓인다.
struct CommentView: View {
    let item: BenchItem
    let selected: Bool
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        let m = CommentMetrics(item: item), mark = item.by == "mark"
        let edge = mark ? Tok.hand.color(scheme) : Tok.pen.color(scheme)
        let shape = UnevenRoundedRectangle(topLeadingRadius: 5, bottomLeadingRadius: 16, bottomTrailingRadius: 16, topTrailingRadius: 16)
        HStack(alignment: .top, spacing: 8) {
            if mark { Circle().fill(Tok.hand).frame(width: 10, height: 10).padding(.top, 12).padding(.horizontal, 1) }
            else { Circle().fill(Tok.inset).overlay(Circle().strokeBorder(Tok.pen, lineWidth: 2)).frame(width: 12, height: 12).padding(.top, 11) }
            VStack(alignment: .leading, spacing: 0) {
                Text(item.text.isEmpty ? "댓글" : item.text).font(.system(size: 13.5)).lineSpacing(13.5 * 0.5 - 3.5)
                    .foregroundStyle(item.text.isEmpty ? Tok.dim : Tok.fg)
                    .padding(.horizontal, 13).padding(.vertical, 8).frame(width: m.csW - 2, height: m.cbH, alignment: .topLeading)
                ForEach(Array(item.replies.enumerated()), id: \.offset) { i, r in
                    HStack(alignment: .top, spacing: 8) {
                        if r.by == "mark" { Circle().fill(Tok.hand).frame(width: 9, height: 9).padding(.top, 6) }
                        else { Circle().strokeBorder(Tok.pen, lineWidth: 2).frame(width: 9, height: 9).padding(.top, 6) }
                        Text(r.text).font(.system(size: 13)).lineSpacing(13 * 0.5 - 3.3).foregroundStyle(Tok.fg)
                    }
                    .padding(.leading, 11).padding(.trailing, 13).padding(.top, 8).padding(.bottom, 9)
                    .frame(width: m.csW - 2, height: m.reH[i] - 1, alignment: .topLeading)
                    .overlay(alignment: .top) { Rectangle().fill(Tok.chipLine).frame(height: 1).offset(y: -1) }
                    .padding(.top, 1)
                }
            }
            .frame(width: m.csW - 2)
            .padding(1)
            .background(Tok.card, in: shape)
            .overlay(shape.strokeBorder(selected ? edge : edge.opacity(0.4).blend(Tok.chipLine.color(scheme)), lineWidth: 1))
            .background(selected ? shape.fill(mark ? Tok.handSoft : Tok.penSoft).padding(-3) : nil)
            .themeShadow(Tok.shadow, scheme)
        }
        .fixedSize()
    }
}

extension Color {
    /// 두 색을 섞는다(color-mix의 대용: 위 색의 투명도로 아래 색 위에 얹은 모습)
    func blend(_ under: Color) -> Color {
        let a = NSColor(self).usingColorSpace(.sRGB) ?? .black, b = NSColor(under).usingColorSpace(.sRGB) ?? .black
        let k = a.alphaComponent
        return Color(.sRGB, red: a.redComponent * k + b.redComponent * (1 - k), green: a.greenComponent * k + b.greenComponent * (1 - k), blue: a.blueComponent * k + b.blueComponent * (1 - k))
    }
}

/// 글(.tx): 펜 색 15/600. 마크가 끝냈다고 표시한 글은 옅어지고 앞에 손 색 체크가 붙는다.
struct NoteView: View {
    let item: BenchItem
    let selected: Bool
    @Environment(\.colorScheme) private var scheme
    var body: some View {
        HStack(spacing: 6) {
            if item.chk { Text("✓").font(.system(size: 15, weight: .bold)).foregroundStyle(Tok.hand) }
            Text(item.text.isEmpty ? "글" : item.text).font(.system(size: 15, weight: .semibold))
                .foregroundStyle(item.text.isEmpty ? Tok.dim.color(scheme) : item.chk ? Tok.pen.color(scheme).opacity(0.55).blend(Tok.muted.color(scheme)) : Tok.pen.color(scheme))
        }
        .padding(.horizontal, 5).frame(height: 26).fixedSize()
        .overlay(selected ? RoundedRectangle(cornerRadius: 6).strokeBorder(Tok.pen.color(scheme).opacity(0.55), lineWidth: 1.5) : nil)
        .overlay(item.seen.contains("sheet") ? RoundedRectangle(cornerRadius: 7).stroke(Tok.accent, lineWidth: 1.5).padding(-5.75) : nil)
    }
}

/// 도형(.shp): 감싼 것이 한 묶음이 된다. 점선(고르면 실선), 오른쪽 위에 이름.
struct ShapeView: View {
    let item: BenchItem
    let selected: Bool
    @Environment(\.colorScheme) private var scheme
    var body: some View {
        let style = StrokeStyle(lineWidth: 1.5, lineCap: .round, dash: selected ? [] : [7, 6])
        ZStack(alignment: .topTrailing) {
            Group {
                if item.form == "oval" {
                    Ellipse().fill(Tok.pen.color(scheme).opacity(0.05)).overlay(Ellipse().stroke(Tok.pen, style: style))
                } else {
                    RoundedRectangle(cornerRadius: 14).fill(Tok.pen.color(scheme).opacity(0.05)).overlay(RoundedRectangle(cornerRadius: 14).stroke(Tok.pen, style: style))
                }
            }
            .frame(width: item.w, height: item.h)
            if !item.text.isEmpty {
                Text(item.text).font(.system(size: 12.5, weight: .semibold)).foregroundStyle(Tok.pen)
                    .padding(.horizontal, 7).frame(height: 22).background(Tok.inset).fixedSize()
                    .offset(x: -18, y: -11)
            }
        }
        .frame(width: item.w, height: item.h)
        .overlay(item.seen.contains("sheet") ? RoundedRectangle(cornerRadius: 14).stroke(Tok.accent, lineWidth: 1.5).padding(-5.75) : nil)
    }
}

/// 화살표: 둘 사이가 더 벌어진 쪽으로 잇는다(옆이면 옆으로, 위아래면 위아래로). 마크의 답에서 나가는 화살표는 점에서 시작한다.
struct Links: View {
    let state: BenchState
    var draft: (CGPoint, CGPoint)?
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        Canvas { ctx, _ in
            for c in state.conns {
                guard let A = state.items[c.a], let B = state.items[c.b], !A.pinned, !B.pinned else { continue }
                let hand = c.by == "mark"
                let col = (hand ? Tok.hand : Tok.pen).color(scheme)
                var a = Bench.box(A), b = Bench.box(B)
                if c.part, A.kind == .comment {
                    let m = CommentMetrics(item: A)
                    a = CGRect(x: A.x + 20 + 1, y: A.y + 1 + m.cbH, width: m.csW - 2, height: m.reH.first ?? 38)
                } else if A.kind == .comment { a.size.height = min(a.height, 36) }
                var rowHit = false
                if let r = c.row { let rr = B.rowRect(r); b = CGRect(x: B.x, y: B.y + rr.minY, width: b.width, height: rr.height); rowHit = true }
                if let sp = c.spot, let r = B.spot(sp) { b = CGRect(x: B.x + r.minX, y: B.y + r.minY, width: r.width, height: r.height); rowHit = true }
                let ax = a.midX, ay = a.midY, bx = b.midX, by = b.midY
                let gapX = max(b.minX - a.maxX, a.minX - b.maxX), gapY = max(b.minY - a.maxY, a.minY - b.maxY)
                var path = Path(), p: CGPoint, q: CGPoint
                if rowHit || gapX >= gapY {
                    p = bx > ax ? CGPoint(x: a.maxX + 3, y: ay) : CGPoint(x: a.minX - 3, y: ay)
                    q = bx > ax ? CGPoint(x: b.minX - 7, y: by) : CGPoint(x: b.maxX + 7, y: by)
                    let bend = max(30, abs(q.x - p.x) / 2) * (bx > ax ? 1 : -1)
                    path.move(to: p); path.addCurve(to: q, control1: CGPoint(x: p.x + bend, y: p.y), control2: CGPoint(x: q.x - bend, y: q.y))
                } else {
                    let qx = min(max(ax, b.minX + min(18, b.width / 2)), b.maxX - min(18, b.width / 2))
                    p = by > ay ? CGPoint(x: ax, y: a.maxY + 3) : CGPoint(x: ax, y: a.minY - 3)
                    q = by > ay ? CGPoint(x: qx, y: b.minY - 7) : CGPoint(x: qx, y: b.maxY + 7)
                    let my = (p.y + q.y) / 2
                    path.move(to: p); path.addCurve(to: q, control1: CGPoint(x: p.x, y: my), control2: CGPoint(x: q.x, y: my))
                }
                ctx.stroke(path, with: .color(col), style: StrokeStyle(lineWidth: 1.6, lineCap: .round))
                arrow(ctx, path: path, at: q, color: col)
                if hand && c.part { ctx.fill(Path(ellipseIn: CGRect(x: p.x - 1.8, y: p.y - 1.8, width: 3.6, height: 3.6)), with: .color(col)) }
                if !c.label.isEmpty {
                    let mid = CGPoint(x: (p.x + q.x) / 2, y: (p.y + q.y) / 2 - 9)
                    ctx.draw(Text(c.label).font(.system(size: 12, weight: .semibold)).foregroundStyle(col), at: mid)
                }
            }
            if let d = draft {
                var path = Path(); path.move(to: d.0); path.addLine(to: d.1)
                let col = Tok.pen.color(scheme)
                ctx.stroke(path, with: .color(col), style: StrokeStyle(lineWidth: 1.6, lineCap: .round, dash: [4, 5]))
                arrow(ctx, path: path, at: d.1, color: col)
            }
        }
        .frame(width: 6000, height: 3000)
    }

    /// 화살촉: 끝의 접선 방향으로 연 꺾쇠(10 상자의 M1.5,1.5 L8.5,5 L1.5,8.5를 0.7배)
    private func arrow(_ ctx: GraphicsContext, path: Path, at q: CGPoint, color: Color) {
        let tail = path.trimmedPath(from: 0.97, to: 1).boundingRect
        var dx = q.x - (tail.minX == q.x ? tail.maxX : tail.minX), dy = q.y - (tail.minY == q.y ? tail.maxY : tail.minY)
        let l = max(0.001, hypot(dx, dy)); dx /= l; dy /= l
        let k = 0.7, back = 7 * k, side = 3.5 * k
        var p = Path()
        let tip = CGPoint(x: q.x, y: q.y)
        p.move(to: CGPoint(x: tip.x - dx * back - dy * side, y: tip.y - dy * back + dx * side))
        p.addLine(to: tip)
        p.addLine(to: CGPoint(x: tip.x - dx * back + dy * side, y: tip.y - dy * back - dx * side))
        ctx.stroke(p, with: .color(color), style: StrokeStyle(lineWidth: 1.6 * k / k, lineCap: .round, lineJoin: .round))
    }
}

/// 도구 줄: 선택, 댓글, 화살표, 글, 네모, 원 | 되돌리기 | 축소, 비율, 확대, 전체 보기.
struct ToolBar: View {
    let model: ZoomModel
    let cam: BenchCam
    let size: CGSize
    @Environment(\.colorScheme) private var scheme
    static let tools: [(String, String, String)] = [("select", "선택", "V"), ("comment", "댓글: 어떤 것 위에서 누르면 그것을 가리킨다", "C"), ("link", "화살표: 끌어서 잇거나 가리킨다", "L"), ("text", "글", "T"), ("shape", "네모: 감싼 것이 한 묶음이 된다", "R"), ("oval", "원: 감싼 것이 한 묶음이 된다", "O")]

    var body: some View {
        HStack(spacing: 2) {
            ForEach(Self.tools, id: \.0) { t in
                let on = model.bench.tool == t.0, pen = t.0 != "select"
                button(t.0, on: on, pen: pen, help: "\(t.1) (\(t.2))") { model.bench.tool = t.0 }
            }
            gap
            button("undo", on: false, pen: false, help: "되돌리기 (⌘Z)") { model.bench.undo() }
            gap
            button("minus", on: false, pen: false, help: "축소") { model.benchZoom(0.8, size: size) }
            Text("\(Int((cam.s * 100).rounded()))%").font(.system(size: 12).monospacedDigit()).foregroundStyle(Tok.muted).frame(minWidth: 42)
            button("plus", on: false, pen: false, help: "확대") { model.benchZoom(1.25, size: size) }
            button("fit", on: false, pen: false, help: "전체 보기") { model.benchFit(size: size) }
        }
        .padding(4)
        .background(Tok.card, in: RoundedRectangle(cornerRadius: 14))
        .overlay(RoundedRectangle(cornerRadius: 14).strokeBorder(Tok.chipLine, lineWidth: 1))
        .themeShadow(Tok.shadow, scheme)
        .fixedSize()
    }

    private var gap: some View { Rectangle().fill(Tok.chipLine).frame(width: 1, height: 20).padding(.horizontal, 5) }

    private func button(_ icon: String, on: Bool, pen: Bool, help: String, _ action: @escaping () -> Void) -> some View {
        Button(action: action) {
            SVGIcon(d: WinIcon.d(icon)).frame(width: 17, height: 17)
                .foregroundStyle(on ? (pen ? Tok.pen : Tok.accentText) : Tok.sub)
                .frame(width: 34, height: 34)
                .background(on ? (pen ? Tok.penSoft.color(scheme) : Tok.accent.color(scheme).opacity(0.2)) : .clear, in: RoundedRectangle(cornerRadius: 10))
                .contentShape(Rectangle())
        }
        .buttonStyle(HoverRowStyle())
        .help(help)
        .accessibilityLabel(help)
    }
}

/// 글을 고치는 자리: 두 번 누르거나 새로 놓은 댓글·글·도형 이름 위에 글 상자가 뜬다. Enter로 끝내고, 한글 조합 중의 Enter는 조합을 끝낸다.
struct EditField: View {
    let model: ZoomModel
    let state: BenchState
    let cam: BenchCam
    @State private var text = ""
    @FocusState private var focused: Bool

    var body: some View {
        if let id = model.bench.editing, let it = state.items[id] {
            let k = cam.s
            let origin: CGPoint = {
                switch it.kind {
                case .comment: return CGPoint(x: cam.x + (it.x + 21 + 13) * k, y: cam.y + (it.y + 1 + 8) * k)
                case .shape: return CGPoint(x: cam.x + (it.x + it.w - 18 - 120) * k, y: cam.y + (it.y - 11) * k)
                default: return CGPoint(x: cam.x + (it.x + 5) * k, y: cam.y + (it.y + 2) * k)
                }
            }()
            TextField(it.kind == .comment ? "댓글" : it.kind == .text ? "글" : "이름", text: $text, axis: .vertical)
                .textFieldStyle(.plain)
                .font(.system(size: (it.kind == .comment ? 13.5 : it.kind == .text ? 15 : 12.5) * k, weight: it.kind == .comment ? .regular : .semibold))
                .foregroundStyle(it.kind == .comment ? Tok.fg : Tok.pen)
                .frame(width: (it.kind == .comment ? 234 : it.kind == .shape ? 120 : 310) * k, alignment: .leading)
                .padding(4)
                .background(Tok.card, in: RoundedRectangle(cornerRadius: 6))
                .offset(x: origin.x - 4, y: origin.y - 4)
                .focused($focused)
                .onAppear { text = it.text; focused = true }
                .onSubmit { model.benchCommit(id, text) }
                .onKeyPress(.escape) { model.benchCommit(id, text); return .handled }
                .onChange(of: focused) { _, f in if !f { model.benchCommit(id, text) } }
        }
    }
}

/// 날아다니는 작은 마크와 캔버스 쪽 물음. 창 전체 좌표에 그린다(받침의 레일 마크 자리에서 갈라져 나와 작업대로 간다).
struct Flyer: View {
    let model: ZoomModel
    let size: CGSize
    let now: Date
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        let t = now.timeIntervalSinceReferenceDate
        if let pane = model.benchRect(size), let run = model.benchRun, let script = model.liveScript {
            let s = model.bench.state(run: run, now: t, size: pane.size)
            let outT = min(1, max(0, (t - s.flyOutAt) / 0.35))
            let outE = Bench.out.value(at: outT)
            let shown = s.flyOut ? outE : 1 - outE
            if shown > 0.001 {
                let p = position(s, at: t, pane: pane)
                let moving = t - s.flyAt < 0.74 && s.flyHow == "fly"
                let lift = moving ? sin(min(1, (t - s.flyAt) / 0.72) * .pi) : 0
                let tilt = moving && t - s.flyAt < 0.7 ? (flyDirection(s, pane: pane, at: t) ? 9.0 : -9.0) : 0
                let peck = s.pecks.compactMap { pk -> Double? in let d = t - pk; return d >= 0 && d < 0.9 ? d : nil }.first
                let pk = peck.map { d -> Double in let ph = d.truncatingRemainder(dividingBy: 0.3) / 0.3; return ph < 0.45 ? ph / 0.45 : (1 - ph) / 0.55 } ?? 0
                ZStack(alignment: .topLeading) {
                    // 바닥의 그림자(옮겨 가는 동안만 짙어진다)
                    Ellipse().fill(Tok.fg).frame(width: 40 * 0.58, height: 4).blur(radius: 4)
                        .opacity(moving ? 0.07 : 0).scaleEffect(moving ? 1.3 : 1)
                        .offset(x: 40 * 0.21, y: 40 * 0.96)
                    CreatureView(mood: script.mood(at: t - run.start), seed: 5, clock: t,
                                 drive: { c, n in Flyer.drive(c, s: s, script: script, start: run.start, now: n) }, driveStart: run.start)
                        .frame(width: 40, height: 40)
                        .rotationEffect(.degrees(tilt * (moving ? 1 : 0) + 10 * pk))
                        .offset(x: 4 * pk, y: 7 * pk - 16 * lift)
                        .scaleEffect(1 + 0.07 * lift)
                    if s.asking {
                        AskBubble(model: model, at: t - s.askAt, left: p.x + 20 + 290 > pane.maxX && p.x + 20 - 290 > pane.minX - 60)
                            .offset(x: 20, y: 20)
                    }
                }
                .opacity(shown)
                .scaleEffect(0.4 + 0.6 * shown, anchor: .center)
                .frame(width: 40, height: 40, alignment: .topLeading)
                .offset(x: p.x, y: p.y)
            }
        }
    }

    /// 작은 마크의 자리(왼쪽 위): 받침의 레일 마크 자리, 또는 캔버스의 한 점(캔버스 가장자리 안 4에 걸린다). 날아가는 동안은 그 사이(.72초).
    func position(_ s: BenchState, at t: Double, pane: CGRect) -> CGPoint {
        let to = spot(s, s.flyTo, at: t, pane: pane)
        guard s.flyHow == "fly", t - s.flyAt < 0.72 else { return to }
        let from = spot(s, s.flyFrom, at: t, pane: pane)
        let e = Bench.flyCurve.value(at: max(0, (t - s.flyAt) / 0.72))
        return CGPoint(x: from.x + (to.x - from.x) * e, y: from.y + (to.y - from.y) * e)
    }
    func flyDirection(_ s: BenchState, pane: CGRect, at t: Double) -> Bool {
        spot(s, s.flyTo, at: t, pane: pane).x > spot(s, s.flyFrom, at: t, pane: pane).x
    }
    func spot(_ s: BenchState, _ f: FlySpot, at t: Double, pane: CGRect) -> CGPoint {
        let m = model.metrics(size)
        switch f {
        case .home where m.mini:
            return CGPoint(x: 42 - 20, y: size.height - 84 + 8 + 27 - 20)
        case .home:
            let cx = m.columnX + ChatMetrics.rail / 2, cy = m.columnTop + model.viewport(size) + 8 + ChatMetrics.mark / 2
            return CGPoint(x: cx - 20, y: cy - 20)
        case .at(let id, let part, let dx, let dy):
            let cam = Bench.camera(s, at: t)
            var wx: Double, wy: Double
            if id.hasPrefix("label"), let i = Int(id.dropFirst(5)) { wx = Bench.frameX + Double(i) * Bench.frameW; wy = Bench.frameY - 86 }
            else if let it = s.items[id] {
                wx = it.x; wy = it.y
                if let r = it.spot(part) { wx += r.minX; wy += r.minY }
                else if part.hasPrefix("row"), let i = Int(part.dropFirst(3)) { wy += it.rowRect(i).minY }
            } else { return spot(s, .home, at: t, pane: pane) }
            let x = pane.minX + cam.x + (wx + dx) * cam.s, y = pane.minY + cam.y + (wy + dy) * cam.s
            return CGPoint(x: min(max(x - 20, pane.minX + 4), pane.maxX - 44), y: min(max(y - 20, pane.minY + 4), pane.maxY - 44))
        }
    }

    /// 작은 마크의 몸짓: 레일 마크와 같은 기분(시각표), 살피는 곳 쪽으로 보기, 깜빡임, 단추를 고친 뒤 폴짝.
    static func drive(_ c: CreatureModel, s: BenchState, script: LiveScript, start: Double, now: Double) {
        var events: [(Double, (CreatureModel, Double) -> Void)] = []
        for (t, m) in script.moods { events.append((start + t, { $0.feel(m, at: $1) })) }
        for (t, g) in s.gazes { events.append((t, { $0.gazeAt(g, at: $1) })) }
        for t in s.blinks { events.append((t, { $0.blinkNow(at: $1) })) }
        for t in s.hops { events.append((t, { $0.hop(at: $1) })) }
        for (t, apply) in events.sorted(by: { $0.0 < $1.0 }) where t <= now {
            c.advance(to: t)
            apply(c, t)
        }
    }
}

extension Bench {
    static let out = UnitCurve.bezier(startControlPoint: UnitPoint(x: 0.2, y: 0.8), endControlPoint: UnitPoint(x: 0.2, y: 1))
    static let flyCurve = UnitCurve.bezier(startControlPoint: UnitPoint(x: 0.5, y: 0), endControlPoint: UnitPoint(x: 0.2, y: 1))
}

/// 캔버스 쪽 물음: 마크에서 나오는 영역. 테두리가 마크를 지나고 마크가 모서리에 걸친다. 답은 그 자리에서 고른다(받침에서도 같은 물음).
struct AskBubble: View {
    let model: ZoomModel
    let at: Double
    let left: Bool
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        let p = Bench.glide.value(at: min(1, max(0, at / 0.34)))
        let shape = UnevenRoundedRectangle(topLeadingRadius: left ? 18 : 4, bottomLeadingRadius: 18, bottomTrailingRadius: 18, topTrailingRadius: left ? 4 : 18)
        VStack(alignment: .leading, spacing: 12) {
            Text(Scenario.ask).font(.system(size: 13.5)).lineSpacing(13.5 * 0.5 - 3.5).foregroundStyle(Tok.fg).fixedSize(horizontal: false, vertical: true)
            HStack(spacing: 8) {
                ForEach(Array(Scenario.askPick.options.enumerated()), id: \.offset) { i, o in
                    Button { model.answerLive(choice: i, label: o.0, fromCanvas: true) } label: {
                        Text(o.0).font(.system(size: 13, weight: .medium)).foregroundStyle(i == 0 ? Tok.goFg : Tok.fg)
                            .padding(.horizontal, 13).frame(height: 32)
                            .background(i == 0 ? Tok.go : ThemeColor(light: .clear, dark: .clear), in: RoundedRectangle(cornerRadius: 9))
                            .overlay(RoundedRectangle(cornerRadius: 9).strokeBorder(i == 0 ? .clear : Tok.chipLine.color(scheme), lineWidth: 1))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        // 안쪽 여백에 테두리(1.5)를 더한다(시안은 border-box 276)
        .padding(.top, 18.5).padding(.bottom, 15.5).padding(.leading, left ? 17.5 : 31.5).padding(.trailing, left ? 31.5 : 17.5)
        .frame(width: 276, alignment: .leading)
        .background(Tok.card, in: shape)
        .overlay(shape.strokeBorder(Tok.sand.color(scheme).opacity(0.7).blend(Tok.chipLine.color(scheme)), lineWidth: 1.5))
        .themeShadow(Tok.lift, scheme)
        .mask(alignment: left ? .topTrailing : .topLeading) { Rectangle().frame(width: 276 * p).frame(maxHeight: .infinity).scaleEffect(y: p, anchor: .top) }
        .opacity(p)
        .offset(x: left ? -276 : 0)
    }
}
