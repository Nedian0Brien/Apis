import AppKit
import SwiftUI

/// 확대 값 하나가 화면 전체의 기준을 정한다. 0은 칸반, 1은 요약본, 2는 상세 메시지, 3은 도구 사용 기록이다.
/// 채팅 안에서는 턴마다 접고 펼친 상태가 그 기준 위에 얹힌다.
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
    /// 턴마다 기준에 더하는 값. +2는 어느 단계에서든 펼침, −2는 어느 단계에서든 접힘, 0은 확대 단계를 따름.
    var offsets: [String: Double] = [:]
    var anchor: ScrollAnchor = .bottom
    /// 실행 인자 `-zoom`으로 값을 고정했는지. 고정하면 핀치나 휠을 놓아도 정수 단계로 붙지 않는다.
    var pinned = false
    /// 실행 인자 `-depth`. 모든 턴을 이 깊이(0 접힘, 1 메시지까지, 2 전부)로 그린다. 화면을 찍어 확인할 때 쓴다.
    var depthOverride: Double?

    let tickets = SampleData.tickets
    @ObservationIgnored private var pinchBase: Double?
    @ObservationIgnored private var animation: Task<Void, Never>?
    @ObservationIgnored private var goal = 0.0
    @ObservationIgnored private var velocity = 0.0
    /// 마지막으로 향한 확대 단계. 단계가 바뀌면 턴마다 접고 펼친 것을 기본으로 되돌린다.
    @ObservationIgnored private var level = 0.0
    @ObservationIgnored private var offsetGoals: [String: Double] = [:]
    @ObservationIgnored private var offsetVelocity: [String: Double] = [:]
    @ObservationIgnored private var offsetAnimation: Task<Void, Never>?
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
            depthOverride = min(2, max(0, defaults.double(forKey: "depth")))
        }
        if defaults.string(forKey: "scroll") == "top", let id = first.turns.first?.id {
            anchor = .turn(id: id, y: 0)
        }
        goal = zoom
        level = zoom.rounded()
        resetFolding()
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

    /// 확대 단계가 정하는 기준 깊이. 요약본에서 0, 상세 메시지에서 1, 도구 사용 기록에서 2다.
    private var baseDepth: Double { min(2, max(0, zoom - 1)) }

    func depth(of turn: Turn) -> Double {
        depthOverride ?? min(2, max(0, baseDepth + (offsets[turn.id] ?? 0)))
    }

    func layout(in size: CGSize) -> ChatLayout {
        ChatLayout.make(turns: ticket.turns, depths: ticket.turns.map(depth(of:)), width: ChatMetrics.columnWidth(size))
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

    /// 창 안의 한 점(왼쪽 위가 원점) 아래에 있는 턴과, 그 턴의 위쪽 끝이 목록 창에서 놓인 높이.
    private func turn(at point: CGPoint, in size: CGSize) -> (id: String, y: Double)? {
        let viewport = ChatMetrics.viewport(size)
        let local = CGPoint(x: point.x - ChatMetrics.columnX(size), y: point.y - ChatMetrics.headerBottom)
        guard local.y >= 0, local.y <= viewport else { return nil }
        let layout = layout(in: size)
        let scroll = scroll(for: layout, viewport: viewport)
        guard let box = layout.turn(at: CGPoint(x: local.x, y: local.y + scroll), width: ChatMetrics.columnWidth(size)) else { return nil }
        return (box.id, box.top - scroll)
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
        offsetAnimation?.cancel()
        offsetAnimation = nil
        offsetVelocity = [:]
        offsets = ticket.turns.last.map { [$0.id: 2] } ?? [:]
        offsetGoals = offsets
        if case .turn = anchor, UserDefaults.standard.string(forKey: "scroll") == "top" { return }
        anchor = .bottom
    }

    /// 채팅에서 누른 자리를 받는다. 그 아래의 턴이 펼쳐져 있으면 접고, 아니면 끝까지 펼친다.
    func clicked(at point: CGPoint, in size: CGSize) {
        // 티켓을 눌러 들어오는 중의 클릭은 턴에 쓰지 않는다.
        guard zoom > 0.98, animation == nil, depthOverride == nil else { return }
        // 더블클릭의 두 번째 클릭은 버린다. 첫 클릭으로 목록이 움직인 뒤라 다른 턴에 떨어질 수 있다.
        let time = ContinuousClock.now
        if let last = lastClick, Self.seconds(time - last.time) < NSEvent.doubleClickInterval,
           abs(point.x - last.point.x) < 6, abs(point.y - last.point.y) < 6 {
            return
        }
        lastClick = (point, time)
        guard let hit = turn(at: point, in: size), let turn = ticket.turns.first(where: { $0.id == hit.id }) else { return }
        let now = depth(of: turn)
        // 접을지 펼칠지는 지금 보이는 깊이가 아니라 향하고 있는 깊이로 정한다. 움직이는 중에 눌러도 반대로 간다.
        let heading = min(2, max(0, baseDepth + (offsetGoals[hit.id] ?? 0)))
        anchor = .turn(id: hit.id, y: hit.y)
        // 지금 보이는 깊이에서 출발하게 맞춘 뒤 목표로 보낸다. 기준에 가려 있던 만큼을 건너뛴다.
        offsets[hit.id] = now - baseDepth
        offsetGoals[hit.id] = heading > 1.5 ? -2 : 2
        animateOffsets()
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
        let layout = layout(in: size)
        let limit = max(0, layout.height - viewport)
        let next = min(limit, max(0, scroll(for: layout, viewport: viewport) + delta))
        if next >= limit - 0.5 {
            anchor = .bottom
        } else if let first = layout.turns.first {
            anchor = .turn(id: first.id, y: -next)
        }
        return true
    }

    private func animateOffsets() {
        guard offsetAnimation == nil else { return }
        offsetAnimation = Task { [weak self] in
            var last = ContinuousClock.now
            while !Task.isCancelled {
                try? await Task.sleep(for: .milliseconds(8))
                guard let self, !Task.isCancelled else { return }
                let now = ContinuousClock.now
                let dt = min(0.032, Self.seconds(now - last))
                last = now
                var busy = false
                for (id, goal) in self.offsetGoals {
                    var value = self.offsets[id] ?? 0
                    var speed = self.offsetVelocity[id] ?? 0
                    guard value != goal || speed != 0 else { continue }
                    speed += (110 * (goal - value) - 21 * speed) * dt
                    value += speed * dt
                    if abs(goal - value) < 0.002, abs(speed) < 0.02 {
                        value = goal
                        speed = 0
                    } else {
                        busy = true
                    }
                    self.offsets[id] = value
                    self.offsetVelocity[id] = speed
                }
                if !busy {
                    self.offsetAnimation = nil
                    return
                }
            }
        }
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
            if next >= 1 { restoreFolding() }
        }
        chase(next)
    }

    /// 마지막 턴은 펼침, 나머지는 확대 단계를 따름. 지금 보이는 깊이에서 출발해 그 상태로 옮겨 간다.
    private func restoreFolding() {
        let last = ticket.turns.last?.id
        for turn in ticket.turns {
            offsets[turn.id] = depth(of: turn) - baseDepth
            offsetGoals[turn.id] = turn.id == last ? 2 : 0
        }
        animateOffsets()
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
