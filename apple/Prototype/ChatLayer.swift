import SwiftUI

/// 고른 티켓의 틀. 확대 값 0에서는 칸반의 티켓과 같은 자리, 같은 모습이고 1에서 창을 채운다.
struct ChatLayer: View {
    let model: ZoomModel
    let zoom: Double
    let size: CGSize
    /// 그릴 시각. 접고 펼치는 값이 이 시각으로 정해진다.
    let now: Date
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        let ticket = model.ticket
        let metrics = KanbanMetrics(size: size)
        let place = model.position(of: ticket)
        let card = metrics.cardFrame(column: place.column, row: place.row)
        let grow = smooth(zoom)                       // 0~1 구간: 티켓이 창으로 커진다
        let frame = CGRect(
            x: lerp(card.minX, 0, grow), y: lerp(card.minY, 0, grow),
            width: lerp(card.width, size.width, grow), height: lerp(card.height, size.height, grow)
        )
        let columnWidth = ChatMetrics.columnWidth(size)
        // 머리글은 처음에는 칸반과 같은 배율로 커지다가 제 크기에 닿으면 멈춘다. 그래야 커지는 티켓이 이웃 카드와 같은 크기로 보인다.
        // 기둥 자리로 옮겨 가는 것은 칸반이 사라진 뒤에 한다.
        let scale = frame.width / card.width
        let shift = smooth((grow - 0.4) / 0.6)
        let pad = lerp(min(14 * scale, 44), ChatMetrics.columnX(size), shift)
        let topPad = min(14 * scale, ChatMetrics.topPad)
        let markSize = min(28 * scale, ChatMetrics.markSize)
        let radius = lerp(14, 0, grow)
        let titleBlock = min(35.5 * scale, ChatMetrics.titleBlock)
        let titleSize = min(15 * scale, 24)
        let repoSize = min(12 * scale, 13.5)
        let headerHeight = max(markSize, titleBlock)
        let headerBottom = topPad + headerHeight + lerp(12, ChatMetrics.headerGap, grow)
        let layout = model.layout(in: size, at: now)
        let viewport = model.viewport(size)
        let dockState = model.dockState(at: now)
        let scroll = model.scroll(for: layout, viewport: viewport)

        ZStack(alignment: .topLeading) {
            RoundedRectangle(cornerRadius: radius).fill(Tok.card)
            RoundedRectangle(cornerRadius: radius)
                .fill(LinearGradient(
                    stops: [.init(color: Theme.panelTop.color(scheme), location: 0), .init(color: Theme.panel.color(scheme), location: 1)],
                    startPoint: .top, endPoint: UnitPoint(x: 0.5, y: 160 / max(160, frame.height))
                ))
                .opacity(grow)
            RoundedRectangle(cornerRadius: radius).strokeBorder(Theme.line, lineWidth: 1).opacity(1 - grow)

            HStack(spacing: min(10 * scale, 16)) {
                ApisMark(state: ticket.state)
                    .frame(width: markSize, height: markSize)
                VStack(alignment: .leading, spacing: 2) {
                    Text(ticket.title)
                        .font(.system(size: titleSize, weight: .semibold))
                        .foregroundStyle(Theme.text)
                        .lineLimit(1)
                    Text(ticket.repo)
                        .font(.system(size: repoSize))
                        .foregroundStyle(Theme.muted)
                }
            }
            .frame(width: max(40, frame.width - 2 * pad), height: headerHeight, alignment: .leading)
            .offset(x: pad, y: topPad)

            // 칸반에서 보이던 마지막 한 줄. 커지는 동안 먼저 사라진다.
            Text(ticket.lastLine)
                .font(.system(size: 12.5 * min(scale, 1.6)))
                .foregroundStyle(Theme.secondary)
                .lineLimit(2)
                .frame(width: (card.width - 28) * min(scale, 1.6), alignment: .leading)
                .offset(x: pad, y: topPad + headerHeight + 12 * min(scale, 1.6))
                .opacity(1 - smooth(grow * 3))

            ChatColumn(
                layout: layout, scroll: scroll, viewport: viewport, state: ticket.state,
                hovered: model.hovered, expanded: { model.expanded($0) },
                toggle: { model.toggle(turn: $0, in: size) },
                endMark: false,
                motion: model.motion(at: now)
            )
                .frame(width: columnWidth, height: viewport, alignment: .topLeading)
                .offset(x: pad, y: headerBottom)
                .opacity(smooth((grow - 0.45) / 0.55))

            // 받침(입력 영역): 대화 줄의 선이 받침의 레일 마크로 들어온다
            DockView(
                state: dockState, width: columnWidth, now: now.timeIntervalSinceReferenceDate,
                mark: { RailMark(model: model, now: now, trayShown: dockState.trayShown, action: { model.tapMark() }) },
                field: {
                    if ApisPrototypeApp.offscreen { DockFieldStill(state: dockState) } else { DockField(model: model, state: dockState) }
                },
                onMark: { model.tapMark() },
                onCaption: { model.overlayKey = "model"; model.overlayOpen = true },
                onSend: { model.give() },
                onHalt: { model.halt() },
                onSteer: { model.steer($0) },
                onDrop: { model.dropItem($0) },
                onPick: { model.pick($0) },
                onPerm: { model.answerAsk($0) },
                onMic: { model.focusTick += 1 }
            )
                .offset(x: pad, y: headerBottom + viewport)
                .opacity(smooth((grow - 0.45) / 0.55))
                .allowsHitTesting(zoom > 0.98)
        }
        .frame(width: frame.width, height: frame.height, alignment: .topLeading)
        .clipShape(RoundedRectangle(cornerRadius: radius))
        .contentShape(RoundedRectangle(cornerRadius: radius))
        .onTapGesture { if zoom < 0.5 { model.snap(to: 1) } }
        .offset(x: frame.minX, y: frame.minY)
    }
}



/// 받침의 레일 마크: 재생 중에는 시각표대로, 아니면 받침의 상태(묻는 중, 일하는 중, 듣는 중, 자는 중)대로 산다.
/// 포인터를 올리면 커지며(1.07배) 그쪽을 보고, 누르면 움츠린다(.94배).
struct RailMark: View {
    let model: ZoomModel
    let now: Date
    let trayShown: Bool
    var action: () -> Void = {}
    @State private var hover = false

    var body: some View {
        let drive = model.railDrive
        Button(action: action) {
        CreatureView(
            mood: model.railMood,
            settles: model.landings, gulps: model.gulps, hops: model.hops, pointer: model.railPointer,
            backCorner: trayShown ? Tok.card : nil,
            clock: drive == nil ? nil : now.timeIntervalSinceReferenceDate,
            drive: drive, driveStart: model.liveStart ?? 0
        )
        .scaleEffect(hover ? 1.07 : 1)
        .animation(.timingCurve(0.34, 1.36, 0.64, 1, duration: 0.32), value: hover)
        }
        .buttonStyle(PressStyle())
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
        let top = state.asking != nil ? DockMetrics.textTopAfter : DockMetrics.textTop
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
                .focused($focused)
                .disabled(model.livePlaying && model.liveScript != nil)
                .onKeyPress(keys: [.return], phases: .down) { press in
                    if press.modifiers.contains(.shift) { return .ignored }
                    if let view = NSApp.keyWindow?.firstResponder as? NSTextView, view.hasMarkedText() { return .ignored }
                    if state.asking?.kind == "perm", state.text.trimmingCharacters(in: .whitespaces).isEmpty { return .handled }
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
