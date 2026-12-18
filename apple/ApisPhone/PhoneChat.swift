import ApisSync
import SwiftUI

/// 대화 칸의 접힘·확대 상태(Mac `ZoomModel`의 대화 부분과 같은 규칙).
/// 확대 1은 대화(과정 접힘), 2는 사이에 한 말, 3은 과정 전부. 턴마다 눌러 접고 펼친 상태가 그 위에 얹힌다.
@MainActor
@Observable
final class PhoneChatState {
    var zoom: Double = 1
    var pins: [String: FoldPin] = [:]
    var fullCards: Set<String> = []
    /// 접고 펼치거나 단계로 붙는 움직임이 진행 중인지. 참인 동안 프레임마다 배치를 다시 구한다.
    private(set) var moving = false
    private var moveTask: Task<Void, Never>?
    private var snapTask: Task<Void, Never>?

    var level: Int { Int(zoom.rounded()) }

    private var base: Fold { Fold(open: smooth(zoom - 1), spread: smooth(zoom - 2)) }
    private static func base(at level: Int) -> Fold { level >= 3 ? .full : level >= 2 ? .packed : Fold(open: 0, spread: 0) }

    func fold(of turn: Turn, at now: Date) -> Fold { pins[turn.id]?.value(at: now) ?? base }
    func expanded(_ turn: Turn) -> Bool { pins[turn.id].map { $0.to.near(.full) } ?? (zoom > 2.5) }

    /// 티켓에 들어왔을 때: 마지막 턴만 펼치고 위는 접는다.
    func reset(last: String?) {
        pins = last.map { [$0: .settled(.full)] } ?? [:]
        zoom = 1
    }

    func layout(turns: [Turn], width: Double, at now: Date) -> ChatLayout {
        ChatLayout.make(turns: turns, folds: turns.map { fold(of: $0, at: now) }, width: width, full: fullCards,
                        expanded: turns.map { expanded($0) }, tight: width < 520)
    }

    /// 작업 줄이나 꺾쇠를 눌렀다: 전부 펼치거나 단계의 모습으로 되돌린다.
    func toggle(_ box: TurnBox) {
        guard box.foldable else { return }
        let home = Self.base(at: level)
        let goal: Fold = expanded(box.turn) ? (home.near(.full) ? .folded : home) : .full
        pins[box.id] = .move(from: box.fold, to: goal, at: Date())
        run(ChatMetrics.foldDuration)
    }

    func toggleCard(_ id: String) {
        if fullCards.contains(id) { fullCards.remove(id) } else { fullCards.insert(id) }
    }

    // MARK: 핀치

    private var pinchStart: Double?

    /// 벌리면 단계가 오르고 오므리면 내린다. 두 배로 벌리면 한 단계.
    func pinch(_ magnification: Double) {
        snapTask?.cancel()
        if pinchStart == nil {
            pinchStart = zoom
            // 핀치는 화면 전체의 기준을 바꾼다: 눌러 정한 턴도 기준으로 돌아간다
            pins = [:]
        }
        zoom = min(3.25, max(0.85, pinchStart! + log2(max(0.01, magnification)) * 1.6))
        moving = true
    }

    func pinchEnded() {
        pinchStart = nil
        snap(to: Int(min(3, max(1, zoom.rounded()))))
    }

    func snap(to level: Int) {
        snapTask?.cancel()
        let from = zoom, to = Double(level), start = Date()
        moving = true
        snapTask = Task { [weak self] in
            while !Task.isCancelled {
                let t = min(1, Date().timeIntervalSince(start) / 0.28)
                self?.zoom = from + (to - from) * ChatMotion.glide(t)
                if t >= 1 { break }
                try? await Task.sleep(for: .milliseconds(8))
            }
            guard !Task.isCancelled else { return }
            self?.moving = false
        }
    }

    private func run(_ seconds: Double) {
        moveTask?.cancel()
        moving = true
        moveTask = Task { [weak self] in
            try? await Task.sleep(for: .seconds(seconds + 0.05))
            guard !Task.isCancelled else { return }
            self?.moving = false
        }
    }
}

/// 티켓 하나의 대화: Mac과 같은 대화 칸(선, 고리, 마크, 작업 줄, 도구 카드)을 화면 폭에 맞춰 그린다.
struct PhoneChatColumn: View {
    let turns: [Turn]
    let mark: MarkState
    @Bindable var state: PhoneChatState
    /// 아래에 비워 둘 높이(받침이 덮는 자리)
    var bottomInset: Double = 0

    @State private var scroll = 0.0
    @State private var viewport = 600.0

    /// 대화 칸과 받침이 함께 쓰는 폭. 양옆에 14pt를 남긴다.
    static func width(_ available: Double) -> Double { min(ChatMetrics.column, available - 28) }

    var body: some View {
        GeometryReader { geo in
            let width = Self.width(geo.size.width)
            let side = (geo.size.width - width) / 2
            TimelineView(.animation(paused: !state.moving)) { tl in
                let layout = state.layout(turns: turns, width: width, at: tl.date)
                // 높이가 줄어든 직후 ScrollView가 옛 위치를 잠깐 남기므로 내용 범위로 묶는다
                let top = min(max(0, scroll), max(0, layout.height + bottomInset - viewport))
                ScrollView {
                    ZStack(alignment: .topLeading) {
                        ChatColumn(layout: layout, scroll: top, viewport: viewport, state: mark,
                                   expanded: { state.expanded($0) },
                                   toggle: { id in if let b = layout.turns.first(where: { $0.id == id }) { state.toggle(b) } },
                                   fades: false, endMark: false)
                            // 대화가 화면보다 짧으면 받침 쪽(아래)에 붙는다(Mac `.scroll{justify-content:flex-end}`)
                            .offset(y: top + max(0, viewport - layout.height - bottomInset))
                    }
                    .frame(width: width, height: max(layout.height + bottomInset, viewport), alignment: .topLeading)
                    .contentShape(Rectangle())
                    .gesture(SpatialTapGesture().onEnded { tap in
                        switch layout.target(at: tap.location) {
                        case .work(let id), .bracket(let id):
                            if let b = layout.turns.first(where: { $0.id == id }) { state.toggle(b) }
                        case .more(let id): state.toggleCard(id)
                        default: break
                        }
                    })
                    .padding(.horizontal, side)
                }
                .defaultScrollAnchor(.bottom)
                .scrollIndicators(.hidden)
                .onScrollGeometryChange(for: Double.self) { $0.contentOffset.y + $0.contentInsets.top } action: { _, y in scroll = y }
                .onScrollGeometryChange(for: Double.self) { $0.containerSize.height } action: { _, h in viewport = h }
                .simultaneousGesture(MagnifyGesture()
                    .onChanged { state.pinch($0.magnification) }
                    .onEnded { _ in state.pinchEnded() })
            }
        }
    }
}
