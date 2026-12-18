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

    /// 색상(도), 채도(%), 밝기(%)로 만든 색. 시안의 색 값을 같은 식으로 계산한다.
    init(hue: Double, saturation: Double, lightness: Double) {
        let s = min(100, max(0, saturation)) / 100, l = lightness / 100
        let a = s * min(l, 1 - l)
        func part(_ n: Double) -> Double {
            let k = (n + hue / 30).truncatingRemainder(dividingBy: 12)
            return l - a * max(-1, min(k - 3, 9 - k, 1))
        }
        self.init(.sRGB, red: part(0), green: part(8), blue: part(4))
    }
}

/// 밝은 테마와 어두운 테마의 값을 함께 가진 색. 그리는 자리의 테마에 맞는 쪽으로 풀린다.
struct ThemeColor: ShapeStyle, Sendable {
    let light: Color
    let dark: Color

    init(light: UInt32, dark: UInt32) {
        self.light = Color(hex: light)
        self.dark = Color(hex: dark)
    }

    init(light: Color, dark: Color) {
        self.light = light
        self.dark = dark
    }

    func resolve(in environment: EnvironmentValues) -> Color { color(environment.colorScheme) }
    func color(_ scheme: ColorScheme) -> Color { scheme == .dark ? dark : light }
}

/// 프로토타입의 색. 값은 design 레포 `works/2026-11-apis-logo/chat-levels.html`의 두 테마에서 옮겼다.
/// 포인트 색은 두 테마 모두 티타늄 계열이다(어두운 테마는 바탕에 맞게 밝힌 것, Dennis 2026-12-02). 마크 자체의 색은 따로 둔다.
enum Theme {
    static let background = ThemeColor(light: 0xf3f4f5, dark: 0x000000)
    static let panel = ThemeColor(light: 0xffffff, dark: 0x0a0a0c)
    /// 채팅 틀의 위쪽 160pt에 깔리는 옅은 빛.
    static let panelTop = ThemeColor(light: 0xfbfbfc, dark: 0x0e0e11)
    static let card = ThemeColor(light: 0xffffff, dark: 0x111215)
    static let control = ThemeColor(light: 0xffffff, dark: 0x121316)
    static let line = ThemeColor(light: 0xe2e4e7, dark: 0x24262a)
    static let rail = ThemeColor(light: 0xd6d9dd, dark: 0x2b2d32)
    /// 접힌 턴에서 요청의 고리와 답의 점을 잇는 꺾쇠.
    static let bracket = ThemeColor(light: 0xa9adb4, dark: 0x5a5d65)
    static let text = ThemeColor(light: 0x17181b, dark: 0xeceef1)
    static let secondary = ThemeColor(light: 0x484d54, dark: 0xb1b6bc)
    static let muted = ThemeColor(light: 0x6b7178, dark: 0x7c8289)
    static let dim = ThemeColor(light: 0x868b93, dark: 0x8a8f98)
    /// 답 앞의 점.
    static let accent = ThemeColor(light: 0x7088a9, dark: 0x8fa5c4)
    /// "펼치기"와 "접기" 글자.
    static let accentText = ThemeColor(light: 0x4a6282, dark: 0xa9bdd9)
    /// 통계 사이의 가운뎃점.
    static let separator = ThemeColor(light: 0xb4b8be, dark: 0x4b4e55)
    static let plus = ThemeColor(light: 0x3f7d5a, dark: 0x8fb09a)
    static let minus = ThemeColor(light: 0xa2574a, dark: 0xb58f86)
    static let bubble = ThemeColor(light: 0xeff0f2, dark: 0x1a1b1f)
    static let bubbleLine = ThemeColor(light: 0xe1e3e6, dark: 0x292b30)
    static let chip = ThemeColor(light: 0xf5f6f7, dark: 0x131417)
    static let chipLine = ThemeColor(light: 0xe2e4e7, dark: 0x25272b)
    static let chipText = ThemeColor(light: 0x2a2d31, dark: 0xd9dce0)
    static let node = ThemeColor(light: 0xffffff, dark: 0x121316)
    static let nodeLine = ThemeColor(light: 0xc7cbd0, dark: 0x383b41)
    static let nodeText = ThemeColor(light: 0x4a4f56, dark: 0xc9cdd2)
    static let hover = ThemeColor(light: Color.black.opacity(0.05), dark: Color.white.opacity(0.055))
}

/// 두 테마의 그림자 목록(CSS box-shadow). blur는 CSS의 흐림 반지름이고 SwiftUI의 shadow 반지름에 그대로 쓴다.
struct ThemeShadow: Sendable {
    struct Layer: Sendable { var x, y, blur: Double; var color: Color }
    let light: [Layer]
    let dark: [Layer]
    func layers(_ scheme: ColorScheme) -> [Layer] { scheme == .dark ? dark : light }
}

extension View {
    /// 시안의 box-shadow 목록을 그대로 건다.
    func themeShadow(_ s: ThemeShadow, _ scheme: ColorScheme) -> some View {
        let l = s.layers(scheme)
        return self
            .shadow(color: l.count > 1 ? l[1].color : .clear, radius: l.count > 1 ? l[1].blur / 2 : 0, x: l.count > 1 ? l[1].x : 0, y: l.count > 1 ? l[1].y : 0)
            .shadow(color: l.first?.color ?? .clear, radius: (l.first?.blur ?? 0) / 2, x: l.first?.x ?? 0, y: l.first?.y ?? 0)
    }
}

func lerp(_ a: Double, _ b: Double, _ t: Double) -> Double { a + (b - a) * t }
func clamp01(_ x: Double) -> Double { min(1, max(0, x)) }
/// 0과 1 사이를 천천히 출발해 천천히 멎는 곡선으로 잇는다.
func smooth(_ x: Double) -> Double {
    let t = clamp01(x)
    return t * t * (3 - 2 * t)
}

extension Tok {
    /// 고른 줄·「새 티켓」의 바탕(밝음: 판 색)
    static let glassOn = ThemeColor(light: Color(hex: 0xffffff), dark: Color(.sRGB, red: 1, green: 1, blue: 1, opacity: 0.10))
    /// 고른 단추의 칩(밝음: 칩 색)
    static let glassChip = ThemeColor(light: Color(hex: 0xf5f6f7), dark: Color(.sRGB, red: 1, green: 1, blue: 1, opacity: 0.07))
    /// 고른 것의 테두리(밝음: 선 색)
    static let glassLine = ThemeColor(light: Color(hex: 0xe2e4e7), dark: Color(.sRGB, red: 1, green: 1, blue: 1, opacity: 0.08))
}
