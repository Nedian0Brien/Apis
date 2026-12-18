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
    /// 커진 마크가 열린 동안 흐림 위에 얹는 눌린 칩(누르면 닫는다)
    var pressed = false
    @State private var hover = false
    @State private var rect: CGRect = .zero
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        let effort = model.shown("effort")
        let shape = RoundedRectangle(cornerRadius: 8)
        Button { if pressed { closeMark() } else { openMark() } } label: {
            HStack(spacing: 5) {
                Text(model.shown("model")).foregroundStyle(pressed ? Tok.fg : Tok.sub)
                if !compact && !effort.isEmpty { Text(effort).foregroundStyle(Tok.muted) }
                SVGIcon(d: pressed ? "M6 14.5l6-6 6 6" : "M6 9.5l6 6 6-6").frame(width: 10, height: 10).foregroundStyle(pressed ? Tok.accent : Tok.muted)
            }
            .font(.system(size: 12.5))
            .lineLimit(1)
            .padding(.horizontal, 8).frame(height: 28)
            // 쉴 때도 옅은 바탕으로 누를 수 있는 것임을 보인다. 가리키면 한 단 진하게, 눌린 동안은 accent로 칠한다
            .background(fill(shape))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .onHover { hover = $0 }
        .help(pressed ? "닫기" : "모델과 설정")
        .accessibilityLabel(pressed ? "모델과 설정 닫기" : "모델과 설정 열기")
        .onGeometryChange(for: CGRect.self) { $0.frame(in: .named("apisWin")) } action: { rect = $0 }
        .onAppear {
            // 확인용(`-shotmodel YES`): 마크의 자리를 잰 뒤 커진 마크를 열어 둔다
            // 실행 직후의 새 티켓 화면이 아니라 `-shotafter` 뒤에 선 화면의 칩만 연다
            if !pressed && UserDefaults.standard.bool(forKey: "shotmodel") {
                let at = Double(UserDefaults.standard.integer(forKey: "shotafter")) + 3 - Date().timeIntervalSince(ModelChip.launched)
                DispatchQueue.main.asyncAfter(deadline: .now() + max(1.5, at)) { if onScreen { openMark() } }
            }
        }
    }

    @ViewBuilder private func fill(_ shape: RoundedRectangle) -> some View {
        if pressed {
            let accent: Color = Tok.accent.color(scheme)
            shape.fill(Tok.panel)
                .overlay(shape.fill(accent.opacity(0.12)))
                .overlay(shape.strokeBorder(accent.opacity(0.85), lineWidth: 1))
        } else {
            shape.fill(hover ? ModelChip.hoverFill : ModelChip.restFill)
        }
    }

    /// 칩은 지금 값을 보이는 입구다: 누르면 이 컴포저의 마크가 커지며 모델 면이 펼쳐진다(마크를 눌러 여는 설정과 같다)
    private func openMark() {
        // 열린 동안은 흐림이 이 칩을 덮고 위에 얹은 눌린 칩이 닫기를 맡는다. 칩이 여럿(대화·칸반 받침)이어도 한 번만 연다
        guard !model.overlayOpen else { return }
        model.overlayFrom = mark.flatMap { model.markRects[$0] }
        model.overlayChip = rect.width > 1 ? ChipSpot(rect: rect, mark: mark, compact: compact) : nil
        model.overlayKey = "model"
        model.overlayOpen = true
    }

    private func closeMark() { model.overlayCloseTick += 1 }

    static let launched = Date()

    /// 이 칩의 컴포저가 지금 보이는 화면인지(대화 받침, 칸반 받침, 새 티켓 화면)
    private var onScreen: Bool {
        switch mark {
        case nil: model.zoom > 0.5
        case "board": model.zoom < 0.5 && model.boardShown
        default: model.zoom < 0.5 && !model.boardShown
        }
    }
}

/// 커진 마크를 연 칩의 자리(창 좌표): 열린 동안 그 자리에 눌린 칩을 흐림 위로 얹는다
struct ChipSpot: Equatable {
    var rect: CGRect
    var mark: String?
    var compact: Bool
}
