import SwiftUI

/// 칸반 층과 채팅 층을 겹쳐 그리고, 핀치와 단계 표시로 확대 값을 바꾼다. ⌘ + 휠은 `WheelInput`이 받는다.
struct ZoomScreen: View {
    let model: ZoomModel

    var body: some View {
        GeometryReader { proxy in
            let size = proxy.size
            ZStack(alignment: .topLeading) {
                Rectangle().fill(Tok.bg)
                TimelineView(.animation(paused: !(model.folding || model.livePlaying || model.dockBusy || model.benchBusy || model.boardBusy))) { context in
                    let now = model.frame(context.date)
                    // 들어가기와 나오기(시안 layout.html의 enter, leave): 확대 값 0~1이 전환의 진행이다.
                    // 판은 창 뒤에서 왼쪽 사이드바의 폭으로 접히며 옅어지고(.2), 창은 지금 보는 티켓 카드의 자리에서 잘라 보이기가 넓어지며 나온다.
                    // 사이드바는 30%까지 감춰 두었다가 나타난다.
                    let p = min(1, max(0, model.zoom))
                    let m = model.metrics(size)
                    let layout = KanbanLayout(tickets: model.ticketRows, size: size)
                    let card = layout.card(Tickets.current).map { CGRect(x: $0.rect.minX, y: KanbanLayout.top + $0.rect.minY, width: $0.rect.width, height: $0.rect.height) }
                    ZStack(alignment: .topLeading) {
                        if p < 0.999 {
                            KanbanLayer(model: model, size: size, now: now)
                                .mask(alignment: .topLeading) { Rectangle().frame(width: size.width - (size.width - max(m.sideW, 1)) * p, height: size.height) }
                                .opacity(1 - 0.8 * p)
                                .allowsHitTesting(p < 0.02)
                        }
                        if p > 0.001 {
                            WindowView(model: model, size: size, now: now, morph: p, card: card)
                                .allowsHitTesting(p > 0.98)
                        }
                    }
                    .onAppear { model.boardSize = size }
                    .onChange(of: size) { _, s in model.boardSize = s }
                }

                // 마크를 누르면 커지는 마크(여섯 면). 레일 마크의 가운데에서 나온다
                if model.overlayOpen {
                    let m = model.metrics(size)
                    MarkOverlay(model: model, size: size, origin: CGPoint(
                        x: m.columnX + ChatMetrics.rail / 2,
                        y: m.columnTop + model.viewport(size) + 8 + ChatMetrics.mark / 2))
                }
            }
            .frame(width: size.width, height: size.height, alignment: .topLeading)
            .clipped()
            .contentShape(Rectangle())
            .gesture(
                MagnifyGesture()
                    .onChanged { value in
                        // 작업대 위에서 벌리면 캔버스가 커진다
                        if model.benchRect(size)?.contains(value.startLocation) == true { model.benchPinch(value.magnification, at: value.startLocation, in: size) }
                        else { model.pinchChanged(value.magnification, at: value.startLocation, in: size) }
                    }
                    .onEnded { _ in if model.bench.pinchBase != nil { model.bench.pinchBase = nil } else { model.pinchEnded() } }
            )
            // 작업 줄을 누르는 클릭. 줄마다 받지 않고 누른 자리로 턴을 찾는다.
            .simultaneousGesture(
                SpatialTapGesture().onEnded { value in model.clicked(at: value.location, in: size) }
            )
            .onContinuousHover { phase in
                switch phase {
                case .active(let point): model.hover(at: point, in: size); model.stir()
                case .ended: model.hover(at: nil, in: size)
                }
            }
        }
        .ignoresSafeArea()
        .background(Tok.bg)
    }
}

