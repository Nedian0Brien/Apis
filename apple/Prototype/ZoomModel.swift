import AppKit
import SwiftUI

/// 확대 값 하나가 화면 전체를 정한다. 0은 칸반, 1은 요약본, 2는 상세 메시지, 3은 도구 사용 기록이다.
@MainActor
@Observable
final class ZoomModel {
    var zoom: Double = 0
    var ticketID: String
    var turnID: String
    /// 고른 턴을 바꾸기 직전의 턴. 목록이 새 자리로 튀지 않고 옮겨 가도록 둘 사이를 잇는다.
    var previousTurnID: String
    /// 0이면 직전 턴, 1이면 지금 고른 턴이 제자리에 머문다.
    var focusBlend: Double = 1
    /// 실행 인자 `-zoom`으로 값을 고정했는지. 고정하면 핀치나 휠을 놓아도 정수 단계로 붙지 않는다.
    var pinned = false

    let tickets = SampleData.tickets
    @ObservationIgnored private var pinchBase: Double?
    @ObservationIgnored private var animation: Task<Void, Never>?
    @ObservationIgnored private var goal = 0.0
    @ObservationIgnored private var velocity = 0.0
    @ObservationIgnored private var focusAnimation: Task<Void, Never>?
    @ObservationIgnored private var lastClick: (turn: String, point: CGPoint, time: ContinuousClock.Instant)?
    @ObservationIgnored private var wheelStart: Double?
    @ObservationIgnored private var wheelTarget = 0.0
    @ObservationIgnored private var wheelEased = false
    @ObservationIgnored private var wheelIdle: Task<Void, Never>?

    init() {
        let defaults = UserDefaults.standard
        let first = defaults.string(forKey: "ticket").flatMap { id in SampleData.tickets.first { $0.id == id } }
            ?? SampleData.tickets.first { $0.id == "summary-api" }
            ?? SampleData.tickets[0]
        let turn = defaults.string(forKey: "turn").flatMap { id in first.turns.first { $0.id == id }?.id }
            ?? first.turns.last?.id ?? ""
        ticketID = first.id
        turnID = turn
        previousTurnID = turn
        if defaults.object(forKey: "zoom") != nil {
            zoom = min(3, max(0, defaults.double(forKey: "zoom")))
            pinned = true
        }
        goal = zoom
    }

    var ticket: Ticket { tickets.first { $0.id == ticketID } ?? tickets[0] }

    func tickets(in column: BoardColumn) -> [Ticket] { tickets.filter { $0.column == column } }

    /// 티켓이 놓인 열과 줄.
    func position(of ticket: Ticket) -> (column: Int, row: Int) {
        let column = BoardColumn.allCases.firstIndex(of: ticket.column) ?? 0
        let row = tickets(in: ticket.column).firstIndex { $0.id == ticket.id } ?? 0
        return (column, row)
    }

    // MARK: 고르기

    func open(_ id: String) {
        select(ticket: id)
        snap(to: 1)
    }

    private func select(ticket id: String) {
        guard id != ticketID, let next = tickets.first(where: { $0.id == id }) else { return }
        focusAnimation?.cancel()
        ticketID = next.id
        turnID = next.turns.last?.id ?? ""
        previousTurnID = turnID
        focusBlend = 1
    }

    /// 턴을 고른다. 확대하는 동안 이 턴의 위쪽 끝이 같은 높이에 머문다.
    func focus(turn id: String) {
        guard id != turnID, ticket.turns.contains(where: { $0.id == id }) else { return }
        previousTurnID = turnID
        turnID = id
        focusBlend = 0
        focusAnimation?.cancel()
        focusAnimation = Task { [weak self] in
            let start = ContinuousClock.now
            while !Task.isCancelled {
                try? await Task.sleep(for: .milliseconds(8))
                guard let self, !Task.isCancelled else { return }
                let progress = Self.seconds(ContinuousClock.now - start) / 0.32
                self.focusBlend = min(1, progress)
                if progress >= 1 { return }
            }
        }
    }

    /// 채팅에서 누른 자리를 받는다. 한 번 누르면 그 아래의 턴을 고르고, 같은 자리를 이어서 한 번 더 누르면 한 단계 들어간다.
    /// 첫 클릭으로 목록이 움직여도 두 번째 클릭은 처음 누른 턴으로 친다.
    func clicked(at point: CGPoint, in size: CGSize) {
        guard zoom > 0.98 else {
            lastClick = nil
            return
        }
        let now = ContinuousClock.now
        if let last = lastClick, Self.seconds(now - last.time) < NSEvent.doubleClickInterval,
           abs(point.x - last.point.x) < 6, abs(point.y - last.point.y) < 6 {
            lastClick = nil
            enter(turn: last.turn)
            return
        }
        lastClick = nil
        // 티켓을 눌러 들어오는 중의 클릭은 턴을 고르는 데 쓰지 않는다.
        guard animation == nil else { return }
        let hit = TurnLayout.turn(
            at: point, in: size, turns: ticket.turns, zoom: zoom,
            focusID: turnID, previousID: previousTurnID, blend: focusBlend
        )
        guard let hit else { return }
        lastClick = (hit, point, now)
        focus(turn: hit)
    }

    /// 그 턴을 고르고 한 단계 더 들어간다.
    func enter(turn id: String) {
        focus(turn: id)
        let level = (animation == nil ? zoom : goal).rounded()
        if level < 3 { snap(to: max(1, level) + 1) }
    }

    /// 확대를 시작할 때 포인터가 가리키는 티켓이나 턴을 기준으로 삼는다. 좌표는 창의 왼쪽 위가 원점이다.
    func anchor(at point: CGPoint, in size: CGSize) {
        if zoom < 0.02 {
            let metrics = KanbanMetrics(size: size)
            let hit = tickets.first { ticket in
                let place = position(of: ticket)
                return metrics.cardFrame(column: place.column, row: place.row).contains(point)
            }
            if let hit { select(ticket: hit.id) }
        } else if zoom > 0.98 {
            let hit = TurnLayout.turn(
                at: point, in: size, turns: ticket.turns, zoom: zoom,
                focusID: turnID, previousID: previousTurnID, blend: focusBlend
            )
            if let hit { focus(turn: hit) }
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
    func snap(to target: Double) { chase(min(3, max(0, target))) }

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
