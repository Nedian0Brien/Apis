import SwiftUI

// 컴포저 아래 줄의 모델 칩: 지금 모델과 생각 깊이를 보이고, 누르면 둘을 고르는 풍선이 뜬다(intent_panes-drag).
// 고를 수 있는 값과 적용은 커진 마크와 같은 길(`options`, `shown`, `choose`)을 쓴다: 대화 화면이면 연 티켓에 다음 턴부터, 칸반·새 티켓이면 새 티켓의 값.

struct ModelChip: View {
    let model: ZoomModel
    /// 좁은 컴포저: 생각 깊이를 빼고 모델 이름만
    var compact = false
    @State private var open = false
    @State private var hover = false

    var body: some View {
        let models = model.options("model")
        // 「기본 모델」 하나뿐인 프로바이더는 고를 것이 없다
        let enabled = models.count > 1 || models.first.map { !$0.id.isEmpty } == true
        let effort = model.shown("effort")
        Button { open.toggle() } label: {
            HStack(spacing: 5) {
                Text(model.shown("model")).foregroundStyle(Tok.sub)
                if !compact && !effort.isEmpty { Text(effort).foregroundStyle(Tok.muted) }
                if enabled {
                    SVGIcon(d: "M6 9.5l6 6 6-6").frame(width: 10, height: 10).foregroundStyle(Tok.muted)
                }
            }
            .font(.system(size: 12.5))
            .lineLimit(1)
            .padding(.horizontal, 8).frame(height: 28)
            .background(open || hover ? Tok.chip : ThemeColor(light: .clear, dark: .clear), in: RoundedRectangle(cornerRadius: 8))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(!enabled)
        .onHover { hover = enabled && $0 }
        .help("모델과 생각 깊이")
        .accessibilityLabel("모델 고르기")
        .popover(isPresented: $open, arrowEdge: .bottom) {
            ModelPickList(model: model, done: { open = false })
                .frame(width: 248)
                .padding(6)
        }
        .onAppear {
            // 확인용(`-shotmodel YES`): 풍선을 열어 둔다
            if UserDefaults.standard.bool(forKey: "shotmodel") { open = true }
        }
    }
}

/// 모델과 생각 깊이의 목록. 고른 값에 체크 표시
struct ModelPickList: View {
    let model: ZoomModel
    let done: () -> Void

    var body: some View {
        let models = model.options("model")
        let efforts = model.options("effort")
        let curModel = model.shown("model"), curEffort = model.shown("effort")
        VStack(alignment: .leading, spacing: 1) {
            header("모델")
            ForEach(models, id: \.label) { o in
                row(o.label, on: o.label == curModel) { model.choose("model", o.label); done() }
            }
            if !efforts.isEmpty {
                Rectangle().fill(Tok.line).frame(height: 1).padding(.vertical, 5).padding(.horizontal, 8)
                header("생각 깊이")
                ForEach(efforts, id: \.label) { o in
                    // 깊이는 여러 번 바꿔 볼 수 있게 풍선을 닫지 않는다
                    row(o.label, on: o.label == curEffort) { model.choose("effort", o.label) }
                }
            }
        }
    }

    private func header(_ s: String) -> some View {
        Text(s).font(.system(size: 11.5, weight: .medium)).foregroundStyle(Tok.muted)
            .padding(.horizontal, 10).padding(.top, 4).padding(.bottom, 3)
    }

    private func row(_ label: String, on: Bool, _ action: @escaping () -> Void) -> some View {
        Button(action: action) { ModelPickRow(label: label, on: on) }.buttonStyle(.plain)
    }
}

struct ModelPickRow: View {
    let label: String
    let on: Bool
    @State private var hover = false

    var body: some View {
        HStack(spacing: 8) {
            Text(label).font(.system(size: 13, weight: on ? .medium : .regular)).foregroundStyle(Tok.fg)
            Spacer(minLength: 0)
            if on { SVGIcon(d: "M5 12.5l4.5 4.5L19 7.5").frame(width: 13, height: 13).foregroundStyle(Tok.accent) }
        }
        .padding(.horizontal, 10).frame(height: 30)
        .background(hover ? Tok.chip : ThemeColor(light: .clear, dark: .clear), in: RoundedRectangle(cornerRadius: 7))
        .contentShape(Rectangle())
        .onHover { hover = $0 }
    }
}
