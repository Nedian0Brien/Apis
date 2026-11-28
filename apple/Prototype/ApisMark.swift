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
struct ApisMark: View {
    var state: MarkState

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 60.0, paused: !state.isAnimated)) { timeline in
            let time = timeline.date.timeIntervalSinceReferenceDate
            Canvas { context, size in
                MarkRenderer.draw(&context, size: size, state: state, time: time)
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
}

/// 도구 사용 기록에 붙는 육각형. 안에 도구 아이콘이 든다.
struct HexChip: View {
    var symbol: String

    var body: some View {
        ZStack {
            HexShape().fill(Color(hex: 0x121316))
            HexShape().stroke(Color(hex: 0x383b41), lineWidth: 1.5)
            Image(systemName: symbol)
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(Color(hex: 0xc9cdd2))
        }
        .frame(width: 28, height: 31)
    }
}

struct HexShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let cx = rect.midX, cy = rect.midY
        let rx = rect.width / 2 / cos(Double.pi / 6)
        let radius = min(rect.height / 2, rx)
        for i in 0..<6 {
            let angle = (-90.0 + 60.0 * Double(i)) * Double.pi / 180
            let point = CGPoint(x: cx + radius * cos(angle), y: cy + radius * sin(angle))
            if i == 0 { path.move(to: point) } else { path.addLine(to: point) }
        }
        path.closeSubpath()
        return path
    }
}
