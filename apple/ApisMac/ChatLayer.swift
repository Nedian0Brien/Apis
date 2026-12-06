import SwiftUI

/// 받침의 레일 마크: 재생 중에는 시각표대로, 아니면 받침의 상태(묻는 중, 일하는 중, 듣는 중, 자는 중)대로 산다.
/// 포인터를 올리면 커지며(1.07배) 그쪽을 보고, 누르면 움츠린다(.94배).
struct RailMark: View {
    let model: ZoomModel
    let now: Date
    let trayShown: Bool
    /// 대화 줄에서 펼칠 도구 그림과 그 자리의 몸짓(받침에 있을 때는 없음)
    var tool: String? = nil
    var mood: Mood? = nil
    var action: () -> Void = {}
    @State private var hover = false

    var body: some View {
        Button(action: action) {
        CreatureView(
            mood: mood ?? model.railMood, tool: tool,
            settles: model.landings, gulps: model.gulps, hops: model.hops, keys: model.keystrokes, pointer: model.railPointer,
            backCorner: trayShown ? Tok.card : nil,
            shared: model.railHolder
        )
        .scaleEffect(hover ? 1.07 : 1)
        .animation(.timingCurve(0.34, 1.36, 0.64, 1, duration: 0.32), value: hover)
        }
        .buttonStyle(PressStyle())
        // 새 티켓 화면에서 들어오는 동안은 가운데에서 날아오는 마크가 대신 선다
        .opacity(model.homeFlying ? 0 : 1)
        .onContinuousHover { phase in
            switch phase {
            case .active(let p):
                if !hover { model.railPointer = CGSize(width: p.x - 27, height: p.y - 27) }
                hover = true
                model.stir()
            case .ended:
                hover = false
                model.railPointer = nil
            }
        }
        .accessibilityLabel("Apis: 모델 프로바이더, 모델, 생각 깊이, 속도, 권한, 명령")
        .accessibilityAddTraits(.isButton)
    }
}

/// 채우는 자리: 글을 쓰는 곳(여러 줄, 최대 180). Enter로 전달하고 Shift+Enter로 줄을 바꾼다. 한글을 조합하는 중의 Enter는 조합을 끝내는 데 쓴다.
/// 되돌리기 어려운 명령의 허가는 Enter만으로 나가지 않는다. 빈칸에서 「/」를 치면 명령 면이 열린다.
struct DockField: View {
    let model: ZoomModel
    let state: DockState
    @FocusState private var focused: Bool

    var body: some View {
        let top = DockMetrics.textTop(state)
        ZStack(alignment: .topLeading) {
            if state.text.isEmpty {
                Text(state.placeholder)
                    .font(.system(size: 15.5))
                    .foregroundStyle(Tok.dim)
                    .padding(.top, top + 2.2).padding(.leading, 14)
                    .allowsHitTesting(false)
            }
            TextEditor(text: Binding(get: { model.dock.text }, set: { model.typed($0) }))
                .font(.system(size: 15.5))
                .lineSpacing(15.5 * 0.55 - 3)
                .scrollContentBackground(.hidden)
                .background(.clear)
                .foregroundStyle(Tok.fg)
                .padding(.top, top - 1).padding(.leading, 9).padding(.trailing, 9).padding(.bottom, DockMetrics.textBottom)
                .background(InputDropTrim())
                .focused($focused)
                .onKeyPress(keys: [.upArrow, .downArrow, .tab, .escape], phases: .down) { press in
                    guard let m = model.mention else { return .ignored }
                    switch press.key {
                    case .upArrow: model.moveMention(-1)
                    case .downArrow: model.moveMention(1)
                    case .tab: if m.results.isEmpty { return .ignored }; model.pickMention()
                    default: model.mention = nil
                    }
                    return .handled
                }
                .onKeyPress(keys: [.return], phases: .down) { press in
                    if press.modifiers.contains(.shift) { return .ignored }
                    if let view = NSApp.keyWindow?.firstResponder as? NSTextView, view.hasMarkedText() { return .ignored }
                    if let m = model.mention, !m.results.isEmpty { model.pickMention(); return .handled }
                    if state.asking?.kind == "perm" || state.asking?.kind == "merge", state.text.trimmingCharacters(in: .whitespaces).isEmpty { return .handled }
                    model.give()
                    return .handled
                }
                .onKeyPress(characters: ["/"], phases: .down) { _ in
                    guard model.dock.text.isEmpty else { return .ignored }
                    model.overlayKey = "cmd"; model.overlayOpen = true
                    return .handled
                }
        }
        .onChange(of: state.drawAt) { _, at in if at != nil { focused = true } }
        .onChange(of: model.focusTick) { _, _ in focused = true }
    }
}

/// 누르면 움츠리는 단추(.obj:active: .94배, .15초)
struct PressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.94 : 1)
            .animation(.timingCurve(0.22, 1, 0.36, 1, duration: 0.15), value: configuration.isPressed)
    }
}
