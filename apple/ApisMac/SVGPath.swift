import SwiftUI

/// 시안의 SVG 경로 문자열(`d` 속성)을 그대로 읽어 SwiftUI `Path`로 만든다. 아이콘과 수면 모자를 손으로 다시 그리지 않으려고 둔다.
/// M L H V C S Q T A Z와 그 상대 명령(소문자), 쉼표 없이 붙여 쓴 수(`.5.5`), 붙여 쓴 호의 깃발(`0 013 3`)을 읽는다.
enum SVGPath {
    nonisolated(unsafe) private static var cache: [String: Path] = [:]   // lock으로 지킨다
    private static let lock = NSLock()

    static func path(_ d: String) -> Path {
        lock.lock(); defer { lock.unlock() }
        if let p = cache[d] { return p }
        let p = parse(d)
        cache[d] = p
        return p
    }

    private struct Scanner {
        let s: [Character]
        var i = 0
        init(_ text: String) { s = Array(text) }
        mutating func skip() { while i < s.count, s[i] == " " || s[i] == "," || s[i] == "\n" || s[i] == "\t" { i += 1 } }
        mutating func command() -> Character? {
            skip()
            guard i < s.count, s[i].isLetter else { return nil }
            defer { i += 1 }
            return s[i]
        }
        var hasNumber: Bool {
            var j = i
            while j < s.count, s[j] == " " || s[j] == "," { j += 1 }
            guard j < s.count else { return false }
            return s[j].isNumber || s[j] == "-" || s[j] == "+" || s[j] == "."
        }
        mutating func number() -> Double {
            skip()
            var t = ""
            if i < s.count, s[i] == "-" || s[i] == "+" { t.append(s[i]); i += 1 }
            var dot = false, exp = false
            while i < s.count {
                let c = s[i]
                if c.isNumber { t.append(c) }
                else if c == ".", !dot, !exp { dot = true; t.append(c) }
                else if c == "e" || c == "E", !exp { exp = true; t.append(c); if i + 1 < s.count, s[i + 1] == "-" || s[i + 1] == "+" { i += 1; t.append(s[i]) } }
                else { break }
                i += 1
            }
            return Double(t) ?? 0
        }
        /// 호의 깃발은 0이나 1 한 글자다. 뒤의 수와 붙어 있어도 한 글자만 읽는다.
        mutating func flag() -> Bool {
            skip()
            guard i < s.count else { return false }
            defer { i += 1 }
            return s[i] == "1"
        }
    }

    static func parse(_ d: String) -> Path {
        var path = Path()
        var sc = Scanner(d)
        var cur = CGPoint.zero, start = CGPoint.zero
        var lastCtrl: CGPoint? = nil, lastQuad: CGPoint? = nil
        var cmd: Character? = nil
        while true {
            if let c = sc.command() { cmd = c } else if !sc.hasNumber { break }
            guard let c = cmd else { break }
            let rel = c.isLowercase
            func pt() -> CGPoint {
                let x = sc.number(), y = sc.number()
                return rel ? CGPoint(x: cur.x + x, y: cur.y + y) : CGPoint(x: x, y: y)
            }
            switch c.lowercased() {
            case "m":
                cur = pt(); start = cur; path.move(to: cur)
                cmd = rel ? "l" : "L"   // 뒤따르는 좌표는 선이다
                lastCtrl = nil; lastQuad = nil
            case "l":
                cur = pt(); path.addLine(to: cur); lastCtrl = nil; lastQuad = nil
            case "h":
                let x = sc.number(); cur = CGPoint(x: rel ? cur.x + x : x, y: cur.y); path.addLine(to: cur); lastCtrl = nil; lastQuad = nil
            case "v":
                let y = sc.number(); cur = CGPoint(x: cur.x, y: rel ? cur.y + y : y); path.addLine(to: cur); lastCtrl = nil; lastQuad = nil
            case "c":
                let c1 = pt(), c2 = pt(), p = pt()
                path.addCurve(to: p, control1: c1, control2: c2); lastCtrl = c2; cur = p; lastQuad = nil
            case "s":
                let c1 = lastCtrl.map { CGPoint(x: 2 * cur.x - $0.x, y: 2 * cur.y - $0.y) } ?? cur
                let c2 = pt(), p = pt()
                path.addCurve(to: p, control1: c1, control2: c2); lastCtrl = c2; cur = p; lastQuad = nil
            case "q":
                let q = pt(), p = pt()
                path.addQuadCurve(to: p, control: q); lastQuad = q; cur = p; lastCtrl = nil
            case "t":
                let q = lastQuad.map { CGPoint(x: 2 * cur.x - $0.x, y: 2 * cur.y - $0.y) } ?? cur
                let p = pt()
                path.addQuadCurve(to: p, control: q); lastQuad = q; cur = p; lastCtrl = nil
            case "a":
                let rx = sc.number(), ry = sc.number(), rot = sc.number()
                let large = sc.flag(), sweep = sc.flag()
                let p = pt()
                arc(&path, from: cur, to: p, rx: rx, ry: ry, rotation: rot, large: large, sweep: sweep)
                cur = p; lastCtrl = nil; lastQuad = nil
            case "z":
                path.closeSubpath(); cur = start; lastCtrl = nil; lastQuad = nil
                cmd = nil
            default:
                return path
            }
        }
        return path
    }

    /// SVG 호(끝점 표기)를 베지어 곡선으로 바꾼다(SVG 명세의 F.6 변환).
    private static func arc(_ path: inout Path, from p0: CGPoint, to p1: CGPoint, rx rxIn: Double, ry ryIn: Double, rotation: Double, large: Bool, sweep: Bool) {
        var rx = abs(rxIn), ry = abs(ryIn)
        if rx == 0 || ry == 0 || p0 == p1 { path.addLine(to: p1); return }
        let phi = rotation * .pi / 180, cosP = cos(phi), sinP = sin(phi)
        let dx = (p0.x - p1.x) / 2, dy = (p0.y - p1.y) / 2
        let x1 = cosP * dx + sinP * dy, y1 = -sinP * dx + cosP * dy
        let lambda = (x1 * x1) / (rx * rx) + (y1 * y1) / (ry * ry)
        if lambda > 1 { rx *= sqrt(lambda); ry *= sqrt(lambda) }
        let num = rx * rx * ry * ry - rx * rx * y1 * y1 - ry * ry * x1 * x1
        let den = rx * rx * y1 * y1 + ry * ry * x1 * x1
        var co = sqrt(max(0, num / den))
        if large == sweep { co = -co }
        let cx1 = co * rx * y1 / ry, cy1 = -co * ry * x1 / rx
        let cx = cosP * cx1 - sinP * cy1 + (p0.x + p1.x) / 2
        let cy = sinP * cx1 + cosP * cy1 + (p0.y + p1.y) / 2
        func angle(_ ux: Double, _ uy: Double, _ vx: Double, _ vy: Double) -> Double {
            let a = atan2(ux * vy - uy * vx, ux * vx + uy * vy)
            return a
        }
        let t1 = angle(1, 0, (x1 - cx1) / rx, (y1 - cy1) / ry)
        var dt = angle((x1 - cx1) / rx, (y1 - cy1) / ry, (-x1 - cx1) / rx, (-y1 - cy1) / ry)
        if !sweep && dt > 0 { dt -= 2 * .pi } else if sweep && dt < 0 { dt += 2 * .pi }
        let segments = max(1, Int(ceil(abs(dt) / (.pi / 2))))
        let delta = dt / Double(segments)
        let k = 4.0 / 3.0 * tan(delta / 4)
        var t = t1
        for _ in 0..<segments {
            let c1 = cos(t), s1 = sin(t), c2 = cos(t + delta), s2 = sin(t + delta)
            func map(_ x: Double, _ y: Double) -> CGPoint {
                CGPoint(x: cx + cosP * rx * x - sinP * ry * y, y: cy + sinP * rx * x + cosP * ry * y)
            }
            let q1 = map(c1 - k * s1, s1 + k * c1)
            let q2 = map(c2 + k * s2, s2 - k * c2)
            let e = map(c2, s2)
            path.addCurve(to: e, control1: q1, control2: q2)
            t += delta
        }
    }
}

/// 시안의 아이콘(24×24 상자, 선 2, 둥근 끝과 모서리)을 그대로 그린다.
struct SVGIcon: View {
    let d: String
    var lineWidth: Double = 2
    var filled = false

    var body: some View {
        Canvas { context, size in
            let scale = min(size.width, size.height) / 24
            var c = context
            c.translateBy(x: (size.width - 24 * scale) / 2, y: (size.height - 24 * scale) / 2)
            c.scaleBy(x: scale, y: scale)
            let p = SVGPath.path(d)
            if filled { c.fill(p, with: .foreground) }
            else { c.stroke(p, with: .foreground, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round, lineJoin: .round)) }
        }
    }
}
