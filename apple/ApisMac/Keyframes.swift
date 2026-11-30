import Foundation

/// CSS의 `cubic-bezier(x1, y1, x2, y2)` 이징. 시안의 움직임 곡선을 그대로 쓴다.
struct CubicBezier: Sendable {
    let x1, y1, x2, y2: Double

    init(_ x1: Double, _ y1: Double, _ x2: Double, _ y2: Double) { self.x1 = x1; self.y1 = y1; self.x2 = x2; self.y2 = y2 }

    private func sample(_ a1: Double, _ a2: Double, _ t: Double) -> Double {
        let c = 3 * a1, b = 3 * (a2 - a1) - c, a = 1 - c - b
        return ((a * t + b) * t + c) * t
    }
    private func slope(_ a1: Double, _ a2: Double, _ t: Double) -> Double {
        let c = 3 * a1, b = 3 * (a2 - a1) - c, a = 1 - c - b
        return (3 * a * t + 2 * b) * t + c
    }
    /// 진행도 x(0~1)에서의 값. y가 0~1을 넘는 곡선(넘쳤다 돌아오는 것)도 그대로 낸다.
    func callAsFunction(_ x: Double) -> Double {
        if x <= 0 { return 0 }
        if x >= 1 { return 1 }
        var t = x
        for _ in 0..<8 {
            let e = sample(x1, x2, t) - x
            if abs(e) < 1e-6 { return sample(y1, y2, t) }
            let d = slope(x1, x2, t)
            if abs(d) < 1e-6 { break }
            t -= e / d
        }
        var lo = 0.0, hi = 1.0
        t = x
        for _ in 0..<30 {
            let v = sample(x1, x2, t)
            if abs(v - x) < 1e-6 { break }
            if v < x { lo = t } else { hi = t }
            t = (lo + hi) / 2
        }
        return sample(y1, y2, t)
    }

    static let linear = CubicBezier(0, 0, 1, 1)
    static let ease = CubicBezier(0.25, 0.1, 0.25, 1)
    static let easeIn = CubicBezier(0.42, 0, 1, 1)
    static let easeOut = CubicBezier(0, 0, 0.58, 1)
    static let easeInOut = CubicBezier(0.42, 0, 0.58, 1)
}

/// 한 속성의 키프레임. CSS처럼 그 속성을 적은 키프레임끼리만 잇고, 구간마다 이징을 건다.
struct Track: Sendable {
    let stops: [(Double, Double)]
    let ease: CubicBezier

    init(_ stops: [(Double, Double)], _ ease: CubicBezier = .ease) {
        self.stops = stops.sorted { $0.0 < $1.0 }
        self.ease = ease
    }

    /// 여러 키프레임에 같은 값을 적는 CSS 꼴(`0%,62%,100%{...}`)을 펼친다.
    init(_ groups: [([Double], Double)], _ ease: CubicBezier = .ease) {
        var s: [(Double, Double)] = []
        for g in groups { for o in g.0 { s.append((o, g.1)) } }
        self.init(s, ease)
    }

    func value(_ p: Double) -> Double {
        guard let first = stops.first, let last = stops.last else { return 0 }
        if p <= first.0 { return first.1 }
        if p >= last.0 { return last.1 }
        for k in 1..<stops.count where p <= stops[k].0 {
            let a = stops[k - 1], b = stops[k]
            let span = b.0 - a.0
            let u = span > 0 ? (p - a.0) / span : 1
            return a.1 + (b.1 - a.1) * ease(u)
        }
        return last.1
    }
}

/// CSS 애니메이션 한 개의 시간 규칙: 길이, 지연(음수면 그만큼 앞당김), 되풀이, 왕복.
struct Timing: Sendable {
    var duration: Double
    var delay: Double = 0
    var iterations: Double = .infinity
    var alternate = false

    /// 시각 t(애니메이션이 붙은 때부터)의 진행도. 시작 전이나 끝난 뒤는 각각 첫·끝 진행도로 둔다(fill: both).
    func progress(_ t: Double) -> Double {
        let local = t - delay
        if local <= 0 { return 0 }
        let n = local / duration
        if n >= iterations {
            let lastOdd = alternate && Int(iterations - 1) % 2 == 1
            return lastOdd ? 0 : 1
        }
        let k = floor(n), f = n - k
        if alternate && Int(k) % 2 == 1 { return 1 - f }
        return f
    }

    /// 한 번만 도는 애니메이션이 그 시각에 아직 도는 중인가.
    func running(_ t: Double) -> Bool {
        let local = t - delay
        return local >= 0 && local < duration * iterations
    }
}

/// CSS 전환(transition): 값이 바뀐 때부터 정해진 길이와 곡선으로 옮겨 간다.
struct Tween: Sendable {
    var from: Double
    var to: Double
    var start: Double
    var duration: Double
    var ease: CubicBezier

    func value(_ t: Double) -> Double {
        if duration <= 0 || t >= start + duration { return to }
        if t <= start { return from }
        return from + (to - from) * ease((t - start) / duration)
    }
}

/// 씨앗을 정한 난수. 같은 씨앗이면 같은 수열이 나와 같은 시각을 찍으면 같은 모습이 된다.
struct SeededRandom: Sendable {
    private var state: UInt64
    init(seed: UInt64) { state = seed &* 0x9E3779B97F4A7C15 | 1 }
    mutating func next() -> Double {
        state ^= state << 13; state ^= state >> 7; state ^= state << 17
        return Double(state % 1_000_000) / 1_000_000
    }
    mutating func between(_ a: Double, _ b: Double) -> Double { a + next() * (b - a) }
}

/// 채팅 모션 시안의 스프링(가속도 = 210 × (목표 − 자리) − 22 × 속도). 시안은 화면 주사마다 적분하고, 여기서는 같은 식의 닫힌 꼴로 시각마다 같은 값을 낸다.
/// 목표가 여러 번 바뀌는 꼭짓점 하나의 움직임을 (시각, 목표) 목록으로 받는다.
struct Spring: Sendable {
    static let stiffness = 210.0, damping = 22.0
    var start: Double
    var from: Double
    /// 목표가 바뀌는 시각과 목표. 시각 순서여야 한다.
    var goals: [(Double, Double)] = []

    /// 자리 x0, 속도 v0에서 목표 g로 dt만큼 간 뒤의 자리와 속도(감쇠 진동).
    static func step(_ x0: Double, _ v0: Double, _ g: Double, _ dt: Double) -> (Double, Double) {
        let w0 = stiffness.squareRoot(), zeta = damping / (2 * w0), wd = w0 * (1 - zeta * zeta).squareRoot()
        let a = x0 - g, b = (v0 + zeta * w0 * a) / wd
        let e = exp(-zeta * w0 * dt), c = cos(wd * dt), s = sin(wd * dt)
        let x = g + e * (a * c + b * s)
        let v = e * ((b * wd - zeta * w0 * a) * c - (a * wd + zeta * w0 * b) * s)
        return (x, v)
    }

    func value(_ t: Double) -> Double {
        var x = from, v = 0.0, at = start, goal = from
        for (time, g) in goals where time <= t {
            if time > at { (x, v) = Self.step(x, v, goal, time - at); at = time }
            goal = g
        }
        if t > at { (x, v) = Self.step(x, v, goal, t - at) }
        return x
    }
}
