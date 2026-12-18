#if DEBUG
import SwiftUI

/// 확인 인자 `-measurecheck`: 대화 칸이 잰 줄 수(`TextMeasure.lines`, CoreText)와 SwiftUI `Text`가 실제로 그린 줄 수를 견준다.
/// 다르면 고정 높이 프레임을 넘쳐 다음 블록과 겹치므로, 폰 폭에서 한글 문단을 여럿 그려 어긋나는 것을 찾는다.
@MainActor
enum MeasureCheck {
    static func run() {
        let words = ["임시", "스크립트로", "확인했고,", "결과는", "모두", "통과했습니다.", "이", "레포에는", "테스트", "러너가", "없어서", "검증", "본문을", "대소문자", "섞어", "검색한", "경우", "제목과", "notes.ts의", "search()를", "고쳤습니다.", "한글", "IndexedDB", "SQLite", "파일", "하나에"]
        var rng = SystemRandomNumberGenerator()
        var checked = 0, wrong = 0
        for width in stride(from: 240.0, through: 330.0, by: 6) {
            for _ in 0..<40 {
                let n = Int.random(in: 4...28, using: &rng)
                var picked = (0..<n).map { _ in words.randomElement(using: &rng)! }
                // 절반은 마크다운: 굵게, 인라인 코드, 목록
                let markup = Bool.random(using: &rng)
                if markup {
                    picked[0] = "**\(picked[0])**"
                    if n > 3 { picked[2] = "`\(picked[2])`" }
                    if n > 8 { picked[n / 2] = "\n- " + picked[n / 2] }
                }
                let text = picked.joined(separator: " ")
                let measured = TextMeasure.lines(text, size: ChatMetrics.textSize, width: width)
                var prose = AttributedString(text)
                if markup, case .prose(let p)? = ChatMarkdown.blocks(text).first { prose = p }
                let view = Text(prose).font(.system(size: ChatMetrics.textSize)).lineHeight(.exact(points: ChatMetrics.lineBox))
                    .frame(width: width, alignment: .leading).fixedSize(horizontal: false, vertical: true)
                let r = ImageRenderer(content: view)
                let h = r.uiImage.map { Double($0.size.height) } ?? 0
                let drawn = Int((h / ChatMetrics.lineBox).rounded())
                checked += 1
                if drawn != measured { wrong += 1; print("MEASURE w=\(width) measured=\(measured) drawn=\(drawn) | \(text)") }
            }
        }
        print("MEASURE done checked=\(checked) wrong=\(wrong)")
    }
}
#endif
