import SwiftUI

// Apis 마크의 그림. 기준: design `works/2026-11-apis-logo/chat-input.html`의 darkMark·lightMark와 `.mark` 스타일(마크의 원본은 mark-alive.html).
// 그림 좌표는 시안과 같은 512 상자이고 30~482를 그린다(viewBox="30 30 452 452").

/// 마크의 상태(시안의 data-state). 가운데 셀의 색과 면의 빛을 정한다.
enum MarkState: String, Sendable, CaseIterable {
    case idle, listening, running
    case needsInput = "needs_input"
    case done, failed

    var label: String {
        switch self {
        case .idle: "명령을 기다림"
        case .listening: "듣는 중"
        case .running: "일하는 중"
        case .needsInput: "답을 기다림"
        case .done: "마침"
        case .failed: "실패"
        }
    }
}

/// 상태마다의 색. 시안의 `.mark`와 `.mark[data-state=…]`의 변수 값 그대로다.
struct MarkColors: Sendable {
    var c0 = Color(hex: 0xf3f0ea), c1 = Color(hex: 0xbdb5a8), c2 = Color(hex: 0x7d766b)         // 다크의 가운데 셀
    var tint = Color(hex: 0xdce8fb), tint2 = Color(hex: 0x8eb0e3), halo = Color(hex: 0x5b8fe0)    // 다크의 빛과 번짐
    var lc0 = Color(hex: 0xa6b5c9), lc1 = Color(hex: 0x7088a9), lc2 = Color(hex: 0x4d637f)       // 라이트의 가운데 셀
    var lit0 = Color(hex: 0xf7fbff), lit1 = Color(hex: 0xc2d6f0), bloom = Color(hex: 0x5c88c1)   // 라이트의 빛과 번짐

    static func of(_ s: MarkState) -> MarkColors {
        var m = MarkColors()
        switch s {
        case .idle, .listening: break
        case .running:
            m.c0 = Color(hex: 0xffffff); m.c1 = Color(hex: 0xeef1f4); m.c2 = Color(hex: 0xb9c0c7)
            m.lc0 = Color(hex: 0xb5c9e3); m.lc1 = Color(hex: 0x648dc4); m.lc2 = Color(hex: 0x3c679f)
        case .needsInput:
            m.c0 = Color(hex: 0xf7e9cb); m.c1 = Color(hex: 0xd6b77a); m.c2 = Color(hex: 0x957a48)
            m.tint = Color(hex: 0xf6e3b8); m.tint2 = Color(hex: 0xd4a54e); m.halo = Color(hex: 0xdc9c2c)
            m.lc0 = Color(hex: 0xf0c56c); m.lc1 = Color(hex: 0xd39a2c); m.lc2 = Color(hex: 0x9c6e14)
            m.lit0 = Color(hex: 0xfff8e6); m.lit1 = Color(hex: 0xffd98a); m.bloom = Color(hex: 0xe5a52c)
        case .done:
            m.c0 = Color(hex: 0xe2f0e6); m.c1 = Color(hex: 0xa6caaf); m.c2 = Color(hex: 0x5f856a)
            m.tint = Color(hex: 0xd9f0df); m.tint2 = Color(hex: 0x86c39a); m.halo = Color(hex: 0x46b06a)
            m.lc0 = Color(hex: 0x8fd0a2); m.lc1 = Color(hex: 0x4fa66d); m.lc2 = Color(hex: 0x2f7a4a)
            m.lit0 = Color(hex: 0xf2fbf4); m.lit1 = Color(hex: 0xb4e6c2); m.bloom = Color(hex: 0x3fae68)
        case .failed:
            m.c0 = Color(hex: 0xf4dedb); m.c1 = Color(hex: 0xd19d95); m.c2 = Color(hex: 0x8c5a55)
            m.lc0 = Color(hex: 0xeda093); m.lc1 = Color(hex: 0xd0604f); m.lc2 = Color(hex: 0x9c3c2e)
        }
        return m
    }

    /// 눈 자리 글자의 색: 라이트는 --lc1, 다크는 --c1(시안의 color-mix).
    func glyph(_ scheme: ColorScheme) -> Color { scheme == .dark ? c1 : lc1 }
}

/// 한 시각의 마크 그림에 필요한 값. 몸짓(Creature)이 시각마다 채운다.
struct MarkFrame {
    var state: MarkState = .idle
    var glow: [Double] = Array(repeating: 0, count: 6)     // 면마다 빛의 세기(.glow의 opacity)
    var lift: [Double] = Array(repeating: 0, count: 6)     // 면마다 바깥으로 솟는 거리(그림 단위, swell)
    var coreOffset = CGSize.zero                            // 눈의 자리(그림 단위)
    var coreScale = CGSize(width: 1, height: 1)             // 숨(scale)과 깜빡임(scaleY)
    var coreOpacity = 1.0
    /// 면마다 바탕의 투명도(첫 실행 안내의 빈 면: 아직 정하지 않은 값의 면은 옅다)
    var fill: [Double] = Array(repeating: 1, count: 6)
    /// 벌어짐: 안쪽 꼭짓점마다 0(닫힘)~1(벌어짐), 가운데에 그려지는 도구 그림과 그려진 정도
    var open: [Double] = Array(repeating: 0, count: 6)
    var icon: String?
    var iconDraw = 0.0
    /// 벌어진 정도의 평균(시안의 m: 0~1.15)
    var spread: Double { min(1.15, max(0, open.reduce(0, +) / 6)) }
    /// 다크의 면 바탕 투명도(.base)와 라이트의 가라앉은 빛깔(.dull)
    var base: Double { state == .running ? 0.46 : state == .failed ? 0.4 : 1 }
    var dull: Double { state == .running ? 0.5 : state == .failed ? 0.62 : 0 }
}

enum MarkRenderer {
    static let outer = 178.0, inner = 104.0, core = 40.0
    static let lightDir = -105.0 * Double.pi / 180
    static let rank = [2.0, 1.0, 0.0, 0.0, 1.0, 2.0]
    static let seam = Color(hex: 0x050506)
    /// 다크의 면 바탕 색(시안의 DARK)
    static let darkFaces: [Color] = [0xe5e5e6, 0x8b8e92, 0x3f444b, 0x5d6167, 0xbcbec0, 0xfcfcfc].map { Color(hex: $0) }

    static func vertex(_ r: Double, _ i: Int) -> CGPoint {
        let a = (-90.0 + 60.0 * Double(i)) * Double.pi / 180
        return CGPoint(x: 256 + r * cos(a), y: 256 + r * sin(a))
    }
    static func hex(_ r: Double) -> Path {
        var p = Path()
        for i in 0..<6 { i == 0 ? p.move(to: vertex(r, i)) : p.addLine(to: vertex(r, i)) }
        p.closeSubpath()
        return p
    }
    static func normal(_ i: Int) -> (Double, Double) {
        let a = (-60.0 + 60.0 * Double(i)) * Double.pi / 180
        return (cos(a), sin(a))
    }
    static func mid(_ a: CGPoint, _ b: CGPoint) -> CGPoint { CGPoint(x: (a.x + b.x) / 2, y: (a.y + b.y) / 2) }
    static func shift(_ p: CGPoint, _ n: (Double, Double), _ d: Double) -> CGPoint { CGPoint(x: p.x + n.0 * d, y: p.y + n.1 * d) }

    /// 마크를 그린다. size는 마크 상자의 크기다.
    static func draw(_ ctx: inout GraphicsContext, size: CGSize, frame: MarkFrame, scheme: ColorScheme) {
        let scale = min(size.width, size.height) / 452
        var c = ctx
        c.scaleBy(x: scale, y: scale)
        c.translateBy(x: -30, y: -30)
        let colors = MarkColors.of(frame.state)
        if scheme == .dark { drawDark(&c, frame, colors, scale) } else { drawLight(&c, frame, colors, scale) }
        drawCore(&c, frame, colors, scheme, scale)
        drawIcon(&c, frame, scheme)
    }

    /// 안쪽 꼭짓점: 벌어진 만큼 104에서 152까지 바깥으로(채팅 모션 시안의 RI + 48 × pos)
    static func innerVertices(_ f: MarkFrame) -> [CGPoint] { (0..<6).map { vertex(inner + 48 * f.open[$0], $0) } }

    /// 벌어진 동안 가운데에 선으로 그려지는 도구 그림(채팅 모션 시안의 .ico: 172 상자, 글자색).
    private static func drawIcon(_ c: inout GraphicsContext, _ f: MarkFrame, _ scheme: ColorScheme) {
        guard let icon = f.icon else { return }
        let k = f.spread, o = clamp01(k * 1.3 - 0.3)
        guard o > 0.001, f.iconDraw > 0.001 else { return }
        var g = c
        g.opacity = o
        g.translateBy(x: 256, y: 256); g.scaleBy(x: 0.55 + 0.45 * k, y: 0.55 + 0.45 * k); g.translateBy(x: -256, y: -256)
        g.translateBy(x: 170, y: 170); g.scaleBy(x: 172 / 24, y: 172 / 24)
        let path = SVGPath.path(ChatIcon.d(icon)).trimmedPath(from: 0, to: f.iconDraw)
        g.stroke(path, with: .color(Tok.fg.color(scheme)), style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
    }

    // MARK: 다크(은색 금속): 면 바탕, 면마다 빛(번짐과 색 있는 면)
    private static func drawDark(_ c: inout GraphicsContext, _ f: MarkFrame, _ m: MarkColors, _ scale: Double) {
        let o = (0..<6).map { vertex(outer, $0) }, n = innerVertices(f)
        var faces: [Path] = [], grads: [(CGPoint, CGPoint)] = []
        for i in 0..<6 {
            let j = (i + 1) % 6, nm = normal(i), d = f.lift[i]
            var p = Path()
            p.move(to: shift(o[i], nm, d)); p.addLine(to: shift(o[j], nm, d)); p.addLine(to: shift(n[j], nm, d)); p.addLine(to: shift(n[i], nm, d)); p.closeSubpath()
            faces.append(p)
            grads.append((mid(shift(o[i], nm, d), shift(o[j], nm, d)), mid(shift(n[i], nm, d), shift(n[j], nm, d))))
        }
        for i in 0..<6 {
            var b = c
            b.opacity = f.base * f.fill[i]
            b.fill(faces[i], with: .color(darkFaces[i]))
            var s = c
            s.opacity = f.fill[i]
            s.stroke(faces[i], with: .color(seam), style: StrokeStyle(lineWidth: 5, lineJoin: .round))
        }
        for i in 0..<6 where f.glow[i] > 0.001 {
            c.drawLayer { l in
                l.opacity = f.glow[i] * 0.95
                l.addFilter(.blur(radius: 28 * scale))   // stdDeviation 14의 두 배(SwiftUI의 흐림 반지름)
                l.fill(faces[i], with: .color(m.halo))
            }
            var g = c
            g.opacity = f.glow[i]
            let grad = Gradient(stops: [.init(color: m.tint, location: 0), .init(color: m.tint, location: 0.35), .init(color: m.tint2, location: 1)])
            g.fill(faces[i], with: .linearGradient(grad, startPoint: grads[i].0, endPoint: grads[i].1))
            g.stroke(faces[i], with: .color(seam), style: StrokeStyle(lineWidth: 5, lineJoin: .round))
        }
    }

    // MARK: 라이트(페일 티타늄): 그림자, 면, 깎인 모서리, 가라앉은 빛깔, 빛과 번짐
    static func parts(_ h: Double, _ s: Double, _ l: Double) -> [Double] {
        let s = min(100, max(0, s)) / 100, l = l / 100
        let a = s * min(l, 1 - l)
        return [0.0, 8.0, 4.0].map { k0 in
            let k = (k0 + h / 30).truncatingRemainder(dividingBy: 12)
            return l - a * max(-1, min(k - 3, 9 - k, 1))
        }
    }
    static let metalLow = parts(214, 11, 66), metalHigh = parts(214, 33, 98.5)
    static let shade = Color(hue: 214, saturation: 10.5, lightness: 68)
    static let cast = Color(hue: 214, saturation: 31, lightness: 23)
    static func metal(_ v: Double) -> Color {
        let k = pow(clamp01(v), 0.9)
        return Color(.sRGB, red: metalLow[0] + (metalHigh[0] - metalLow[0]) * k, green: metalLow[1] + (metalHigh[1] - metalLow[1]) * k, blue: metalLow[2] + (metalHigh[2] - metalLow[2]) * k)
    }

    private static func drawLight(_ c: inout GraphicsContext, _ f: MarkFrame, _ m: MarkColors, _ scale: Double) {
        let o = (0..<6).map { vertex(outer, $0) }, n = innerVertices(f)
        let inset = 3.5 / sin(Double.pi / 3)
        struct Face { var path = Path(); var q: [CGPoint] = []; var nm = (0.0, 0.0); var t = 0.0 }
        var faces: [Face] = []
        for i in 0..<6 {
            let j = (i + 1) % 6, nm = normal(i), d = f.lift[i]
            let a = shift(o[i], nm, d), b = shift(o[j], nm, d), cc = shift(n[j], nm, d), dd = shift(n[i], nm, d)
            let len = hypot(b.x - a.x, b.y - a.y), ux = (b.x - a.x) / len * inset, uy = (b.y - a.y) / len * inset
            let q = [CGPoint(x: a.x + ux, y: a.y + uy), CGPoint(x: b.x - ux, y: b.y - uy), CGPoint(x: cc.x - ux, y: cc.y - uy), CGPoint(x: dd.x + ux, y: dd.y + uy)]
            var face = Face(); face.q = q; face.nm = nm
            face.t = (cos(atan2(nm.1, nm.0) - lightDir) + 1) / 2
            face.path.move(to: q[0]); q[1...].forEach { face.path.addLine(to: $0) }; face.path.closeSubpath()
            faces.append(face)
        }
        func line(_ a: CGPoint, _ b: CGPoint, _ nm: (Double, Double), _ d: Double) -> Path {
            var p = Path(); p.move(to: shift(a, nm, d)); p.addLine(to: shift(b, nm, d)); return p
        }
        // 그림자 둘(넓은 것과 가까운 것). 흐림 반지름은 시안 stdDeviation의 두 배.
        c.drawLayer { l in
            l.addFilter(.shadow(color: cast.opacity(0.17), radius: 30 * scale, x: 5 * scale, y: 20 * scale))
            l.addFilter(.shadow(color: cast.opacity(0.24), radius: 6.4 * scale, x: 1.5 * scale, y: 6 * scale))
            for (i, face) in faces.enumerated() {
                var l = l
                l.opacity = f.fill[i]
                let t = face.t
                let grad = Gradient(stops: [.init(color: metal(t + 0.1), location: 0), .init(color: metal(t), location: 0.55), .init(color: metal(t - 0.14), location: 1)])
                l.fill(face.path, with: .linearGradient(grad, startPoint: mid(face.q[0], face.q[1]), endPoint: mid(face.q[3], face.q[2])))
                l.stroke(line(face.q[0], face.q[1], face.nm, -2.2), with: .color(.white.opacity(0.5 + 0.5 * t)), lineWidth: 3.4)
                l.stroke(line(face.q[3], face.q[2], face.nm, 2), with: .color(shade.opacity(0.75 - 0.35 * t)), lineWidth: 3)
                if f.dull > 0 { l.fill(face.path, with: .color(shade.opacity(f.dull))) }
            }
        }
        for (i, face) in faces.enumerated() where f.glow[i] > 0.001 {
            c.drawLayer { l in
                l.opacity = f.glow[i] * 0.8
                l.addFilter(.blur(radius: 26 * scale))
                l.fill(face.path, with: .color(m.bloom))
            }
            var g = c
            g.opacity = f.glow[i]
            let grad = Gradient(stops: [.init(color: m.lit0, location: 0), .init(color: m.lit0, location: 0.3), .init(color: m.lit1, location: 1)])
            g.fill(face.path, with: .linearGradient(grad, startPoint: mid(face.q[0], face.q[1]), endPoint: mid(face.q[3], face.q[2])))
            g.stroke(line(face.q[0], face.q[1], face.nm, -2.4), with: .color(.white), lineWidth: 3.8)
        }
    }

    // MARK: 가운데 셀(눈): 자리, 숨과 깜빡임, 그림자(라이트)
    private static func drawCore(_ c: inout GraphicsContext, _ f: MarkFrame, _ m: MarkColors, _ scheme: ColorScheme, _ scale: Double) {
        // 벌어지면 가운데 셀(눈)은 작아지며 사라진다(시안의 .unf: 투명도 1 − 1.25m, 크기 1 − 0.75m)
        let unfold = f.spread
        let unfoldOpacity = max(0, 1 - unfold * 1.25), unfoldScale = max(0.2, 1 - 0.75 * unfold)
        guard f.coreOpacity * unfoldOpacity > 0.001 else { return }
        var k = c
        k.translateBy(x: 256, y: 256); k.scaleBy(x: unfoldScale, y: unfoldScale); k.translateBy(x: -256, y: -256)
        k.translateBy(x: 256 + f.coreOffset.width, y: 256 + f.coreOffset.height)
        k.scaleBy(x: f.coreScale.width, y: f.coreScale.height)
        k.translateBy(x: -256, y: -256)
        k.opacity = f.coreOpacity * unfoldOpacity
        let cols = scheme == .dark ? [m.c0, m.c1, m.c2] : [m.lc0, m.lc1, m.lc2]
        let grad = Gradient(stops: [.init(color: cols[0], location: 0), .init(color: cols[1], location: 0.5), .init(color: cols[2], location: 1)])
        let shading = GraphicsContext.Shading.linearGradient(grad, startPoint: CGPoint(x: 228, y: 216), endPoint: CGPoint(x: 284, y: 296))
        if scheme == .dark { k.fill(hex(core), with: shading); return }
        k.drawLayer { l in
            l.addFilter(.shadow(color: cast.opacity(0.17), radius: 14 * scale, x: 2.5 * scale, y: 9 * scale))
            l.addFilter(.shadow(color: cast.opacity(0.24), radius: 3.2 * scale, x: 0.8 * scale, y: 3 * scale))
            l.fill(hex(core), with: shading)
        }
    }
}

/// 상태만 주는 간단한 마크(대화 줄 끝, 칸반 카드). 상태에 맞는 몸짓으로 산다.
struct ApisMark: View {
    var state: MarkState
    var body: some View { CreatureView(mood: Mood.of(state)) }
}
