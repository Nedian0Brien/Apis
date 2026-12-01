import SwiftUI

#if APIS_DEMO

/// 날아다니는 작은 마크와 캔버스 쪽 물음. 창 전체 좌표에 그린다(받침의 레일 마크 자리에서 갈라져 나와 작업대로 간다).
struct Flyer: View {
    let model: ZoomModel
    let size: CGSize
    let now: Date
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        let t = now.timeIntervalSinceReferenceDate
        if let pane = model.benchRect(size), let run = model.benchRun, let script = model.demoScript {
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
    static func drive(_ c: CreatureModel, s: BenchState, script: DemoScript, start: Double, now: Double) {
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
                    Button { model.answerDemo(choice: i, label: o.0, fromCanvas: true) } label: {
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

#endif
