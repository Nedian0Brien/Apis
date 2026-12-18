#if os(macOS)
import AppKit
#else
import UIKit
#endif
import SwiftUI

/// 답의 코드 블록에 칠하는 색. 채도를 낮춰 `Tok.inset`의 두 바탕(#f7f8f9, #0e0f11) 모두에서 읽히게 했다.
/// 시안에 있는 색은 `Tok`을 그대로 쓰고, 시안에 없는 숫자·타입 색만 여기서 정한다(Tokens.swift는 만든 파일이라 고치지 않는다).
enum CodeColors {
    /// 예약어: "펼치기" 글자와 같은 티타늄 파랑.
    static let keyword = Tok.accentText
    /// 문자열: 더한 줄의 초록.
    static let string = Tok.plus
    /// 주석: 흐린 글자.
    static let comment = Tok.muted
    /// 숫자: 옅은 흙빛.
    static let number = ThemeColor(light: 0x8f6a45, dark: 0xc8a57e)
    /// 대문자로 시작하는 타입: 회색이 섞인 보라.
    static let type = ThemeColor(light: 0x6a5f94, dark: 0xaea6cf)

    /// AttributedString에 넣는 색. 캐시한 글을 두 테마에서 함께 쓰도록 그리는 자리의 모양(appearance)에 맞춰 풀리는 색으로 만든다.
    static func dynamic(_ color: ThemeColor) -> Color {
        let light = color.light, dark = color.dark
        #if os(macOS)
        return Color(nsColor: NSColor(name: nil) { appearance in
            appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua ? NSColor(dark) : NSColor(light)
        })
        #else
        return Color(uiColor: UIColor { traits in traits.userInterfaceStyle == .dark ? UIColor(dark) : UIColor(light) })
        #endif
    }
}
