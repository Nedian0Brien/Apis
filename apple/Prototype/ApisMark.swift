import SwiftUI

/// 로고 마크가 나타내는 에이전트 상태. 가운데 셀의 색과 둘레 여섯 면의 움직임을 정한다.
enum MarkState: String, Sendable {
    case done          // 확인함
    case preparing     // 준비 중: 빛이 한 면씩 돈다
    case generating    // 생성 중: 면이 차례로 솟는다
    case executing     // 실행 중: 빛이 아래에서 차오른다
    case needsInput    // 답을 기다림
    case attention     // 끝남, 아직 안 봄
    case failed        // 실패

    var label: String {
        switch self {
        case .done: "확인함"
        case .preparing: "준비 중"
        case .generating: "생성 중"
        case .executing: "실행 중"
        case .needsInput: "답을 기다림"
        case .attention: "끝남, 아직 안 봄"
        case .failed: "실패"
        }
    }

    var isAnimated: Bool { self != .done && self != .failed }
}

/// Apis 마크. 치수와 색, 움직임 식은 design 레포 `works/2026-11-apis-logo/`의 `apis_parts.py`와 `status-motion.html`에서 옮겼다.
/// 밝은 테마의 마크는 같은 폴더의 `mark-light.html`(페일 티타늄)에서 옮겼다.
struct ApisMark: View {
    var state: MarkState
    @Environment(\.colorScheme) private var scheme

    /// 실행 인자 `-marktime <초>`: 움직임을 그 시각에 멈춘 모습으로 그린다. 화면을 찍어 시안과 견줄 때 쓴다.
    private static let frozenTime: Double? = UserDefaults.standard.object(forKey: "marktime") == nil
        ? nil : UserDefaults.standard.double(forKey: "marktime")

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 60.0, paused: !state.isAnimated)) { timeline in
            let time = Self.frozenTime ?? timeline.date.timeIntervalSinceReferenceDate
            Canvas { context, size in
                if scheme == .light {
                    MarkRenderer.drawLight(&context, size: size, state: state, time: time)
                } else {
                    MarkRenderer.draw(&context, size: size, state: state, time: time)
                }
            }
        }
        .aspectRatio(1, contentMode: .fit)
        .accessibilityLabel("Apis, \(state.label)")
    }
}

enum MarkRenderer {
    // 512 좌표계. 바깥 반지름, 안쪽 반지름, 가운데 셀 반지름, 빛이 오는 방향.
    static let outer = 178.0
    static let inner = 104.0
    static let core = 40.0
    static let light = -105.0 * Double.pi / 180
    static let seam = Color(hex: 0x050506)

    static func vertex(_ radius: Double, _ index: Int, dx: Double = 0, dy: Double = 0) -> CGPoint {
        let angle = (-90.0 + 60.0 * Double(index)) * Double.pi / 180
        return CGPoint(x: 256 + radius * cos(angle) + dx, y: 256 + radius * sin(angle) + dy)
    }

    static func tone(_ value: Double) -> Color {
        let k = pow(clamp01(value), 0.9)
        return Color(.sRGB, red: (58 + (255 - 58) * k) / 255, green: (63 + (255 - 63) * k) / 255, blue: (70 + (255 - 70) * k) / 255)
    }

    static func fraction(_ x: Double) -> Double { x - floor(x) }

    struct Look {
        var baseOpacity: Double
        var tint: Color
        var core: [Color]
    }

    static func look(_ state: MarkState) -> Look {
        let platinum = [Color(hex: 0xf3f0ea), Color(hex: 0xbdb5a8), Color(hex: 0x7d766b)]
        let lit = [Color(hex: 0xffffff), Color(hex: 0xeef1f4), Color(hex: 0xb9c0c7)]
        switch state {
        case .done: return Look(baseOpacity: 1, tint: .white, core: platinum)
        case .preparing, .executing: return Look(baseOpacity: 0.55, tint: .white, core: lit)
        case .generating: return Look(baseOpacity: 0.62, tint: .white, core: lit)
        case .needsInput: return Look(baseOpacity: 1, tint: Color(hex: 0xd6b77a), core: [Color(hex: 0xf7e9cb), Color(hex: 0xd6b77a), Color(hex: 0x957a48)])
        case .attention: return Look(baseOpacity: 1, tint: Color(hex: 0xa6caaf), core: [Color(hex: 0xe2f0e6), Color(hex: 0xa6caaf), Color(hex: 0x5f856a)])
        case .failed: return Look(baseOpacity: 0.4, tint: .white, core: [Color(hex: 0xf4dedb), Color(hex: 0xd19d95), Color(hex: 0x8c5a55)])
        }
    }

    /// 면 하나에 얹는 빛의 세기와 바깥으로 솟는 거리.
    static func wave(_ state: MarkState, facet i: Int, time t: Double) -> (glow: Double, lift: Double) {
        switch state {
        case .done, .failed:
            return (0, 0)
        case .preparing:
            let p = fraction(t / 1.5 - Double(i) / 6)
            if p < 0.07 { return (p / 0.07 * 0.96, 0) }
            if p < 0.52 { return (0.96 * (1 - (p - 0.07) / 0.45), 0) }
            return (0, 0)
        case .generating:
            let p = fraction(t / 1.8 - Double(i) / 6)
            guard p < 0.76 else { return (0, 0) }
            let k = (1 - cos(2 * Double.pi * p / 0.76)) / 2
            return (0.9 * k, 15 * k)
        case .executing:
            let rank = [2.0, 1.0, 0.0, 0.0, 1.0, 2.0][i]
            let p = fraction(t / 1.9 - rank * 0.13)
            if p < 0.18 { return (smooth(p / 0.18) * 0.95, 0) }
            if p < 0.58 { return (0.95 * (1 - smooth((p - 0.18) / 0.40)), 0) }
            return (0, 0)
        case .needsInput:
            return (0.06 + 0.44 * (1 - cos(2 * Double.pi * t / 2.6)) / 2, 0)
        case .attention:
            let p = fraction((t - Double(i) * 0.09) / 3.6)
            if p < 0.05 { return (p / 0.05 * 0.7, 0) }
            if p < 0.16 { return (0.7 * (1 - (p - 0.05) / 0.11), 0) }
            return (0, 0)
        }
    }

    static func draw(_ context: inout GraphicsContext, size: CGSize, state: MarkState, time: Double) {
        // 면이 솟을 자리를 두려고 30~482 범위를 그린다.
        let scale = min(size.width, size.height) / 452
        var canvas = context
        canvas.scaleBy(x: scale, y: scale)
        canvas.translateBy(x: -30, y: -30)
        let look = look(state)

        for i in 0..<6 {
            let j = (i + 1) % 6
            let normal = (-60.0 + 60.0 * Double(i)) * Double.pi / 180
            let motion = wave(state, facet: i, time: time)
            let dx = cos(normal) * motion.lift
            let dy = sin(normal) * motion.lift
            let o1 = vertex(outer, i, dx: dx, dy: dy)
            let o2 = vertex(outer, j, dx: dx, dy: dy)
            let n1 = vertex(inner, i, dx: dx, dy: dy)
            let n2 = vertex(inner, j, dx: dx, dy: dy)
            var facet = Path()
            facet.move(to: o1)
            facet.addLine(to: o2)
            facet.addLine(to: n2)
            facet.addLine(to: n1)
            facet.closeSubpath()

            let brightness = (cos(normal - light) + 1) / 2
            let gradient = Gradient(stops: [
                .init(color: tone(brightness + 0.10), location: 0),
                .init(color: tone(brightness), location: 0.55),
                .init(color: tone(brightness - 0.14), location: 1),
            ])
            let start = CGPoint(x: (o1.x + o2.x) / 2, y: (o1.y + o2.y) / 2)
            let end = CGPoint(x: (n1.x + n2.x) / 2, y: (n1.y + n2.y) / 2)
            var base = canvas
            base.opacity = look.baseOpacity
            base.fill(facet, with: .linearGradient(gradient, startPoint: start, endPoint: end))
            if motion.glow > 0.001 {
                var glow = canvas
                glow.opacity = motion.glow
                glow.fill(facet, with: .color(look.tint))
            }
            canvas.stroke(facet, with: .color(seam), style: StrokeStyle(lineWidth: 4, lineJoin: .round))
        }

        var cell = Path()
        for i in 0..<6 {
            let point = vertex(core, i)
            if i == 0 { cell.move(to: point) } else { cell.addLine(to: point) }
        }
        cell.closeSubpath()
        let coreGradient = Gradient(stops: [
            .init(color: look.core[0], location: 0),
            .init(color: look.core[1], location: 0.5),
            .init(color: look.core[2], location: 1),
        ])
        canvas.fill(cell, with: .linearGradient(coreGradient, startPoint: CGPoint(x: 228, y: 216), endPoint: CGPoint(x: 284, y: 296)))
    }

    // MARK: 밝은 테마 (페일 티타늄)

    /// 색상(도), 채도(%), 밝기(%)를 0~1의 빨강, 초록, 파랑으로.
    static func parts(_ h: Double, _ s: Double, _ l: Double) -> [Double] {
        let s = min(100, max(0, s)) / 100, l = l / 100
        let a = s * min(l, 1 - l)
        return [0.0, 8.0, 4.0].map { n in
            let k = (n + h / 30).truncatingRemainder(dividingBy: 12)
            return l - a * max(-1, min(k - 3, 9 - k, 1))
        }
    }

    // 면의 밝기 범위. 가장 어두운 면도 밝은 금속 빛깔에 머문다.
    static let metalLow = parts(214, 11, 66)
    static let metalHigh = parts(214, 33, 98.5)
    /// 빛을 잃은 면과 모서리 그늘의 색.
    static let shade = Color(hue: 214, saturation: 10.45, lightness: 68)
    /// 그림자의 색. 금속의 색을 띤다.
    static let cast = Color(hue: 214, saturation: 31, lightness: 23)

    static func metal(_ value: Double) -> Color {
        let k = pow(clamp01(value), 0.9)
        return Color(
            .sRGB,
            red: metalLow[0] + (metalHigh[0] - metalLow[0]) * k,
            green: metalLow[1] + (metalHigh[1] - metalLow[1]) * k,
            blue: metalLow[2] + (metalHigh[2] - metalLow[2]) * k
        )
    }

    struct LightLook {
        /// 면이 윤기를 잃고 가라앉는 정도.
        var dull = 0.0
        /// 빛을 받은 면의 바깥쪽 색과 안쪽 색, 둘레로 번지는 색.
        var lit = [Color.white, Color.white]
        var bloom = Color.white
        var core: [Color]
    }

    static func lightLook(_ state: MarkState) -> LightLook {
        func tones(_ hue: Double, _ saturation: Double, _ levels: [Double]) -> [Color] {
            levels.map { Color(hue: hue, saturation: saturation, lightness: $0) }
        }
        switch state {
        case .done:
            return LightLook(core: tones(214, 24.75, [72, 55, 40]))
        case .preparing, .generating, .executing:
            return LightLook(
                dull: 0.5,
                lit: [Color(hue: 214, saturation: 100, lightness: 98.5), Color(hue: 214, saturation: 60, lightness: 85)],
                bloom: Color(hue: 214, saturation: 45, lightness: 56),
                core: tones(214, 45, [80, 58, 43])
            )
        case .needsInput:
            return LightLook(
                lit: [Color(hex: 0xfff8e6), Color(hex: 0xffd98a)], bloom: Color(hex: 0xe5a52c),
                core: [Color(hex: 0xf0c56c), Color(hex: 0xd39a2c), Color(hex: 0x9c6e14)]
            )
        case .attention:
            return LightLook(
                lit: [Color(hex: 0xf2fbf4), Color(hex: 0xb4e6c2)], bloom: Color(hex: 0x3fae68),
                core: [Color(hex: 0x8fd0a2), Color(hex: 0x4fa66d), Color(hex: 0x2f7a4a)]
            )
        case .failed:
            return LightLook(dull: 0.62, core: [Color(hex: 0xeda093), Color(hex: 0xd0604f), Color(hex: 0x9c3c2e)])
        }
    }

    /// 밝은 테마의 마크. 면은 밝은 금속이고 면 사이는 실제로 띄운다. 빛은 왼쪽 위에서 오고 그림자는 오른쪽 아래로 떨어진다.
    /// 빛을 받은 면은 환해지면서 그 색이 둘레로 번진다. 32pt 아래에서는 면을 한 가지 밝기로 칠하고 틈을 넓힌다.
    static func drawLight(_ context: inout GraphicsContext, size: CGSize, state: MarkState, time: Double) {
        let side = min(size.width, size.height), scale = side / 452, small = side <= 32
        var canvas = context
        canvas.scaleBy(x: scale, y: scale)
        canvas.translateBy(x: -30, y: -30)
        let look = lightLook(state)
        // 필터의 길이는 화면의 pt라서 마크의 좌표 단위에 배율을 곱한다(54, 100, 216pt로 그려 그림자가 크기를 따라 커지는 것을 확인했다).
        // 흐림의 반지름은 시안의 표준 편차의 두 배로 준다. 같은 값으로는 시안보다 좁게 퍼졌다.
        func shadows(_ layer: inout GraphicsContext, wide: (Double, Double, Double), near: (Double, Double, Double)) {
            layer.addFilter(.shadow(color: cast.opacity(0.17), radius: wide.0 * scale, x: wide.1 * scale, y: wide.2 * scale))
            layer.addFilter(.shadow(color: cast.opacity(0.24), radius: near.0 * scale, x: near.1 * scale, y: near.2 * scale))
        }

        struct Facet {
            var path = Path()
            var outer = (CGPoint.zero, CGPoint.zero)
            var inner = (CGPoint.zero, CGPoint.zero)
            var normal = (0.0, 0.0)
            var brightness = 0.0
            var glow = 0.0
        }
        let inset = (small ? 8.0 : 3.5) / sin(Double.pi / 3)
        var facets: [Facet] = []
        for i in 0..<6 {
            let j = (i + 1) % 6
            let angle = (-60.0 + 60.0 * Double(i)) * Double.pi / 180
            let motion = wave(state, facet: i, time: time)
            let dx = cos(angle) * motion.lift, dy = sin(angle) * motion.lift
            let a = vertex(outer, i, dx: dx, dy: dy), b = vertex(outer, j, dx: dx, dy: dy)
            let c = vertex(inner, j, dx: dx, dy: dy), d = vertex(inner, i, dx: dx, dy: dy)
            // 옆 변을 안쪽으로 들여 면 사이를 띄운다.
            let length = hypot(b.x - a.x, b.y - a.y)
            let ux = (b.x - a.x) / length * inset, uy = (b.y - a.y) / length * inset
            var facet = Facet()
            facet.outer = (CGPoint(x: a.x + ux, y: a.y + uy), CGPoint(x: b.x - ux, y: b.y - uy))
            facet.inner = (CGPoint(x: d.x + ux, y: d.y + uy), CGPoint(x: c.x - ux, y: c.y - uy))
            facet.path.move(to: facet.outer.0)
            facet.path.addLine(to: facet.outer.1)
            facet.path.addLine(to: facet.inner.1)
            facet.path.addLine(to: facet.inner.0)
            facet.path.closeSubpath()
            facet.normal = (cos(angle), sin(angle))
            facet.brightness = (cos(angle - light) + 1) / 2
            facet.glow = motion.glow
            facets.append(facet)
        }
        func middle(_ pair: (CGPoint, CGPoint)) -> CGPoint { CGPoint(x: (pair.0.x + pair.1.x) / 2, y: (pair.0.y + pair.1.y) / 2) }
        func edge(_ pair: (CGPoint, CGPoint), _ normal: (Double, Double), by distance: Double) -> Path {
            var path = Path()
            path.move(to: CGPoint(x: pair.0.x + normal.0 * distance, y: pair.0.y + normal.1 * distance))
            path.addLine(to: CGPoint(x: pair.1.x + normal.0 * distance, y: pair.1.y + normal.1 * distance))
            return path
        }

        // 링: 그림자, 면, 깎인 모서리, 윤기를 잃은 빛깔
        canvas.drawLayer { layer in
            shadows(&layer, wide: (30, 5, 20), near: (6.4, 1.5, 6))
            for facet in facets {
                let t = facet.brightness
                if small {
                    layer.fill(facet.path, with: .color(metal(0.3)))
                } else {
                    let gradient = Gradient(stops: [
                        .init(color: metal(t + 0.10), location: 0),
                        .init(color: metal(t), location: 0.55),
                        .init(color: metal(t - 0.14), location: 1),
                    ])
                    layer.fill(facet.path, with: .linearGradient(gradient, startPoint: middle(facet.outer), endPoint: middle(facet.inner)))
                    layer.stroke(edge(facet.outer, facet.normal, by: -2.2), with: .color(.white.opacity(0.5 + 0.5 * t)), lineWidth: 3.4)
                    layer.stroke(edge(facet.inner, facet.normal, by: 2), with: .color(shade.opacity(0.75 - 0.35 * t)), lineWidth: 3)
                }
                if look.dull > 0 { layer.fill(facet.path, with: .color(shade.opacity(look.dull))) }
            }
        }

        // 빛을 받은 면: 둘레로 번지는 빛, 환한 면, 바깥 모서리의 흰 빛
        for facet in facets where facet.glow > 0.001 {
            if small {
                var lit = canvas
                lit.opacity = facet.glow
                lit.fill(facet.path, with: .color(look.bloom))
                continue
            }
            canvas.drawLayer { layer in
                layer.opacity = facet.glow * 0.8
                layer.addFilter(.blur(radius: 26 * scale))
                layer.fill(facet.path, with: .color(look.bloom))
            }
            var lit = canvas
            lit.opacity = facet.glow
            let gradient = Gradient(stops: [
                .init(color: look.lit[0], location: 0),
                .init(color: look.lit[0], location: 0.3),
                .init(color: look.lit[1], location: 1),
            ])
            lit.fill(facet.path, with: .linearGradient(gradient, startPoint: middle(facet.outer), endPoint: middle(facet.inner)))
            lit.stroke(edge(facet.outer, facet.normal, by: -2.4), with: .color(.white), lineWidth: 3.8)
        }

        // 가운데 셀
        var cell = Path()
        for i in 0..<6 {
            let point = vertex(small ? core * 1.3 : core, i)
            if i == 0 { cell.move(to: point) } else { cell.addLine(to: point) }
        }
        cell.closeSubpath()
        let coreGradient = Gradient(stops: [
            .init(color: look.core[0], location: 0),
            .init(color: look.core[1], location: 0.5),
            .init(color: look.core[2], location: 1),
        ])
        canvas.drawLayer { layer in
            shadows(&layer, wide: (14, 2.5, 9), near: (3.2, 0.8, 3))
            layer.fill(cell, with: .linearGradient(coreGradient, startPoint: CGPoint(x: 228, y: 216), endPoint: CGPoint(x: 284, y: 296)))
        }
    }
}
