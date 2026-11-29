import SwiftUI

extension Color {
    init(hex: UInt32, opacity: Double = 1) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xff) / 255,
            green: Double((hex >> 8) & 0xff) / 255,
            blue: Double(hex & 0xff) / 255,
            opacity: opacity
        )
    }
}

/// 프로토타입의 색. 앱 전체의 바탕색은 아직 정하지 않았고, 로고에 맞춰 검은 바탕을 가정했다.
enum Theme {
    static let background = Color(hex: 0x000000)
    static let panel = Color(hex: 0x0a0a0c)
    static let card = Color(hex: 0x111215)
    static let line = Color(hex: 0x24262a)
    static let rail = Color(hex: 0x2b2d32)
    static let text = Color(hex: 0xeceef1)
    static let secondary = Color(hex: 0xb1b6bc)
    static let muted = Color(hex: 0x7c8289)
    static let accent = Color(hex: 0xbdb5a8)
    static let dim = Color(hex: 0x8a8f98)
    /// 접힌 구간의 점선과 통계 사이의 가운뎃점.
    static let railDot = Color(hex: 0x4b4e55)
    static let plus = Color(hex: 0x8fb09a)
    static let minus = Color(hex: 0xb58f86)
}

func lerp(_ a: Double, _ b: Double, _ t: Double) -> Double { a + (b - a) * t }
func clamp01(_ x: Double) -> Double { min(1, max(0, x)) }
/// 0과 1 사이를 천천히 출발해 천천히 멎는 곡선으로 잇는다.
func smooth(_ x: Double) -> Double {
    let t = clamp01(x)
    return t * t * (3 - 2 * t)
}
