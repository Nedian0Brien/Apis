import SwiftUI

// 컴포저 아래 줄의 모델 칩: 지금 모델과 생각 깊이를 보이고, 누르면 둘을 고르는 풍선이 뜬다(intent_panes-drag).
// 고를 수 있는 값과 적용은 커진 마크와 같은 길(`options`, `shown`, `choose`)을 쓴다: 대화 화면이면 연 티켓에 다음 턴부터, 칸반·새 티켓이면 새 티켓의 값.

struct ModelChip: View {
    static let restFill = ThemeColor(light: Color.black.opacity(0.04), dark: Color.white.opacity(0.06))
    static let hoverFill = ThemeColor(light: Color.black.opacity(0.08), dark: Color.white.opacity(0.11))
    let model: ZoomModel
    /// 커진 마크가 나올 마크: "board"(칸반 받침), "new"(새 티켓 화면), nil(대화 받침의 레일 마크)
    var mark: String? = nil
    /// 좁은 컴포저: 생각 깊이를 빼고 모델 이름만
    var compact = false
    @State private var hover = false

    var body: some View {
        let effort = model.shown("effort")
        let open = model.overlayOpen && model.overlayKey == "model"
        Button(action: openMark) {
            HStack(spacing: 5) {
                Text(model.shown("model")).foregroundStyle(Tok.sub)
                if !compact && !effort.isEmpty { Text(effort).foregroundStyle(Tok.muted) }
                SVGIcon(d: "M6 9.5l6 6 6-6").frame(width: 10, height: 10).foregroundStyle(Tok.muted)
            }
            .font(.system(size: 12.5))
            .lineLimit(1)
            .padding(.horizontal, 8).frame(height: 28)
            // 쉴 때도 옅은 바탕으로 누를 수 있는 것임을 보인다. 가리키거나 열면 한 단 진하게
            .background(open || hover ? ModelChip.hoverFill : ModelChip.restFill, in: RoundedRectangle(cornerRadius: 8))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .onHover { hover = $0 }
        .help("모델과 설정")
        .accessibilityLabel("모델과 설정 열기")
        .onAppear {
            // 확인용(`-shotmodel YES`): 마크의 자리를 잰 뒤 커진 마크를 열어 둔다
            if UserDefaults.standard.bool(forKey: "shotmodel") { DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { openMark() } }
        }
    }

    /// 칩은 지금 값을 보이는 입구다: 누르면 이 컴포저의 마크가 커지며 모델 면이 펼쳐진다(마크를 눌러 여는 설정과 같다)
    private func openMark() {
        model.overlayFrom = mark.flatMap { model.markRects[$0] }
        model.overlayKey = "model"
        model.overlayOpen = true
    }
}
