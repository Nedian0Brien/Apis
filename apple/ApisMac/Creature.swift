import AppKit
import SwiftUI

// 살아 있는 마크의 몸짓. 기준: design `works/2026-11-apis-logo/mark-alive.html`의 `.cr` 스타일과 creature·feel·fidget·idle.
// 모든 움직임은 시각의 함수다. 난수는 마크마다 씨앗을 정해 같은 시각을 찍으면 같은 모습이 된다(-marktime).

/// 몸짓(시안의 MOODS). 마크의 상태, 눈 자리 글자, 눈이 쉬는 자리를 정한다.
enum Mood: String, Sendable, CaseIterable {
    case sleep, awake, prep, listen, think, work, speak, ask, done, fail

    var state: MarkState {
        switch self {
        case .sleep, .awake, .think, .speak: .idle
        case .listen: .listening
        case .work, .prep: .running
        case .ask: .needsInput
        case .done: .done
        case .fail: .failed
        }
    }
    var glyph: Glyph? {
        switch self {
        case .sleep: .zzz
        case .speak: .dots
        case .ask: .question
        case .fail: .bang
        default: nil
        }
    }
    /// 눈이 쉬는 자리(그림 단위)
    var gaze: CGSize {
        switch self {
        case .sleep: CGSize(width: 0, height: 12)
        case .listen: CGSize(width: 26, height: 13)
        case .think: CGSize(width: 0, height: -18)
        case .work: CGSize(width: 0, height: 14)
        case .ask: CGSize(width: 20, height: 10)
        case .fail: CGSize(width: 0, height: 13)
        default: .zero
        }
    }
    var name: String {
        switch self {
        case .sleep: "자는 중"; case .awake: "깨어 있음"; case .prep: "준비 중"; case .listen: "듣는 중"; case .think: "생각하는 중"; case .work: "일하는 중"
        case .speak: "말하는 중"; case .ask: "물어볼 것이 있음"; case .done: "마침"; case .fail: "실패"
        }
    }
    /// 상태만 주어졌을 때의 몸짓(대화 줄 끝, 칸반 카드)
    static func of(_ s: MarkState) -> Mood {
        switch s {
        case .idle: .awake
        case .listening: .listen
        case .running: .work
        case .needsInput: .ask
        case .done: .done
        case .failed: .fail
        }
    }
}

enum Glyph: Sendable { case zzz, dots, question, bang }

/// 시안의 @keyframes(mark-alive.html). 값의 단위는 시안 그대로다: mk는 마크 크기의 비율, 그 밖은 px 또는 도.
enum MarkMotion {
    static let rise = Track([(0, 0), (0.18, 0.96), (0.58, 0), (1, 0)], .easeInOut)
    /// 준비 중: 빛이 한 면씩 돈다(상태 모션 시안의 sweep, 1.5초, linear)
    static let sweep = Track([(0, 0), (0.07, 0.96), (0.52, 0), (1, 0)], .linear)
    /// 채팅 모션 시안의 부드러운 멎음(--soft)
    static let soft = CubicBezier(0.2, 0.8, 0.2, 1)
    /// 줄이 놓일 때 한 번 움츠렸다 편다(채팅 모션 시안의 settle, 0.6초)
    static let settle = Track([(0, 1), (0.35, 0.93), (1, 1)], soft)
    /// 받은 것을 삼킨다(입력 영역 시안의 gulp: .54초)
    static let gulp = Track([(0, 1), (0.34, 1.16), (0.70, 0.96), (1, 1)], CubicBezier(0.22, 1, 0.36, 1))
    static let corepulse = Track([([0, 1], 0.72), ([0.5], 1)], .easeInOut)
    static let breathe = Track([([0, 1], 0.06), ([0.5], 0.5)], .easeInOut)
    static let hear = Track([([0, 1], 0.25), ([0.5], 0.85)], .easeInOut)
    static let glint = Track([(0, 0), (0.28, 0.8), (1, 0)], .linear)
    static let tick = Track([(0, 1), (1, 0.6)], .easeOut)
    static let hopY = Track([(0, 0), (0.38, -0.1), (1, 0)], CubicBezier(0.22, 1, 0.36, 1))
    static let hopS = Track([(0, 0.95), (0.38, 1.08), (1, 1)], CubicBezier(0.22, 1, 0.36, 1))
    static let breath = Track([([0, 1], 1), ([0.5], 1.1)], .easeInOut)
    static let muse = Track([(0, -5), (1, 5)], .easeInOut)
    static let ponderX = Track([(0, -13), (1, 13)], .easeInOut)
    static let swell = Track([([0, 0.76, 1], 0), ([0.08, 0.68], 0.105), ([0.16, 0.60], 0.377), ([0.24, 0.52], 0.701), ([0.32, 0.44], 0.94), ([0.38], 1)], .linear)
    static let swellglow = Track([([0, 0.76, 1], 0), ([0.08, 0.68], 0.09), ([0.16, 0.60], 0.34), ([0.24, 0.52], 0.63), ([0.32, 0.44], 0.85), ([0.38], 0.9)], .linear)
    static let bob = Track([([0, 1], 0), ([0.5], -0.055)], .easeInOut)
    static let heyEase = CubicBezier(0.34, 1.3, 0.64, 1)
    static let heyY = Track([([0, 0.62, 1], 0), ([0.70], -0.12), ([0.80], 0)], heyEase)
    static let heyR = Track([([0, 0.62, 1], 0), ([0.70], -8), ([0.80], 7), ([0.90], -3)], heyEase)
    static let winceX = Track([(0, 0), (0.2, -0.07), (0.4, 0.07), (0.6, -0.05), (1, 0)], .ease)
    static let winceY = Track([(0, 0), (1, 0.06)], .ease)
    static let winceR = Track([(0, 0), (0.6, -4), (1, -8)], .ease)
    static let dozeS = Track([([0, 1], 0.95), ([0.5], 0.99)], .easeInOut)
    static let dozeY = Track([([0, 1], 0.02), ([0.5], 0)], .easeInOut)
    static let sayY = Track([([0, 0.6, 1], 0), ([0.3], -0.05)], .easeInOut)
    static let sayO = Track([([0, 0.6, 1], 0.55), ([0.3], 1)], .easeInOut)
    static let snoreO = Track([([0, 1], 0.45), ([0.5], 1)], .easeInOut)
    static let snoreY = Track([([0, 1], 0), ([0.5], -0.1)], .easeInOut)
    static let wonder = Track([([0, 0.62, 1], 0), ([0.72], -12), ([0.84], 10)], .easeInOut)
    static let dreamO = Track([(0, 0), (0.18, 0.85), (0.70, 0.5), (1, 0)], .easeOut)
    static let dreamP = Track([(0, 0), (1, 1)], .easeOut)
    static let bodyEase = CubicBezier(0.34, 1.36, 0.64, 1)
    static let tiltEase = CubicBezier(0.34, 1.5, 0.64, 1)
}

/// 한 시각의 몸짓 결과.
struct CreaturePose {
    var frame = MarkFrame()
    var offset = CGSize.zero        // 몸의 자리(pt)
    var rotation = 0.0              // 기울기(도)
    var scale = 1.0
    var opacity = 1.0
    var glyph: Glyph? = nil
    var glyphOpacity = 0.0, glyphScale = 0.3, glyphRotation = 0.0
    var dots: [(y: Double, o: Double)] = Array(repeating: (0, 0.55), count: 3)
    var snore: [(y: Double, o: Double)] = Array(repeating: (0, 0.45), count: 3)
    var capOpacity = 0.0, capShift = CGSize(width: 0.06, height: -0.46), capRotation = -18.0
    var dream: [(o: Double, x: Double, y: Double, s: Double, r: Double)] = Array(repeating: (0, 0, 0, 0.55, -8), count: 3)
}

/// 마크 하나의 몸짓 상태. 시각을 넘겨받아 그때까지의 두리번거림·깜빡임·갸웃을 정해 둔다.
@MainActor
final class CreatureModel {
    private(set) var mood: Mood
    private(set) var prev: Mood
    private(set) var moodAt: Double
    let desync: (off: Double, rate: Double)
    private var rng: SeededRandom
    private var gx: Tween, gy: Tween, tilt: Tween
    private var blinks: [Double] = [], nods: [Double] = [], ticks: [Double] = []
    private var timers: [(Double, (CreatureModel, Double) -> Void)] = []
    private var nextIdle: Double
    private var hopAt = -100.0, glintAt = -100.0, winceAt = -100.0
    private var started = false
    /// 벌어짐(채팅 모션 시안의 Mark): 안쪽 꼭짓점마다의 스프링, 그려지는 도구 그림, 움츠림
    private var vertex: [Spring] = (0..<6).map { _ in Spring(start: -100, from: 0) }
    private(set) var tool: String?
    /// 지금 펼치려는 도구(닫는 중이면 nil). 그림(tool)은 닫히는 동안 남는다
    private(set) var wanted: String?
    private var toolAt = -100.0, settleAt = -100.0, gulpAt = -100.0
    /// 받침이 마크 아래에 있다(새 티켓 화면: 마크가 받침 위 경계에 걸터앉는다). 들을 때 아래를 보고 아래 두 면이 반짝인다.
    /// 아니면 받침은 오른쪽 아래에 있다(대화 화면: 마크가 받침의 왼쪽 위에 선다)
    var listenBelow = false
    /// 크게 그린 마크(새 티켓 화면): 같은 몸짓이 크게 보이므로 쉬는 동안의 두리번거림을 드물고 작게 한다.
    /// 글자 반응은 펄스 대신 쌓였다 가라앉는 힘이다: 글자마다 작은 힘이 더해져 빛과 기울임이 부드럽게 오르고 천천히 가라앉는다.
    /// 천천히 치면 글자마다 은은히, 빨리 치면 밝게 머문 채 잔물결만 인다(사용자 결정 2026-12-06)
    var calm = false
    /// 들은 힘(0~1): 최근 글자들의 힘을 더해 부드럽게 포화시킨다
    private func heard(at t: Double) -> Double {
        var e = 0.0
        for k in ticks where k <= t {
            let d = t - k
            e += 0.35 * (d < 0.08 ? { let x = d / 0.08; return x * x * (3 - 2 * x) }() : exp(-(d - 0.08) / 0.45))
        }
        return 1 - exp(-e)
    }
    private var amp: Double { calm ? 0.5 : 1 }
    private func gaze(of m: Mood) -> CGSize { m == .listen && listenBelow ? CGSize(width: 0, height: 24) : m.gaze }

    /// 도구를 쓰기 시작한다: 안쪽 여섯 꼭짓점이 시계 방향 차례(42ms)로 벌어지고 도구 그림이 선으로 그려진다.
    func unfurl(_ icon: String, at t: Double) {
        tool = icon; wanted = icon; toolAt = t
        for k in 0..<6 { vertex[k].goals.removeAll { $0.0 > t }; vertex[k].goals.append((t + Double(k) * 0.042, 1)) }
    }
    /// 도구가 끝났다: 거꾸로 차례로 닫힌다.
    func furl(at t: Double) {
        wanted = nil
        // 아직 시작하지 않은 벌어짐은 거둔다(시안의 go가 걸어 둔 타이머를 지운다)
        for k in 0..<6 { vertex[k].goals.removeAll { $0.0 > t } }
        for order in 0..<6 { vertex[5 - order].goals.append((t + Double(order) * 0.042, 0)) }
    }
    /// 마지막으로 닫는 중인지(도구가 같은 이름으로 다시 시작될 때 다시 벌어지게).
    var isClosing: Bool { vertex.first?.goals.last?.1 == 0 }
    /// 대화 줄에 줄이 놓였다: 한 번 움츠렸다 편다.
    func settle(at t: Double) { settleAt = t }
    /// 한 곳을 본다(커진 마크에서 고른 면 쪽).
    func gazeAt(_ p: CGSize, at t: Double) { look(p.width, p.height, t) }
    /// 받은 것을 삼킨다: 한 번 부푼다.
    func gulp(at t: Double) { gulpAt = t }
    /// 글자가 하나 들어왔다(입력 영역 시안의 input): 받침 쪽을 보고, 한 번 끄덕이고(.15초), 받침 쪽 면이 반짝인다(.26초).
    func keystroke(at t: Double) {
        let g = gaze(of: .listen)
        look(g.width, g.height, t)
        if calm { ticks.append(t); return }
        nods.append(t); ticks.append(t)
    }
    /// 폴짝 뛴다(잠에서 깰 때).
    func hop(at t: Double) { hopAt = t }
    /// 포인터가 올라온 쪽을 한 번 본다(16 떨어진 곳)과 고개를 그쪽으로 갸웃(.52초). nil이면 앞을 본다.
    func notice(_ d: CGSize?, at t: Double) {
        guard let d else { look(0, 0, t); return }
        let far = max(1, (d.width * d.width + d.height * d.height).squareRoot())
        look(d.width / far * 16, d.height / far * 16, t)
        tiltFor(d.width < 0 ? -6 : 6, 520, t)
    }

    /// announce: 처음 몸짓도 바꾼 때처럼 한 번의 몸짓(마침의 폴짝·훑는 빛, 실패의 움찔)을 한다.
    private let announce: Bool

    init(mood: Mood, seed: UInt64 = 1, desync: Bool = false, announce: Bool = false, at t: Double = 0) {
        self.announce = announce
        var r = SeededRandom(seed: seed)
        self.desync = desync ? (r.between(0, 6), r.between(0.86, 1.14)) : (0, 1)
        self.rng = r
        self.mood = mood; self.prev = mood; self.moodAt = t
        gx = Tween(from: mood.gaze.width, to: mood.gaze.width, start: t, duration: 0, ease: MarkMotion.tiltEase)
        gy = Tween(from: mood.gaze.height, to: mood.gaze.height, start: t, duration: 0, ease: MarkMotion.tiltEase)
        tilt = Tween(from: 0, to: 0, start: t, duration: 0, ease: MarkMotion.tiltEase)
        nextIdle = t + 1.4
    }

    // MARK: 시안의 look, glance, blink, tilt, feel
    private func look(_ x: Double, _ y: Double, _ t: Double) {
        gx = Tween(from: gx.value(t), to: x, start: t, duration: 0.24, ease: MarkMotion.tiltEase)
        gy = Tween(from: gy.value(t), to: y, start: t, duration: 0.24, ease: MarkMotion.tiltEase)
    }
    private func glance(_ deg: Double, _ far: Double, _ t: Double) {
        let a = deg * Double.pi / 180
        look(cos(a) * far, sin(a) * far, t)
    }
    private func blink(_ t: Double) { blinks.append(t) }
    /// 바로 깜빡인다(작업대의 작은 마크가 살필 때)
    func blinkNow(at t: Double) { blink(t) }
    private func setTilt(_ deg: Double, _ t: Double) { tilt = Tween(from: tilt.value(t), to: deg, start: t, duration: 0.42, ease: MarkMotion.tiltEase) }
    private func tiltFor(_ deg: Double, _ ms: Double, _ t: Double) {
        setTilt(deg, t)
        timers.append((t + ms / 1000, { m, at in m.setTilt(0, at) }))
    }

    /// 몸짓을 바꾼다(시안의 feel). quiet면 마침의 폴짝과 훑는 빛을 하지 않는다.
    func feel(_ m: Mood, at t: Double, quiet: Bool = false) {
        prev = mood; mood = m; moodAt = t
        setTilt(0, t)
        let g = gaze(of: m)
        look(g.width, g.height, t)
        if m == .done && !quiet { hopAt = t; glintAt = t }
        if m == .fail { winceAt = t }
    }

    /// 시각 t까지 정해 둔 일을 돌린다(시안의 idle 순환과 setTimeout).
    func advance(to t: Double) {
        if !started { started = true; feel(mood, at: moodAt, quiet: !announce); prev = mood }
        timers.sort { $0.0 < $1.0 }
        while let first = timers.first, first.0 <= t { timers.removeFirst(); first.1(self, first.0) }
        while nextIdle <= t {
            let at = nextIdle
            idle(at)
            nextIdle = at + rng.between(1.4, 3.2) * (calm ? 2 : 1)
            timers.sort { $0.0 < $1.0 }
            while let first = timers.first, first.0 <= min(t, nextIdle) { timers.removeFirst(); first.1(self, first.0) }
        }
        let horizon = t - 2
        blinks.removeAll { $0 < horizon }; nods.removeAll { $0 < horizon }; ticks.removeAll { $0 < horizon }
    }

    private func idle(_ t: Double) {
        switch mood {
        case .awake, .done: fidget(t)
        case .work:
            look(rng.between(-12, 12), rng.between(10, 16), t)
            if rng.next() < 0.3 { blink(t) }
        case .sleep:
            if rng.next() < 0.25 { look(rng.between(-3, 3), 12, t) }
        default:
            if mood != .listen && mood.glyph == nil { blink(t) }
        }
    }

    private func fidget(_ t: Double) {
        let roll = rng.next(), side = rng.next() < 0.5 ? 180.0 : 0
        if roll < 0.2 { blink(t); return }
        if roll < 0.62 {
            glance(side + rng.between(-30, 20), 27 * amp, t)
            let back = side + 180 + rng.between(-20, 30), far = 27 * amp
            timers.append((t + 0.56, { m, at in m.blink(at); m.glance(back, far, at) }))
            timers.append((t + 1.28, { m, at in if m.mood == .awake || m.mood == .done { m.look(0, 0, at) } }))
            return
        }
        if roll < 0.86 {
            glance(rng.between(-150, -30), 24 * amp, t)
            tiltFor((side != 0 ? -7 : 7) * amp, 760, t)
            timers.append((t + 0.9, { m, at in if m.mood == .awake || m.mood == .done { m.look(0, 0, at) } }))
            return
        }
        tiltFor((side != 0 ? -8 : 8) * amp, 620, t)
        blink(t)
    }

    // MARK: 한 시각의 모습
    func pose(at t: Double, mk: Double) -> CreaturePose {
        advance(to: t)
        var p = CreaturePose()
        let m = mood, since = t - moodAt
        let loop = since * desync.rate + desync.off            // 되풀이하는 몸짓의 시각(저마다의 박자)
        p.frame.state = m.state

        // 몸: 기울기(전환), 끄덕임, 실패의 떨군 자세, 잠의 흐림. 몸짓 애니메이션이 돌면 그 값이 덮는다.
        p.rotation = tilt.value(t)
        let nodOn = nods.contains { t >= $0 && t < $0 + 0.15 }
        let nodLast = nods.last { $0 <= t }
        if let n = nodLast {
            let on = Tween(from: 0, to: 0.03 * amp * mk, start: n, duration: 0.3, ease: MarkMotion.bodyEase).value(t)
            p.offset.height = nodOn ? on : Tween(from: on, to: 0, start: n + 0.15, duration: 0.3, ease: MarkMotion.bodyEase).value(t)
        }
        // 큰 마크: 들은 만큼 받침 쪽으로 살짝 숙인다(끄덕임 대신)
        if calm { p.offset.height += 0.022 * mk * heard(at: t) }
        p.opacity = Tween(from: prev == .sleep ? 0.78 : 1, to: m == .sleep ? 0.78 : 1, start: moodAt, duration: 0.5, ease: .ease).value(t)
        switch m {
        case .speak: p.offset.height = MarkMotion.bob.value(Timing(duration: 1.2).progress(loop)) * mk
        case .work: p.offset.height = MarkMotion.bob.value(Timing(duration: 0.62).progress(loop)) * mk
        case .think: p.rotation = MarkMotion.muse.value(Timing(duration: 3.2, alternate: true).progress(loop))
        case .ask:
            let q = Timing(duration: 2.8).progress(loop)
            p.offset.height = MarkMotion.heyY.value(q) * mk; p.rotation = MarkMotion.heyR.value(q)
        case .sleep:
            let q = Timing(duration: 5.4).progress(loop)
            p.scale = MarkMotion.dozeS.value(q); p.offset.height = MarkMotion.dozeY.value(q) * mk
        case .fail:
            let w = Timing(duration: 0.5, iterations: 1)
            if w.running(t - winceAt) {
                let q = w.progress(t - winceAt)
                p.offset = CGSize(width: MarkMotion.winceX.value(q) * mk, height: MarkMotion.winceY.value(q) * mk); p.rotation = MarkMotion.winceR.value(q)
            } else { p.offset = CGSize(width: 0, height: 0.06 * mk); p.rotation = -8 }
        default: break
        }
        let swallow = Timing(duration: 0.54, iterations: 1)
        if swallow.running(t - gulpAt) { p.scale *= MarkMotion.gulp.value(swallow.progress(t - gulpAt)) }
        let squeeze = Timing(duration: 0.6, iterations: 1)
        if squeeze.running(t - settleAt) { p.scale *= MarkMotion.settle.value(squeeze.progress(t - settleAt)) }
        let hop = Timing(duration: 0.46, iterations: 1)
        if hop.running(t - hopAt) {
            let q = hop.progress(t - hopAt)
            p.offset.height = MarkMotion.hopY.value(q) * mk; p.scale = MarkMotion.hopS.value(q)
        }

        // 면의 빛과 솟음
        for i in 0..<6 {
            let r = MarkRenderer.rank[i]
            switch m.state {
            case .running:
                p.frame.glow[i] = MarkMotion.rise.value(Timing(duration: 1.9, delay: r * 1.9 * 0.13 - 1.9).progress(loop))
            case .needsInput:
                p.frame.glow[i] = MarkMotion.breathe.value(Timing(duration: 2.6).progress(loop))
            case .listening where listenBelow ? (i == 2 || i == 3) : i == 1:
                var g = calm ? 0.55 + 0.4 * heard(at: t) : 0.6
                if !calm, let k = ticks.last(where: { $0 <= t }), t - k < 0.26 { g = MarkMotion.tick.value((t - k) / 0.26) }
                p.frame.glow[i] = g
            default: break
            }
            if m == .think || m == .speak {
                let q = Timing(duration: 1.8, delay: Double(i) * 1.8 / 6 - 1.8).progress(loop)
                p.frame.glow[i] = MarkMotion.swellglow.value(q)
                p.frame.lift[i] = 15 * MarkMotion.swell.value(q)
            }
            if m == .prep { p.frame.glow[i] = MarkMotion.sweep.value(Timing(duration: 1.5, delay: Double(i) * 0.25 - 1.5).progress(loop)) }
            let g = Timing(duration: 1.1, delay: r * 0.11, iterations: 1)
            if m == .done, g.running(t - glintAt) { p.frame.glow[i] = MarkMotion.glint.value(g.progress(t - glintAt)) }
        }

        // 눈: 자리(두리번거림 또는 굴림), 숨, 깜빡임, 잠, 글자
        p.frame.coreOffset = m == .think
            ? CGSize(width: MarkMotion.ponderX.value(Timing(duration: 3.2, alternate: true).progress(loop)), height: -18)
            : CGSize(width: gx.value(t), height: gy.value(t))
        var sx = 1.0, sy = 1.0
        if [.awake, .listen, .done, .ask].contains(m) { let b = MarkMotion.breath.value(Timing(duration: 4.4).progress(loop)); sx = b; sy = b }
        if m == .sleep { sy = 0.13 }
        else if let b = blinks.last(where: { $0 <= t }) {
            let close = Tween(from: 1, to: 0.1, start: b, duration: 0.08, ease: .easeIn).value(t)
            sy *= t < b + 0.13 ? close : Tween(from: close, to: 1, start: b + 0.13, duration: 0.08, ease: .easeIn).value(t)
        }
        p.frame.coreScale = CGSize(width: sx, height: sy)
        var co = m == .sleep ? 0.6 : 1
        if m.state == .running { co = MarkMotion.corepulse.value(Timing(duration: 1.9).progress(loop)) }
        p.frame.coreOpacity = m.glyph != nil ? 0 : co

        // 벌어짐: 꼭짓점마다의 자리와 도구 그림(CSS transition stroke-dashoffset .75s --soft, 지연 .12s)
        p.frame.open = vertex.map { $0.value(t) }
        p.frame.icon = tool
        p.frame.iconDraw = MarkMotion.soft(clamp01((t - toolAt - 0.02 - 0.12) / 0.75))

        // 눈 자리 글자: 나타날 때 커지며 뜨고(.16초, .32초), 사라질 때 거꾸로
        let showG = m.glyph != nil
        p.glyph = showG ? m.glyph : prev.glyph
        p.glyphOpacity = Tween(from: prev.glyph != nil ? 1 : 0, to: showG ? 1 : 0, start: moodAt, duration: 0.16, ease: .ease).value(t)
        p.glyphScale = Tween(from: prev.glyph != nil ? 1 : 0.3, to: showG ? 1 : 0.3, start: moodAt, duration: 0.32, ease: MarkMotion.tiltEase).value(t)
        if p.glyph == .question { p.glyphRotation = MarkMotion.wonder.value(Timing(duration: 2.8).progress(loop)) }
        for k in 0..<3 {
            let q = Timing(duration: 1, delay: Double(k) * 0.16).progress(loop)
            p.dots[k] = (MarkMotion.sayY.value(q) * mk, MarkMotion.sayO.value(q))
            let z = Timing(duration: 3.6, delay: Double(k) * 0.5).progress(loop)
            p.snore[k] = (MarkMotion.snoreY.value(z), MarkMotion.snoreO.value(z))
        }

        // 수면 모자와 떠오르는 z
        let sleeping = m == .sleep, was = prev == .sleep
        p.capOpacity = Tween(from: was ? 1 : 0, to: sleeping ? 1 : 0, start: moodAt, duration: 0.18, ease: .ease).value(t)
        let k = Tween(from: was ? 1 : 0, to: sleeping ? 1 : 0, start: moodAt, duration: 0.42, ease: MarkMotion.tiltEase).value(t)
        p.capShift = CGSize(width: 0.06 * (1 - k), height: -0.46 * (1 - k))
        p.capRotation = -18 + 14 * k
        if sleeping {
            for z in 0..<3 {
                let q = Timing(duration: 3.6, delay: Double(z) * 1.2).progress(since)
                let e = MarkMotion.dreamP.value(q)
                p.dream[z] = (since < Double(z) * 1.2 ? 0 : MarkMotion.dreamO.value(q), 1.5 * e, -2.7 * e, 0.55 + 0.7 * e, -8 + 18 * e)
            }
        }
        return p
    }
}

/// 살아 있는 마크. 크기는 놓인 상자를 따른다.
struct CreatureView: View {
    var mood: Mood
    var seed: UInt64 = 1
    var desync = false
    var announce = false
    /// 마크 뒤 육각형 바탕의 색(마크가 올라앉은 것이 비치지 않게)
    var back: ThemeColor = Tok.panel
    /// 지금 쓰는 도구의 그림 이름. 있으면 벌어지고, 없어지면 닫힌다.
    var tool: String? = nil
    /// 대화 줄에 놓인 줄의 수. 바뀔 때마다 한 번 움츠렸다 편다.
    var settles = 0
    /// 삼킨 수와 폴짝 뛴 수. 바뀔 때마다 그 몸짓을 한 번 한다.
    var gulps = 0
    var hops = 0
    /// 받침에 들어온 글자 수. 바뀔 때마다 한 번 끄덕이고 받침 쪽 면이 반짝인다(타이핑하지 않을 때는 움직이지 않는다).
    var keys = 0
    /// 포인터가 마크 위에 있을 때 마크 가운데에서 포인터까지(없으면 nil)
    var pointer: CGSize? = nil
    /// 마크 뒤 육각형의 오른쪽 아래 사분면의 색(받침이 나와 있을 때 받침 색, 시안의 --back conic-gradient)
    var backCorner: ThemeColor? = nil
    /// 시각(절대 초)을 밖에서 줄 때. 재생을 멈춰 찍을 때 대화 줄과 같은 시각으로 그린다.
    var clock: Double? = nil
    /// 커진 마크에서 고른 면(그 면이 빛난다)과 가운데 셀이 다가가는 자리
    var hotFace: Int? = nil
    var gaze: CGSize? = nil
    /// 첫 실행 안내: 켜진 면(nil이면 모두 켜짐)과 가운데 셀. 빈 면은 옅고, 켜진 면은 빛이 은은하게 남는다
    var lit: Set<Int>? = nil
    var coreLit = true
    /// 시각표로 그리는 마크: 처음 시각부터 그 시각까지의 일을 매번 다시 밟는다(재생 중의 레일 마크).
    var drive: ((CreatureModel, Double) -> Void)? = nil
    var driveStart = 0.0
    /// 작고 여럿인 마크(칸반 카드): 쉬는 동안 멈춘 자세로 둔다
    var quiet = false
    /// 받침이 마크 아래에 있다(새 티켓 화면). 들을 때 아래를 보고 아래 두 면이 반짝인다
    var listenBelow = false
    /// 크게 그린 마크: 몸짓을 드물고 작게(CreatureModel.calm)
    var calm = false
    /// 마크 바깥 여백 비율(떠오르는 z·모자가 없는 큰 마크는 줄여 래스터화 비용을 낮춘다)
    var pad: Double = CreatureCanvas.pad
    @State private var ownHolder = Holder()
    /// 자리를 옮겨 다니는 마크(받침 ↔ 대화 줄): 그리는 뷰가 바뀌어도 몸짓을 이어 가도록 밖에서 같은 상자를 준다
    var shared: Holder? = nil
    private var holder: Holder { shared ?? ownHolder }
    /// 몸짓 상태를 담는 상자. 그리는 중에 바꿔도 화면을 다시 그리게 하지 않으려고 참조로 둔다.
    @MainActor final class Holder { var model: CreatureModel?; var settles = 0; var gulps = 0; var hops = 0; var keys = 0; var pointer: CGSize?; var pointerSet = false; var gaze: CGSize?; var gazeSet = false }
    @Environment(\.colorScheme) private var scheme


    /// 실행 인자 `-marktime <초>`: 몸짓을 바꾼 때부터 그 시각에 멈춘 모습으로 그린다.
    static let frozen: Double? = UserDefaults.standard.object(forKey: "marktime") == nil ? nil : UserDefaults.standard.double(forKey: "marktime")

    var body: some View {
        GeometryReader { geo in
            let mk = min(geo.size.width, geo.size.height)
            ticker(mk)
            .frame(width: mk, height: mk)
            .position(x: geo.size.width / 2, y: geo.size.height / 2)
        }
        .aspectRatio(1, contentMode: .fit)
        .accessibilityElement()
        .accessibilityLabel("Apis, \(mood.state.label)")
    }

    /// 시각마다 몸짓을 그린다. 보이지 않으면 멈추고, 앱이 뒤에 있거나 몸짓이 조용하면 덜 자주 그린다.
    private func ticker(_ mk: Double) -> AnyView {
        let calm = [.sleep, .awake, .done, .think].contains(mood) && drive == nil
        let interval = Self.frozen != nil ? 1.0 / 60 : AppActivity.shared.interval(calm: calm, quiet: quiet)
        // 스스로 사는 마크는 따로 떼어 낸 그림 판에서 그린다: 몸짓이 바뀌어도 창의 SwiftUI 그래프가 다시 돌지 않는다
        if Self.frozen == nil, clock == nil, drive == nil, !Self.inline {
            // 몸통에서 읽어 둔다: 테마·바탕색이 바뀌면 SwiftUI가 이 뷰를 다시 만들어 판에 새 값이 간다
            let hot = hotFace, scheme = scheme, back = back, backCorner = backCorner, mood = mood, lit = lit, coreLit = coreLit
            return AnyView(CreatureCanvas(mk: mk, interval: interval, scheme: scheme, pad: pad) { now in
                let m = current(now)
                var p = m.pose(at: now, mk: mk)
                Self.light(&p.frame, lit: lit, coreLit: coreLit)
                if let h = hot, h >= 0, h < 6 { p.frame.glow[h] = 0.92 }
                return CreaturePicture(p: p, mk: mk, mood: mood, back: back, backCorner: backCorner, scheme: scheme)
            })
        }
        return AnyView(TimelineView(.animation(minimumInterval: interval ?? 1, paused: Self.frozen != nil || interval == nil)) { tl in
            let now = clock ?? tl.date.timeIntervalSinceReferenceDate
            let m = drive.map { d in let c = CreatureModel(mood: .awake, seed: seed, at: driveStart); d(c, now); return c } ?? current(now)
            let t = Self.frozen.map { m.moodAt + $0 } ?? now
            var p = m.pose(at: t, mk: mk)
            let _ = { Self.light(&p.frame, lit: lit, coreLit: coreLit); if let h = hotFace, h >= 0, h < 6 { p.frame.glow[h] = 0.92 } }()
            body(p, mk: mk)
        })
    }

    /// 빈 면과 켜진 면(design onboarding.css의 .ob-fly: 빈 면 .24, 켜진 면의 빛 .42, 빈 가운데 셀 .22)
    static func light(_ f: inout MarkFrame, lit: Set<Int>?, coreLit: Bool) {
        if !coreLit { f.coreOpacity *= 0.22 }
        guard let lit else { return }
        for i in 0..<6 {
            if lit.contains(i) { f.glow[i] = max(f.glow[i], 0.42) } else { f.fill[i] = 0.24 }
        }
    }

    /// 확인용: `-markinline YES`면 마크를 예전처럼 창의 SwiftUI 안에서 그린다(견주기)
    static let inline = UserDefaults.standard.bool(forKey: "markinline")

    private func current(_ now: Double) -> CreatureModel {
        let start = Self.frozen != nil ? 0 : now
        if let m = holder.model {
            m.listenBelow = listenBelow; m.calm = calm
            if m.mood != mood { m.feel(mood, at: start) }
            // 펼치려는 도구와 견준다(그림은 닫히는 동안 남아 있어 tool과 견주면 닫기를 매번 다시 건다)
            if m.wanted != tool {
                if let tool { m.unfurl(tool, at: start) } else { m.furl(at: start) }
            }
            if holder.settles != settles { holder.settles = settles; m.settle(at: start) }
            if holder.gulps != gulps { holder.gulps = gulps; m.gulp(at: start) }
            if holder.hops != hops { holder.hops = hops; m.hop(at: start) }
            if holder.keys != keys { holder.keys = keys; m.keystroke(at: start) }
            if holder.pointer != pointer || !holder.pointerSet { if holder.pointerSet { m.notice(pointer, at: start) }; holder.pointer = pointer; holder.pointerSet = true }
            if holder.gaze != gaze || !holder.gazeSet { if holder.gazeSet { m.gazeAt(gaze ?? .zero, at: start) }; holder.gaze = gaze; holder.gazeSet = true }
            return m
        }
        let m = CreatureModel(mood: mood, seed: seed, desync: desync, announce: announce, at: start)
        m.listenBelow = listenBelow; m.calm = calm
        // 처음부터 도구를 쓰는 중이면 벌어진 채로 둔다(정지 그림)
        if let tool { m.unfurl(tool, at: start - 10) }
        holder.model = m
        holder.settles = settles; holder.gulps = gulps; holder.hops = hops; holder.keys = keys
        return m
    }

    private func body(_ p: CreaturePose, mk: Double) -> some View {
        CreaturePicture(p: p, mk: mk, mood: mood, back: back, backCorner: backCorner, scheme: scheme)
    }
}

/// 마크 한 장: 그 시각의 자세로 그린 마크(바탕 육각형, 면과 가운데 셀, 눈 자리 글자, 수면 모자, 떠오르는 z).
struct CreaturePicture: View {
    let p: CreaturePose
    let mk: Double
    let mood: Mood
    let back: ThemeColor
    let backCorner: ThemeColor?
    let scheme: ColorScheme

    var body: some View {
        ZStack {
            ZStack {
                // 육각형 바탕(시안의 .cr .mark::before)
                HexBack().fill(back)
                if let corner = backCorner {
                    HexBack().fill(corner).mask(Rectangle().frame(width: mk / 2, height: mk / 2).frame(width: mk, height: mk, alignment: .bottomTrailing))
                }
                Canvas { ctx, size in MarkRenderer.draw(&ctx, size: size, frame: p.frame, scheme: scheme) }
                if let g = p.glyph { GlyphView(glyph: g, pose: p, mk: mk, color: MarkColors.of(mood.state).glyph(scheme)) }
                if p.capOpacity > 0.001 {
                    Nightcap(scheme: scheme)
                        .frame(width: mk * 0.62, height: mk * 0.496)
                        .rotationEffect(.degrees(p.capRotation), anchor: UnitPoint(x: 0.5, y: 0.6))
                        .offset(x: p.capShift.width * mk * 0.62, y: p.capShift.height * mk * 0.496)
                        .opacity(p.capOpacity)
                        .position(x: mk * (0.19 + 0.31), y: mk * (-0.156 + 0.248))
                }
            }
            .frame(width: mk, height: mk)
            .scaleEffect(p.scale)
            .rotationEffect(.degrees(p.rotation))
            .offset(p.offset)
            .opacity(p.opacity)
            // 떠오르는 z(마크 밖, 오른쪽 위)
            ForEach(0..<3, id: \.self) { z in
                let d = p.dream[z], em = mk * 0.16
                Text("z").font(.system(size: em, weight: .bold, design: .rounded)).foregroundStyle(Tok.muted)
                    .scaleEffect(d.s).rotationEffect(.degrees(d.r))
                    .offset(x: d.x * em, y: d.y * em)
                    .opacity(d.o)
                    .position(x: mk * 0.76 + em * 0.3, y: mk * 0.02 + em * 0.5)
            }
        }
        .frame(width: mk, height: mk)
    }
}

/// 마크와 같은 육각형의 바탕(시안의 clip-path 다각형)
struct HexBack: Shape {
    func path(in r: CGRect) -> Path {
        let pts = [(0.5, 0.114), (0.834, 0.307), (0.834, 0.693), (0.5, 0.886), (0.166, 0.693), (0.166, 0.307)]
        var p = Path()
        for (i, q) in pts.enumerated() {
            let pt = CGPoint(x: r.minX + q.0 * r.width, y: r.minY + q.1 * r.height)
            i == 0 ? p.move(to: pt) : p.addLine(to: pt)
        }
        p.closeSubpath()
        return p
    }
}

/// 눈 자리 글자: zzz, 점 셋, ?, !(둥근 글꼴, 그 상태의 가운데 셀 색)
struct GlyphView: View {
    let glyph: Glyph
    let pose: CreaturePose
    let mk: Double
    let color: Color

    var body: some View {
        let font = mk * 0.33
        Group {
            switch glyph {
            case .zzz:
                let f = font * 0.6
                HStack(alignment: .lastTextBaseline, spacing: f * 0.03) {
                    ForEach(0..<3, id: \.self) { k in
                        let size = f * [0.68, 0.84, 1][k]
                        Text("z").font(.system(size: size, weight: .bold, design: .rounded))
                            .offset(y: pose.snore[k].y * size).opacity(pose.snore[k].o)
                    }
                }
                .offset(y: -0.06 * f)
            case .dots:
                HStack(spacing: mk * 0.045) {
                    ForEach(0..<3, id: \.self) { k in
                        Circle().frame(width: mk * 0.065, height: mk * 0.065).offset(y: pose.dots[k].y).opacity(pose.dots[k].o)
                    }
                }
            case .question:
                Text("?").font(.system(size: font, weight: .bold, design: .rounded)).rotationEffect(.degrees(pose.glyphRotation))
            case .bang:
                Text("!").font(.system(size: font, weight: .bold, design: .rounded))
            }
        }
        .foregroundStyle(color)
        .scaleEffect(pose.glyphScale)
        .opacity(pose.glyphOpacity)
    }
}

/// 수면 모자(mark-alive.html의 nightcap). 시안의 경로와 색을 그대로 쓴다. 그림 상자는 100×80.
struct Nightcap: View {
    let scheme: ColorScheme

    private func c(_ light: UInt32, _ dark: UInt32) -> Color { Color(hex: scheme == .dark ? dark : light) }

    var body: some View {
        Canvas { ctx, size in
            let s = size.width / 100
            var g = ctx
            g.scaleBy(x: s, y: s)
            let metal = scheme == .dark ? 1.0 : 0.0
            func grad(_ stops: [(Double, Color)], _ a: CGPoint, _ b: CGPoint) -> GraphicsContext.Shading {
                .linearGradient(Gradient(stops: stops.map { .init(color: $0.1, location: $0.0) }), startPoint: a, endPoint: b)
            }
            let cap0 = c(0xd3dce9, 0x7b818b), cap1 = c(0xa2b0c4, 0x50555e), cap2 = c(0x76869e, 0x30343a)
            let capfold = c(0x56647b, 0x16181c), capcast = c(0x28364d, 0x000000), capsheen = c(0xffffff, 0xc9cdd3)
            let cuffl = c(0xf7f9fb, 0xe2e4e7), cuffr = c(0xdfe5ec, 0xacb0b6), cuffedge = c(0xb3bdcb, 0x6e737a)
            let bead0 = c(0xffffff, 0xf3f0ea), bead1 = c(0xa6b5c9, 0xbdb5a8), bead2 = c(0x4d637f, 0x7d766b)
            let round = StrokeStyle(lineWidth: 5, lineCap: .round, lineJoin: .round)
            g.drawLayer { l in
                l.addFilter(.shadow(color: Color(.sRGB, red: 40 / 255, green: 54 / 255, blue: 77 / 255, opacity: 0.2), radius: 2.5, x: 0, y: 1.5))
                // 단이 마크의 윗면에 드리우는 그림자
                l.drawLayer { k in
                    k.addFilter(.blur(radius: 4.4 * s)); k.opacity = 0.16 + metal * 0.3
                    k.stroke(SVGPath.path("M15,69.5 L50,49.3 L85,69.5"), with: .color(capcast), style: round)
                }
                l.fill(SVGPath.path("M16,60 C16,40 22,20 38,8 C50,-1 68,-4 82,4 C92,10 98,22 99,44 L97,45 C95,34 91,26 85,22 C81,20 77,22 76,27 C79,38 82,50 84,60 L50,42 Z"),
                       with: grad([(0, cap0), (0.5, cap1), (1, cap2)], CGPoint(x: 22, y: 6), CGPoint(x: 86, y: 58)))
                l.fill(SVGPath.path("M76,27 C77,22 81,20 85,22 C91,26 95,34 97,45 L99,44 C98,22 92,10 82,4 C84,12 81,20 76,27 Z"),
                       with: grad([(0, cap1), (1, cap2)], CGPoint(x: 84, y: 6), CGPoint(x: 98, y: 46)))
                l.drawLayer { k in
                    k.addFilter(.blur(radius: 2.8 * s)); k.opacity = 0.55
                    k.stroke(SVGPath.path("M76.5,26.5 C80.5,19 83,11 82,4.5"), with: .color(capfold), style: StrokeStyle(lineWidth: 2.4, lineCap: .round))
                }
                l.drawLayer { k in
                    k.addFilter(.blur(radius: 2.8 * s)); k.opacity = 0.5 - metal * 0.25
                    k.stroke(SVGPath.path("M22,54 C21,38 26,22 38,12"), with: .color(capsheen), style: StrokeStyle(lineWidth: 3.2, lineCap: .round))
                }
                l.fill(SVGPath.path("M12.5,68.5 Q10.5,63 13.2,58 L46,39 Q50,36.4 54,39 L86.8,58 Q89.5,63 87.5,68.5 L50,47 Z"),
                       with: grad([(0, cuffl), (0.5, cuffl), (0.5, cuffr), (1, cuffr)], CGPoint(x: 12, y: 0), CGPoint(x: 88, y: 0)))
                l.drawLayer { k in
                    k.addFilter(.blur(radius: 2.8 * s)); k.opacity = 0.85 - metal * 0.35
                    k.stroke(SVGPath.path("M14.6,59.4 L46.3,41 Q50,38.6 53.7,41 L85.4,59.4"), with: .color(.white), style: StrokeStyle(lineWidth: 2.6, lineJoin: .round))
                }
                l.stroke(SVGPath.path("M13.6,67.3 L50,46.2 L86.4,67.3"), with: .color(cuffedge), style: StrokeStyle(lineWidth: 1.4, lineJoin: .round))
                var bead = Path()
                for i in 0..<6 {
                    let a = (-90 + 60 * Double(i)) * Double.pi / 180
                    let pt = CGPoint(x: 98 + 4.2 * cos(a), y: 48.8 + 4.2 * sin(a))
                    i == 0 ? bead.move(to: pt) : bead.addLine(to: pt)
                }
                bead.closeSubpath()
                l.fill(bead, with: grad([(0, bead0), (0.5, bead1), (1, bead2)], CGPoint(x: 95, y: 44.2), CGPoint(x: 101, y: 53.2)))
                l.stroke(bead, with: .color(.black.opacity(0.28)), style: StrokeStyle(lineWidth: 0.6, lineJoin: .round))
            }
        }
    }
}

