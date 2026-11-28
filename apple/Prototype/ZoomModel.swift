import SwiftUI

/// 확대 값 하나가 화면 전체를 정한다. 0은 칸반, 1은 요약본, 2는 상세 메시지, 3은 도구 사용 기록이다.
@MainActor
@Observable
final class ZoomModel {
    var zoom: Double = 0
    var ticketID: String
    var turnID: String
    /// 실행 인자 `-zoom`으로 값을 고정했는지. 고정하면 핀치를 놓아도 정수 단계로 붙지 않는다.
    var pinned = false

    let tickets = SampleData.tickets
    @ObservationIgnored private var pinchBase: Double?
    @ObservationIgnored private var animation: Task<Void, Never>?

    init() {
        let defaults = UserDefaults.standard
        let first = defaults.string(forKey: "ticket").flatMap { id in SampleData.tickets.first { $0.id == id } }
            ?? SampleData.tickets.first { $0.id == "summary-api" }
            ?? SampleData.tickets[0]
        ticketID = first.id
        turnID = defaults.string(forKey: "turn").flatMap { id in first.turns.first { $0.id == id }?.id }
            ?? first.turns.last?.id ?? ""
        if defaults.object(forKey: "zoom") != nil {
            zoom = min(3, max(0, defaults.double(forKey: "zoom")))
            pinned = true
        }
    }

    var ticket: Ticket { tickets.first { $0.id == ticketID } ?? tickets[0] }

    func tickets(in column: BoardColumn) -> [Ticket] { tickets.filter { $0.column == column } }

    /// 티켓이 놓인 열과 줄.
    func position(of ticket: Ticket) -> (column: Int, row: Int) {
        let column = BoardColumn.allCases.firstIndex(of: ticket.column) ?? 0
        let row = tickets(in: ticket.column).firstIndex { $0.id == ticket.id } ?? 0
        return (column, row)
    }

    func open(_ id: String) {
        guard let next = tickets.first(where: { $0.id == id }) else { return }
        ticketID = next.id
        turnID = next.turns.last?.id ?? ""
        snap(to: 1)
    }

    func pinchChanged(_ magnification: Double) {
        animation?.cancel()
        if pinchBase == nil { pinchBase = zoom }
        zoom = min(3, max(0, (pinchBase ?? 0) + log2(max(0.05, magnification)) * 1.3))
    }

    func pinchEnded() {
        pinchBase = nil
        if !pinned { snap(to: zoom.rounded()) }
    }

    func step(_ delta: Double) { snap(to: (zoom + delta).rounded()) }

    /// 목표 단계로 스프링처럼 다가간다. 넘치지 않고 멎는 감쇠를 쓴다.
    func snap(to target: Double) {
        animation?.cancel()
        let goal = min(3, max(0, target))
        animation = Task { [weak self] in
            var velocity = 0.0
            var last = ContinuousClock.now
            while !Task.isCancelled {
                try? await Task.sleep(for: .milliseconds(8))
                guard let self, !Task.isCancelled else { return }
                let now = ContinuousClock.now
                let elapsed = now - last
                last = now
                let dt = min(0.032, Double(elapsed.components.seconds) + Double(elapsed.components.attoseconds) / 1e18)
                let acceleration = 170 * (goal - self.zoom) - 26 * velocity
                velocity += acceleration * dt
                self.zoom += velocity * dt
                if abs(goal - self.zoom) < 0.0008, abs(velocity) < 0.01 {
                    self.zoom = goal
                    return
                }
            }
        }
    }
}
