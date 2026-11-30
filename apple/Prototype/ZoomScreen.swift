import SwiftUI

/// 칸반 층과 채팅 층을 겹쳐 그리고, 핀치와 단계 표시로 확대 값을 바꾼다. ⌘ + 휠은 `WheelInput`이 받는다.
struct ZoomScreen: View {
    let model: ZoomModel

    var body: some View {
        GeometryReader { proxy in
            let size = proxy.size
            let zoom = model.zoom
            let grow = smooth(zoom)
            let ticket = model.ticket
            let metrics = KanbanMetrics(size: size)
            let place = model.position(of: ticket)
            let card = metrics.cardFrame(column: place.column, row: place.row)
            // 칸반은 고른 티켓의 왼쪽 위에 붙은 채로, 티켓이 커지는 만큼 함께 커지며 물러난다.
            let scale = lerp(card.width, size.width, grow) / card.width
            let originX = lerp(card.minX, 0, grow) - scale * card.minX
            let originY = lerp(card.minY, 0, grow) - scale * card.minY

            ZStack(alignment: .topLeading) {
                Rectangle().fill(Theme.background)

                KanbanLayer(model: model, size: size)
                    .scaleEffect(scale, anchor: .topLeading)
                    .offset(x: originX, y: originY)
                    .opacity(1 - smooth(grow * 1.7))
                    .blur(radius: 10 * grow)
                    .allowsHitTesting(zoom < 0.5)

                // 접고 펼치는 동안만 화면 주사에 맞춰 다시 그린다.
                TimelineView(.animation(paused: !(model.folding || model.livePlaying || model.dockBusy || model.benchBusy))) { context in
                    let now = model.frame(context.date)
                    ZStack(alignment: .topLeading) {
                        ChatLayer(model: model, zoom: zoom, size: size, now: now)
                        // 창: 사이드바, 제목 줄, 대화 칸과 받침, 오른쪽 칸
                        if grow > 0.45 {
                            WindowView(model: model, size: size, now: now)
                                .opacity(smooth((grow - 0.45) / 0.55))
                                .allowsHitTesting(zoom > 0.98)
                        }
                    }
                }

                // 마크를 누르면 커지는 마크(여섯 면). 레일 마크의 가운데에서 나온다
                if model.overlayOpen {
                    let m = model.metrics(size)
                    MarkOverlay(model: model, size: size, origin: CGPoint(
                        x: m.columnX + ChatMetrics.rail / 2,
                        y: m.columnTop + model.viewport(size) + 8 + ChatMetrics.mark / 2))
                }

                // 단계 표시: 칸반에서 대화로 들어가는 길. 창 안에서는 제목 줄의 확대 단추가 이 일을 맡는다(칸반 화면은 7단계)
                if zoom < 0.5 {
                    LevelBar(model: model, zoom: zoom)
                        .frame(width: size.width)
                        .offset(y: size.height - 50)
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
        .background(Theme.background)
    }
}

/// 말로 시키는 입력창의 자리. 이 프로토타입에서는 동작하지 않는다.
struct PromptBar: View {
    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "mic")
            Text("무엇을 시킬까요")
            Spacer()
            Text("프로토타입에서는 입력이 동작하지 않습니다")
                .font(.system(size: 11.5))
        }
        .font(.system(size: 14))
        .foregroundStyle(Theme.muted)
        .padding(.horizontal, 16)
        .frame(width: 620, height: 44)
        .background(Theme.control, in: RoundedRectangle(cornerRadius: 14))
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(Theme.line, lineWidth: 1))
        .opacity(0.6)
        .accessibilityLabel("입력창, 사용할 수 없음")
    }
}

/// 지금 단계를 보여 주고, 누르면 그 단계로 간다.
struct LevelBar: View {
    let model: ZoomModel
    let zoom: Double
    private let names = ["칸반", "대화", "사이에 한 말", "과정 전부"]

    var body: some View {
        HStack(spacing: 14) {
            HStack(spacing: 2) {
                ForEach(Array(names.enumerated()), id: \.offset) { index, name in
                    let near = 1 - min(1, abs(zoom - Double(index)))
                    Button { model.snap(to: Double(index)) } label: {
                        Text(name)
                            .font(.system(size: 12.5, weight: .medium))
                            .foregroundStyle(Theme.text.opacity(0.45 + 0.55 * near))
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(Theme.text.opacity(0.10 * near), in: Capsule())
                            .contentShape(Capsule())
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(4)
            .background(Theme.control, in: Capsule())
            .overlay(Capsule().stroke(Theme.line, lineWidth: 1))

            Text("예시 데이터 · 칸반의 열 구성은 가정")
                .font(.system(size: 11.5))
                .foregroundStyle(Theme.muted)
        }
    }
}
