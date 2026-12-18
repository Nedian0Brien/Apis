import SwiftUI

/// 칸반 층과 채팅 층을 겹쳐 그리고, 핀치와 단계 표시로 확대 값을 바꾼다. ⌘ + 휠은 `WheelInput`이 받는다.
struct ZoomScreen: View {
    let model: ZoomModel

    var body: some View {
        GeometryReader { proxy in
            let size = proxy.size
            ZStack(alignment: .topLeading) {
                Rectangle().fill(Tok.bg)
                // 움직이는 동안 초당 60번까지 다시 그린다(ProMotion 화면의 120번은 쓰지 않는다: 창 전체를 다시 그리는 비용이 두 배다)
                TimelineView(.animation(minimumInterval: 1.0 / 60, paused: !(model.folding || model.dockBusy || model.benchBusy || model.boardBusy) || !AppActivity.shared.visible)) { context in
                    let now = model.frame(context.date)
                    let _ = Perf.on ? (Perf.frames += 1) : ()
                    // 들어가기와 나오기(시안 layout.html의 enter, leave): 확대 값 0~1이 전환의 진행이다.
                    // 칸반은 사이드바 아래의 뷰라 사이드바는 그대로 있고, 본문에서 대화가 지금 보는 티켓 카드의 자리에서 잘라 보이기로 넓어지며 판은 뒤에서 옅어진다.
                    let p = min(1, max(0, model.zoom))
                    let main = CGSize(width: size.width - WindowView.sideWidth(model, size, board: true), height: size.height)
                    let layout = KanbanLayout(tickets: model.ticketRows, saved: model.savedProjects, size: main)
                    WindowView(model: model, size: size, now: now, morph: p, card: model.boardShown ? layout.card(model.currentName) : nil)
                        .onAppear { model.boardSize = main }
                        .onChange(of: main) { _, s in model.boardSize = s }
                }

                // 마크를 누르면 커지는 마크(여섯 면). 레일 마크의 가운데에서 나온다
                if model.overlayOpen {
                    let m = model.metrics(size)
                    // 모델 칩으로 열면 그 컴포저의 마크(칸반 받침, 새 티켓 화면)에서 그 크기로 나온다
                    MarkOverlay(model: model, size: size,
                        origin: model.overlayFrom.map { CGPoint(x: $0.midX, y: $0.midY) } ?? CGPoint(
                            x: m.columnX + ChatMetrics.rail / 2,
                            y: m.columnTop + model.viewport(size) + 8 + ChatMetrics.mark / 2),
                        startSize: model.overlayFrom.map { min($0.width, $0.height) } ?? ChatMetrics.mark,
                        minX: WindowView.sideWidth(model, size, board: model.zoom < 0.5),
                        maxX: model.zoom < 0.5 ? nil : m.sideW + m.talkW,
                        lift: model.overlayFrom.map { $0.width > 80 ? 104 : 0 } ?? 0)
                    // 연 칩은 흐림 위에 눌린 모양으로 남는다: 무엇을 눌러 열렸는지 보이고, 다시 누르면 닫힌다
                    if let chip = model.overlayChip {
                        ModelChip(model: model, mark: chip.mark, compact: chip.compact, pressed: true)
                            .fixedSize()
                            .position(x: chip.rect.midX, y: chip.rect.midY)
                            .transition(.opacity)
                    }
                }

                // 첫 실행 안내: 날아다니는 마크, 빛의 선, 마크 옆의 말
                if let guide = model.guide {
                    GuideLayer(model: model, guide: guide)
                }

                if model.finderOpen {
                    TicketFinder(model: model, live: model.live)
                        .frame(width: size.width).offset(y: 64)
                        .transition(.opacity.combined(with: .scale(scale: 0.98, anchor: .top)))
                }

                // 일을 막는 문제: 제목 줄 아래 가운데에 남아 있는다(풀리면 사라진다)
                if let problem = model.problem {
                    // 제목 줄의 가운데(사이드바를 뺀 본문 위)에 얹는다
                    let side = WindowView.sideWidth(model, size, board: model.zoom < 0.5)
                    // 오른쪽에 붙여 왼쪽의 제목(티켓 이름)을 가리지 않는다
                    let room = size.width - side
                    ProblemBanner(problem: problem, model: model)
                        .frame(width: min(560, max(320, room * (model.zoom < 0.5 ? 0.62 : 0.4))))
                        .frame(width: room - 112, alignment: .trailing)
                        .offset(x: side, y: 4)
                        .transition(.opacity.combined(with: .move(edge: .top)))
                        .animation(.easeOut(duration: 0.2), value: problem)
                }

                // 데몬이 돌려준 오류: 제목 줄 아래 가운데에 잠시 선다
                if let message = model.liveMessage {
                    Text(message)
                        .font(.system(size: 12.5))
                        .foregroundStyle(Tok.fg)
                        .lineLimit(2)
                        .padding(.horizontal, 14).padding(.vertical, 8)
                        .background(Tok.panel, in: RoundedRectangle(cornerRadius: 10))
                        .overlay(RoundedRectangle(cornerRadius: 10).strokeBorder(Tok.sand, lineWidth: 1))
                        .frame(maxWidth: 520)
                        .frame(width: size.width)
                        .offset(y: 54)
                        .transition(.opacity)
                }
            }
            .frame(width: size.width, height: size.height, alignment: .topLeading)
            .onAppear { model.winSize = size }
            .onChange(of: size) { _, s in model.winSize = s }
            .coordinateSpace(.named("apisWin"))
            .guideSpot("screen", model)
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
            // 그림을 끌어다 놓으면 받침에 붙는다
            .onDrop(of: [.fileURL, .image], isTargeted: nil) { providers in
                LiveImages.drop(providers, model: model)
            }
        }
        .ignoresSafeArea()
        .background(Tok.bg)
    }
}

