import AppKit
import SwiftUI

/// 클릭으로 정한 턴 하나의 접힘 상태. 과정이 펼쳐진 정도가 0.18초 동안 `from`에서 `to`로 간다.
/// 값을 프레임마다 고쳐 쓰지 않고 시각의 함수로 둔다. 화면이 그려지는 때의 시각으로 계산하면 화면 주사와 어긋나지 않는다.
struct FoldPin: Equatable {
    var from: Double
    var to: Double
    var start: Date

    static func settled(_ value: Double) -> FoldPin { FoldPin(from: value, to: value, start: .distantPast) }

    func done(at now: Date) -> Bool { now.timeIntervalSince(start) >= ChatMetrics.foldDuration }

    func value(at now: Date) -> Double {
        let t = clamp01(now.timeIntervalSince(start) / ChatMetrics.foldDuration)
        return lerp(from, to, ChatMetrics.foldCurve.value(at: t))
    }
}

/// 확대 값 하나가 화면 전체의 기준을 정한다. 0은 칸반, 1은 요약본, 2는 상세 메시지, 3은 도구 사용 기록이다.
/// 채팅에서는 1에서 과정이 접혀 있고 2부터 펼쳐져 있다. 턴마다 클릭으로 접고 펼친 상태가 그 기준 위에 얹힌다.
@MainActor
@Observable
final class ZoomModel {
    /// 목록에서 어느 턴을 화면의 어느 높이에 붙들어 둘지. 접고 펼치거나 확대하는 동안 그 턴이 제자리에 머문다.
    enum ScrollAnchor {
        /// 목록의 끝이 보이게 둔다. 티켓에 처음 들어왔을 때의 상태다.
        case bottom
        /// 그 턴의 위쪽 끝을 목록 창의 위에서 y만큼 떨어진 곳에 둔다.
        case turn(id: String, y: Double)
    }

    var zoom: Double = 0
    var ticketID: String
    /// 클릭으로 접거나 펼친 턴. 여기 없는 턴은 확대 단계의 기준을 따른다.
    var pins: [String: FoldPin] = [:]
    /// 접고 펼치는 움직임이 진행 중인지. 참인 동안 화면이 프레임마다 다시 그린다.
    var folding = false
    /// 값이 있으면 지금 시각 대신 이 시각으로 그린다. `-film`으로 움직임을 한 프레임씩 찍을 때 쓴다.
    var frozenTime: Date?
    /// 포인터가 작업 줄 위에 올라가 있는 턴.
    var hoveredTurn: String?
    var anchor: ScrollAnchor = .bottom
    /// 실행 인자 `-zoom`으로 값을 고정했는지. 고정하면 핀치나 휠을 놓아도 정수 단계로 붙지 않는다.
    var pinned = false
    /// 실행 인자 `-depth`. 모든 턴의 과정을 이만큼(0 접힘, 1 펼침) 펼쳐 그린다. 화면을 찍어 확인할 때 쓴다.
    var depthOverride: Double?

    let tickets = SampleData.tickets
    @ObservationIgnored private var pinchBase: Double?
    @ObservationIgnored private var animation: Task<Void, Never>?
    @ObservationIgnored private var goal = 0.0
    @ObservationIgnored private var velocity = 0.0
    /// 마지막으로 향한 확대 단계. 단계가 바뀌면 턴마다 접고 펼친 것을 기본으로 되돌린다.
    @ObservationIgnored private var level = 0.0
    @ObservationIgnored private var foldTimer: Task<Void, Never>?
    @ObservationIgnored private var lastClick: (point: CGPoint, time: ContinuousClock.Instant)?
    @ObservationIgnored private var wheelStart: Double?
    @ObservationIgnored private var wheelTarget = 0.0
    @ObservationIgnored private var wheelEased = false
    @ObservationIgnored private var wheelIdle: Task<Void, Never>?

    init() {
        let defaults = UserDefaults.standard
        let first = defaults.string(forKey: "ticket").flatMap { id in SampleData.tickets.first { $0.id == id } }
            ?? SampleData.tickets.first { $0.id == "summary-api" }
            ?? SampleData.tickets[0]
        ticketID = first.id
        if defaults.object(forKey: "zoom") != nil {
            zoom = min(3, max(0, defaults.double(forKey: "zoom")))
            pinned = true
        }
        if defaults.object(forKey: "depth") != nil {
            depthOverride = clamp01(defaults.double(forKey: "depth"))
        }
        if defaults.string(forKey: "scroll") == "top", let id = first.turns.first?.id {
            anchor = .turn(id: id, y: 0)
        }
        goal = zoom
        level = zoom.rounded()
        resetFolding()
        // 실행 인자 `-hover <턴>`: 포인터가 그 턴의 작업 줄 위에 있는 모습으로 그린다. 화면을 찍어 확인할 때 쓴다.
        hoveredTurn = defaults.string(forKey: "hover")
    }

    var ticket: Ticket { tickets.first { $0.id == ticketID } ?? tickets[0] }

    func tickets(in column: BoardColumn) -> [Ticket] { tickets.filter { $0.column == column } }

    /// 티켓이 놓인 열과 줄.
    func position(of ticket: Ticket) -> (column: Int, row: Int) {
        let column = BoardColumn.allCases.firstIndex(of: ticket.column) ?? 0
        let row = tickets(in: ticket.column).firstIndex { $0.id == ticket.id } ?? 0
        return (column, row)
    }

    // MARK: 채팅의 자리

    /// 이벤트를 처리할 때의 시각.
    private var clock: Date { frozenTime ?? .now }

    /// 화면을 그릴 시각. 움직이지 않을 때는 먼 미래를 주어 모든 값이 끝난 자리에 있게 한다.
    /// 멈춘 `TimelineView`가 건네는 시각은 움직임이 끝나기 직전의 것일 수 있다.
    func frame(_ date: Date) -> Date { frozenTime ?? (folding ? date : .distantFuture) }

    /// 턴의 과정이 펼쳐진 정도. 클릭으로 정한 턴은 그 값을, 아니면 확대 단계의 기준을 따른다.
    func openness(of turn: Turn, at now: Date) -> Double {
        if let depth = depthOverride { return depth }
        if let pin = pins[turn.id] { return pin.value(at: now) }
        return smooth(zoom - 1)
    }

    /// 턴이 펼쳐진 쪽으로 향하고 있는지. 작업 줄의 "접기"와 "펼치기"를 정한다.
    func expanded(_ turn: Turn) -> Bool {
        if let depth = depthOverride { return depth > 0.5 }
        if let pin = pins[turn.id] { return pin.to > 0.5 }
        return zoom > 1.5
    }

    func layout(in size: CGSize, at now: Date) -> ChatLayout {
        ChatLayout.make(
            turns: ticket.turns, openness: ticket.turns.map { openness(of: $0, at: now) },
            width: ChatMetrics.columnWidth(size)
        )
    }

    /// 붙들어 둔 턴이 제자리에 오도록 하는 스크롤 값. 목록의 끝을 넘지 않는다.
    func scroll(for layout: ChatLayout, viewport: Double) -> Double {
        let limit = max(0, layout.height - viewport)
        switch anchor {
        case .bottom:
            return limit
        case .turn(let id, let y):
            let top = layout.turns.first { $0.id == id }?.top ?? 0
            return min(limit, max(0, top - y))
        }
    }

    /// 창 안의 한 점(왼쪽 위가 원점)을 목록 안의 점으로 바꾼다. 목록 창 밖이면 nil이다.
    private func listPoint(_ point: CGPoint, in size: CGSize, layout: ChatLayout) -> CGPoint? {
        let viewport = ChatMetrics.viewport(size)
        let local = CGPoint(x: point.x - ChatMetrics.columnX(size), y: point.y - ChatMetrics.headerBottom)
        guard local.y >= 0, local.y <= viewport else { return nil }
        return CGPoint(x: local.x, y: local.y + scroll(for: layout, viewport: viewport))
    }

    /// 창 안의 한 점 아래에 있는 턴과, 그 턴의 위쪽 끝이 목록 창에서 놓인 높이.
    private func turn(at point: CGPoint, in size: CGSize) -> (id: String, y: Double)? {
        let layout = layout(in: size, at: clock)
        guard let local = listPoint(point, in: size, layout: layout),
              let box = layout.turn(at: local, width: ChatMetrics.columnWidth(size)) else { return nil }
        return (box.id, box.top - scroll(for: layout, viewport: ChatMetrics.viewport(size)))
    }

    /// 창 안의 한 점 아래에 작업 줄이 있는 턴.
    private func workRow(at point: CGPoint, in size: CGSize) -> String? {
        let layout = layout(in: size, at: clock)
        guard let local = listPoint(point, in: size, layout: layout) else { return nil }
        return layout.workRow(at: local, width: ChatMetrics.columnWidth(size))?.id
    }

    // MARK: 고르기

    func open(_ id: String) {
        select(ticket: id)
        snap(to: 1)
    }

    /// 칸반에서 티켓으로 들어갈 때 부른다. 같은 티켓에 다시 들어가도 접고 펼친 상태와 스크롤이 처음으로 돌아간다.
    private func select(ticket id: String) {
        guard tickets.contains(where: { $0.id == id }) else { return }
        ticketID = id
        resetFolding()
    }

    /// 티켓에 들어왔을 때의 상태: 마지막 턴만 펼치고 그 위는 접는다. 목록의 끝이 보이게 둔다.
    private func resetFolding() {
        foldTimer?.cancel()
        foldTimer = nil
        folding = false
        pins = ticket.turns.last.map { [$0.id: .settled(1)] } ?? [:]
        if case .turn = anchor, UserDefaults.standard.string(forKey: "scroll") == "top" { return }
        anchor = .bottom
    }

    /// 채팅에서 누른 자리를 받는다. 작업 줄을 눌렀으면 그 턴의 과정을 접거나 펼친다.
    func clicked(at point: CGPoint, in size: CGSize) {
        // 티켓을 눌러 들어오는 중의 클릭은 턴에 쓰지 않는다.
        guard zoom > 0.98, animation == nil, depthOverride == nil else { return }
        // 더블클릭의 두 번째 클릭은 버린다. 두 번 눌러 펼쳤다가 바로 접히는 일이 없게 한다.
        let time = ContinuousClock.now
        if let last = lastClick, Self.seconds(time - last.time) < NSEvent.doubleClickInterval,
           abs(point.x - last.point.x) < 6, abs(point.y - last.point.y) < 6 {
            return
        }
        lastClick = (point, time)
        guard let id = workRow(at: point, in: size) else { return }
        toggle(turn: id, in: size)
    }

    /// 턴의 과정을 접거나 펼친다. 어느 쪽으로 갈지는 지금 보이는 모습이 아니라 향하고 있는 모습으로 정한다.
    /// 누른 턴의 위쪽 끝을 붙들어 두어, 누른 작업 줄이 화면의 같은 높이에 머문다.
    func toggle(turn id: String, in size: CGSize) {
        let now = clock
        let layout = layout(in: size, at: now)
        guard let box = layout.turns.first(where: { $0.id == id }), box.foldable else { return }
        anchor = .turn(id: id, y: box.top - scroll(for: layout, viewport: ChatMetrics.viewport(size)))
        pins[id] = FoldPin(from: box.open, to: expanded(box.turn) ? 0 : 1, start: now)
        startFolding()
    }

    /// 움직임이 끝날 때까지 화면이 프레임마다 다시 그리게 한다.
    private func startFolding() {
        foldTimer?.cancel()
        folding = true
        foldTimer = Task { [weak self] in
            try? await Task.sleep(for: .seconds(ChatMetrics.foldDuration + 0.05))
            guard !Task.isCancelled else { return }
            self?.folding = false
        }
    }

    /// 포인터가 올라간 자리를 받는다. 채팅 밖이면 nil을 준다.
    func hover(at point: CGPoint?, in size: CGSize) {
        var next: String?
        if let point, zoom > 0.98, depthOverride == nil { next = workRow(at: point, in: size) }
        if next != hoveredTurn { hoveredTurn = next }
    }

    /// 확대를 시작할 때 포인터가 가리키는 티켓이나 턴을 기준으로 삼는다. 좌표는 창의 왼쪽 위가 원점이다.
    func anchor(at point: CGPoint, in size: CGSize) {
        if zoom < 0.02 {
            let metrics = KanbanMetrics(size: size)
            let hit = tickets.first { ticket in
                let place = position(of: ticket)
                return metrics.cardFrame(column: place.column, row: place.row).contains(point)
            }
            select(ticket: hit?.id ?? ticketID)
        } else if zoom > 0.98, let hit = turn(at: point, in: size) {
            anchor = .turn(id: hit.id, y: hit.y)
        }
    }

    /// ⌘ 없이 굴린 휠: 목록을 올리고 내린다. 받았으면 참을 돌려준다.
    func scrolled(by delta: Double, in size: CGSize) -> Bool {
        guard zoom > 0.98 else { return false }
        let viewport = ChatMetrics.viewport(size)
        let layout = layout(in: size, at: clock)
        let limit = max(0, layout.height - viewport)
        let next = min(limit, max(0, scroll(for: layout, viewport: viewport) + delta))
        if next >= limit - 0.5 {
            anchor = .bottom
        } else if let first = layout.turns.first {
            anchor = .turn(id: first.id, y: -next)
        }
        return true
    }

    // MARK: 핀치

    func pinchChanged(_ magnification: Double, at point: CGPoint, in size: CGSize) {
        if pinchBase == nil {
            stopAnimation()
            anchor(at: point, in: size)
            pinchBase = zoom
        }
        zoom = min(3, max(0, (pinchBase ?? 0) + log2(max(0.05, magnification)) * 1.3))
    }

    func pinchEnded() {
        pinchBase = nil
        if !pinned { snap(to: zoom.rounded()) }
    }

    // MARK: ⌘ + 휠

    /// delta는 확대 단계 단위다. 눈금이 있는 휠은 `eased`로 받아 눈금 사이를 스프링으로 잇는다.
    func wheelChanged(by delta: Double, eased: Bool, at point: CGPoint, in size: CGSize) {
        if wheelStart == nil {
            anchor(at: point, in: size)
            wheelStart = zoom
            wheelTarget = zoom
        }
        wheelTarget = min(3, max(0, wheelTarget + delta))
        wheelEased = eased
        if eased {
            // 붙을 단계가 굴린 쪽으로 더 멀리 있으면 그 단계로 바로 간다. 한 눈금 굴린 뒤 중간에서 머뭇거리지 않는다.
            let level = wheelLevel()
            let moved = wheelTarget - (wheelStart ?? wheelTarget)
            chase(moved > 0 ? max(wheelTarget, level) : moved < 0 ? min(wheelTarget, level) : wheelTarget)
        } else {
            stopAnimation()
            zoom = wheelTarget
        }
        // 눈금이 있는 휠은 끝났다는 신호를 주지 않는다. 잠시 멈추면 끝난 것으로 본다.
        wheelIdle?.cancel()
        wheelIdle = Task { [weak self] in
            try? await Task.sleep(for: .milliseconds(240))
            guard !Task.isCancelled else { return }
            self?.wheelEnded()
        }
    }

    /// 가까운 단계로 붙는다.
    func wheelEnded() {
        wheelIdle?.cancel()
        wheelIdle = nil
        guard wheelStart != nil else { return }
        let level = wheelLevel()
        wheelStart = nil
        if !pinned { snap(to: level) }
    }

    /// 휠을 놓으면 붙을 단계. 눈금이 있는 휠은 한 눈금만 굴려도 굴린 쪽의 다음 단계로 간다.
    private func wheelLevel() -> Double {
        let start = wheelStart ?? wheelTarget
        let level = wheelTarget.rounded()
        let moved = wheelTarget - start
        if wheelEased, level == start.rounded(), abs(moved) > 0.18 {
            return min(3, max(0, start.rounded() + (moved > 0 ? 1 : -1)))
        }
        return level
    }

    // MARK: 단계로 가기

    func step(_ delta: Double) { snap(to: ((animation == nil ? zoom : goal) + delta).rounded()) }

    /// 목표 단계로 스프링처럼 다가간다. 넘치지 않고 멎는 감쇠를 쓴다.
    /// 단계가 바뀌면 클릭으로 따로 접고 펼친 턴을 기본으로 되돌린다. 확대는 모든 턴의 기준을 다시 정하는 조작이다.
    func snap(to target: Double) {
        let next = min(3, max(0, target))
        if next != level {
            if level < 1 { anchor = .bottom }
            level = next
            if next >= 1 { restoreFolding(to: next) }
        }
        chase(next)
    }

    /// 새 단계의 기본(마지막 턴은 펼침, 나머지는 단계의 기준)으로 돌아간다.
    /// 기준과 같은 모습인 턴은 놓아 주어 확대 값을 따라 움직이게 하고, 이미 기본의 모습인 턴은 그대로 둔다.
    /// 그 밖의 턴만 0.18초 동안 기본의 모습으로 옮긴다.
    private func restoreFolding(to next: Double) {
        let now = clock
        let base = smooth(zoom - 1)
        let nextBase = next >= 2 ? 1.0 : 0.0
        let last = ticket.turns.last?.id
        var moving = false
        for turn in ticket.turns {
            let goal = turn.id == last ? 1.0 : nextBase
            let shown = openness(of: turn, at: now)
            if let pin = pins[turn.id] {
                if goal == nextBase, abs(shown - base) < 0.001 {
                    pins[turn.id] = nil
                } else if pin.to != goal {
                    pins[turn.id] = FoldPin(from: shown, to: goal, start: now)
                    moving = true
                }
            } else if goal != nextBase {
                pins[turn.id] = FoldPin(from: shown, to: goal, start: now)
                moving = moving || abs(shown - goal) > 0.001
            }
        }
        if moving { startFolding() }
    }

    /// 확대가 단계에 멎은 뒤, 겉모습이 바뀌지 않는 범위에서 턴별 상태를 정리한다.
    /// 기준과 같은 값으로 멎은 턴은 놓아 주고, 마지막 턴은 펼친 채로 붙들어 다음 축소에서 접히지 않게 한다.
    private func settlePins() {
        let now = clock
        let base = smooth(zoom - 1)
        let last = ticket.turns.last?.id
        for turn in ticket.turns {
            if let pin = pins[turn.id] {
                if turn.id != last, pin.done(at: now), pin.to == base { pins[turn.id] = nil }
            } else if turn.id == last, base == 1 {
                pins[turn.id] = .settled(1)
            }
        }
    }

    /// 움직이는 중에 목표가 바뀌면 속도를 이어받아 새 목표로 간다.
    private func chase(_ target: Double) {
        goal = target
        guard animation == nil else { return }
        animation = Task { [weak self] in
            var last = ContinuousClock.now
            while !Task.isCancelled {
                try? await Task.sleep(for: .milliseconds(8))
                guard let self, !Task.isCancelled else { return }
                let now = ContinuousClock.now
                let dt = min(0.032, Self.seconds(now - last))
                last = now
                let acceleration = 170 * (self.goal - self.zoom) - 26 * self.velocity
                self.velocity += acceleration * dt
                self.zoom += self.velocity * dt
                if abs(self.goal - self.zoom) < 0.0008, abs(self.velocity) < 0.01 {
                    self.zoom = self.goal
                    self.velocity = 0
                    self.animation = nil
                    self.settlePins()
                    return
                }
            }
        }
    }

    private func stopAnimation() {
        animation?.cancel()
        animation = nil
        velocity = 0
    }

    private static func seconds(_ duration: Duration) -> Double {
        Double(duration.components.seconds) + Double(duration.components.attoseconds) / 1e18
    }
}
