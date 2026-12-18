#if os(macOS)
import AppKit
#else
import UIKit
#endif
import SwiftUI

/// 대화 줄에 줄이 나타나는 움직임. 기준: design `src/chat_kit`(채팅 모션 시안 `chat-motion.html`에서 옮긴 것)과 작업대의 새 턴 장면(`src/canvas.js`의 run).
/// 값은 시안 그대로이고, 모두 시각의 함수다. 줄마다 놓인 시각(`born`)과 도구가 끝난 시각(`landed`)만 알면 된다.
struct ChatMotion {
    /// 지금 시각(초, 기준은 아무 것이나 같기만 하면 된다)
    var now: Double
    /// 줄이 놓인 시각: 걸음의 id, 턴의 id(새 턴), 답은 "<턴 id>-answer".
    var born: [String: Double] = [:]
    /// 도구가 끝난 시각(다음 걸음이 놓인 시각). 없으면 실행 중이다.
    var landed: [String: Double] = [:]

    static let wordGap = 0.078, wordLead = 0.03, landLead = 0.62
    /// 낱말이 차례로 나타나는 것은 이 시각까지다. 그 뒤의 낱말은 함께 나타난다(긴 답을 기다리게 하지 않는다).
    static let wordCap = 1.2
    static func wordDelay(_ i: Int) -> Double { min(Double(i) * wordGap, wordCap) }
    /// 새 말이 다 나타나고 점이 놓일 때까지 걸리는 시간(화면이 그동안만 매 프레임 다시 그린다)
    static let sayDuration = wordLead + wordCap + 0.55 + landLead
    /// 새 줄은 높이로 열린다(작업대 시안의 .grow: 0.18초, cubic-bezier(.25,.46,.45,.94)).
    static let growCurve = CubicBezier(0.25, 0.46, 0.45, 0.94)
    static let glide = CubicBezier(0.22, 1, 0.36, 1)
    static let soft = CubicBezier(0.2, 0.8, 0.2, 1)

    func age(_ id: String) -> Double? { born[id].map { now - $0 } }

    /// 그 턴(또는 그 턴의 걸음·답·도구)이 아직 움직이는 중인지. 아니면 그 턴은 다시 그리지 않아도 된다.
    func animating(_ turnID: String) -> Bool {
        let window = Self.sayDuration + 0.6
        func mine(_ key: String) -> Bool { key == turnID || key.hasPrefix(turnID + "-") }
        return born.contains { mine($0.key) && now - $0.value < window } || landed.contains { mine($0.key) && now - $0.value < window }
    }

    /// 그 줄(걸음 id들)이 아직 움직이는 중인지. 아니면 그 줄은 다시 그리지 않아도 된다.
    func moving(_ ids: [String]) -> Bool {
        let window = Self.sayDuration + 0.6
        return ids.contains { id in
            (born[id].map { now - $0 < window } ?? false) || (landed[id].map { now - $0 < window } ?? false)
        }
    }

    /// 줄의 열린 정도(0~1). 놓인 시각이 없는 줄은 처음부터 있던 것이다.
    func grow(_ id: String) -> Double {
        guard let a = age(id) else { return 1 }
        return Self.growCurve(clamp01(a / 0.18))
    }

    /// 떠오름(요청, 사람이 답한 말): 0.6초 --soft, 투명도 0→1, 8pt 아래에서.
    func rise(_ id: String) -> (opacity: Double, y: Double) {
        guard let a = age(id) else { return (1, 0) }
        let k = Self.soft(clamp01((a - 0.02) / 0.6))
        return (k, 8 * (1 - k))
    }

    /// 말의 낱말 i가 나타난 정도(.ch-w: 0.55초 --soft).
    func word(_ id: String, _ i: Int) -> Double {
        guard let a = age(id) else { return 1 }
        return Self.soft(clamp01((a - Self.wordLead - Self.wordDelay(i)) / 0.55))
    }
    /// 말을 다 쓰고 점이 놓이는 시각(놓인 뒤의 초). 낱말 수가 n이다.
    func landAge(_ id: String, words n: Int) -> Double? {
        age(id).map { $0 - (Self.wordLead + Self.wordDelay(n) + Self.landLead) }
    }
    /// 낱말마다 나타나는 중인지(끝나면 보통의 글로 돌아간다).
    func revealing(_ id: String, words n: Int) -> Bool {
        guard let a = age(id) else { return false }
        return a < Self.wordLead + Self.wordDelay(max(0, n - 1)) + 0.55
    }

    /// 놓이는 점이나 육각형: 0.3배에서 1배로(.6초 --glide), 투명도는 .35초(ease).
    static func landing(_ since: Double?) -> (scale: Double, opacity: Double) {
        guard let s = since else { return (1, 1) }
        if s < 0 { return (0.3, 0) }
        return (0.3 + 0.7 * glide(clamp01(s / 0.6)), CubicBezier.ease(clamp01(s / 0.35)))
    }
    /// 물결(ch-ripple: .9초 --soft, 지연 .1초): 크기 1→2.3, 투명도 .9→0. 아직이면 nil.
    static func ripple(_ since: Double?) -> (scale: Double, opacity: Double)? {
        guard let s = since, s >= 0.1, s < 1.0 else { return nil }
        let k = soft((s - 0.1) / 0.9)
        return (1 + 1.3 * k, 0.9 * (1 - k))
    }

    /// 도구 카드가 들어오는 정도(.55초 --soft): 투명도, 왼쪽 8pt, 흐림 5.
    func enter(_ id: String) -> Double {
        guard let a = age(id) else { return 1 }
        return Self.soft(clamp01((a - 0.02) / 0.55))
    }
    /// 끝난 뒤 결과가 나타난 정도(.5초 --soft).
    func result(_ id: String) -> Double {
        guard born[id] != nil else { return 1 }
        guard let l = landed[id], l <= now else { return 0 }
        return Self.soft(clamp01((now - l) / 0.5))
    }

    /// 선 위 육각형의 꼭짓점 크기: 0.3배에서 1.14배로 차례로 벌어지고, 끝나면 거꾸로 차례로 1배로(스프링 210, 22, 차례 42ms).
    func hexVertices(_ id: String, running static_: Bool) -> [Double] {
        guard let b = born[id] else { return Array(repeating: static_ ? 1.14 : 1, count: 6) }
        return (0..<6).map { v in
            var s = Spring(start: b, from: 0.3)
            let open = b + Double(v) * 0.042
            // 끝날 때 아직 시작하지 않은 벌어짐은 거둔다(시안의 hexTo가 타이머를 지운다)
            if let l = landed[id] {
                if open <= l { s.goals.append((open, 1.14)) }
                s.goals.append((l + Double(5 - v) * 0.042, 1))
            } else { s.goals.append((open, 1.14)) }
            return s.value(now)
        }
    }
    /// 선 위 육각형 안의 도구 그림이 그려진 정도(stroke-dashoffset .75s --soft, 지연 .12s).
    func iconDraw(_ id: String) -> Double {
        guard let a = age(id) else { return 1 }
        return Self.soft(clamp01((a - 0.02 - 0.12) / 0.75))
    }
}

/// 낱말마다 흐림이 걷히며 떠오르는 글(.ch-w: 투명도 0→1, 흐림 7→0, 5pt 아래에서). 줄은 다 쓴 글과 같은 자리에서 꺾는다.
struct WordReveal: View {
    let text: String
    let width: Double
    let color: ThemeColor
    let progress: (Int) -> Double

    var body: some View {
        let words = text.split(separator: " ", omittingEmptySubsequences: false).map(String.init)
        FlowWords(width: width) {
            ForEach(Array(words.enumerated()), id: \.offset) { i, w in
                let k = progress(i)
                Text(w + (i < words.count - 1 ? " " : ""))
                    .font(.system(size: ChatMetrics.textSize))
                    .foregroundStyle(color)
                    .fixedSize()
                    .opacity(k)
                    .blur(radius: 7 * (1 - k))
                    .offset(y: 5 * (1 - k))
            }
        }
        .offset(y: ChatMetrics.textDrop)
    }
}

/// 낱말을 줄 너비 안에 왼쪽부터 늘어놓고, 넘치면 다음 줄로 꺾는다(줄 높이는 글의 줄 높이).
struct FlowWords: Layout {
    let width: Double

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let rows = place(subviews)
        return CGSize(width: width, height: Double(rows.last.map { $0.row + 1 } ?? 1) * ChatMetrics.lineBox)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        for (i, p) in place(subviews).enumerated() {
            let h = subviews[i].sizeThatFits(.unspecified).height
            subviews[i].place(at: CGPoint(x: bounds.minX + p.x, y: bounds.minY + Double(p.row) * ChatMetrics.lineBox + (ChatMetrics.lineBox - h) / 2 - ChatMetrics.textDrop), proposal: .unspecified)
        }
    }

    private func place(_ subviews: Subviews) -> [(x: Double, row: Int)] {
        // 본문 글(15.5)의 띄어쓰기 폭
        let space = (" " as NSString).size(withAttributes: [.font: NSFont.systemFont(ofSize: ChatMetrics.textSize)]).width
        var out: [(Double, Int)] = [], x = 0.0, row = 0
        for s in subviews {
            let w = s.sizeThatFits(.unspecified).width
            // 줄 끝의 띄어쓰기는 넘쳐도 된다(브라우저처럼): 글자 폭만 잰다
            let ink = w - space
            if x > 0, x + ink > width + 0.5 { x = 0; row += 1 }
            out.append((x, row))
            x += w
        }
        return out
    }
}

/// 실행 중인 명령 위로 지나가는 빛(.ch-tc::after: 1.5초 ease-in-out으로 왼쪽 밖에서 오른쪽 밖까지, 100도 띠).
struct Shimmer: View {
    let now: Double
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        GeometryReader { geo in
            let p = CubicBezier.easeInOut((now.truncatingRemainder(dividingBy: 1.5)) / 1.5)
            let shine = scheme == .dark ? Color.white.opacity(0.13) : Color.white.opacity(0.75)
            LinearGradient(stops: [.init(color: .white.opacity(0), location: 0.3), .init(color: shine, location: 0.5), .init(color: .white.opacity(0), location: 0.7)],
                           startPoint: UnitPoint(x: 0, y: 0.41), endPoint: UnitPoint(x: 1, y: 0.59))
                .frame(width: geo.size.width, height: geo.size.height)
                .offset(x: geo.size.width * (2 * p - 1))
        }
        .clipped()
        .allowsHitTesting(false)
    }
}

/// 물결과 선 끝의 빛 색(design `src/chat_kit.css`의 --ch-wave, --ch-trail).
enum MotionTone {
    static let wave = ThemeColor(light: Tok.accent.light.opacity(0.55), dark: Color(.sRGB, red: 143 / 255, green: 165 / 255, blue: 196 / 255, opacity: 0.55))
    static let trail = ThemeColor(light: Tok.accent.light.opacity(0.6), dark: Color(.sRGB, red: 236 / 255, green: 238 / 255, blue: 241 / 255, opacity: 0.55))
}
