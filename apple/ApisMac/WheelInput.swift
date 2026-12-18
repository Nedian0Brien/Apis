import AppKit

/// ⌘를 누른 채 굴린 휠은 확대 값으로, ⌘ 없이 굴린 휠은 채팅 목록의 스크롤로 바꾼다.
@MainActor
final class WheelInput {
    static let shared = WheelInput()
    private var monitor: Any?
    weak var model: ZoomModel?

    /// 정밀 스크롤(트랙패드, Magic Mouse)에서 한 단계에 해당하는 거리.
    private static let pointsPerLevel = 160.0
    /// 눈금이 있는 휠의 한 눈금에 해당하는 확대 값.
    private static let levelPerNotch = 0.3

    func attach(_ model: ZoomModel) {
        self.model = model
        guard monitor == nil else { return }
        monitor = NSEvent.addLocalMonitorForEvents(matching: .scrollWheel) { event in
            let command = event.modifierFlags.contains(.command)
            let momentum = !event.momentumPhase.isEmpty
            let ended = event.phase.contains(.ended) || event.phase.contains(.cancelled)
            let precise = event.hasPreciseScrollingDeltas
            let rawY = event.scrollingDeltaY
            // 시스템의 스크롤 방향 설정과 상관없이, 휠을 앞으로 굴리거나 손가락을 위로 밀면 확대다.
            let forward = event.isDirectionInvertedFromDevice ? -event.scrollingDeltaY : event.scrollingDeltaY
            var point = CGPoint.zero
            var size = CGSize.zero
            if let view = event.window?.contentView {
                size = view.bounds.size
                point = CGPoint(x: event.locationInWindow.x, y: size.height - event.locationInWindow.y)
            }
            // 커진 마크가 열려 있으면 휠은 그 목록(명령)이 받는다
            if MainActor.assumeIsolated({ WheelInput.shared.model?.overlayOpen == true }) { return event }
            // 오른쪽 칸 위의 휠: 작업대면 캔버스를 밀거나(⌘면 확대) 하고, 다른 탭이면 그대로 둔다
            let rawX = event.scrollingDeltaX
            let inRight = MainActor.assumeIsolated { () -> Bool? in
                guard let model = WheelInput.shared.model, model.zoom > 0.98 else { return nil }
                let m = model.metrics(size)
                guard m.right, point.x >= m.sideW + m.talkW else { return nil }
                if let r = model.benchRect(size), r.contains(point) {
                    let d = precise ? 1.0 : 40.0
                    model.benchWheel(dx: -rawX * d, dy: -rawY * d, command: command, at: point, in: size)
                    return true
                }
                return false
            }
            if let inRight { return inRight ? nil : event }
            // 가로가 더 큰 휠(⌘ 없이)은 대화 줄이 받지 않는다: 넓은 표·코드 블록이 옆으로 밀린다
            if !command, abs(rawX) > abs(rawY) { return event }
            let consumed = MainActor.assumeIsolated {
                WheelInput.shared.handle(
                    command: command, momentum: momentum, ended: ended, precise: precise,
                    forward: forward, rawY: rawY, point: point, size: size
                )
            }
            return consumed ? nil : event
        }
    }

    private func handle(
        command: Bool, momentum: Bool, ended: Bool, precise: Bool,
        forward: Double, rawY: Double, point: CGPoint, size: CGSize
    ) -> Bool {
        guard let model else { return false }
        guard command else {
            model.wheelEnded()
            // 시스템이 준 방향 그대로 쓴다. 눈금이 있는 휠은 줄 수로 오고, 천천히 굴리면 한 눈금이 1보다 작게 온다.
            // 한 눈금을 적어도 40pt로 친다.
            if rawY == 0 { return model.scrolled(by: 0, in: size) }
            let delta = precise ? -rawY : (rawY > 0 ? -1 : 1) * max(1, abs(rawY)) * 40
            return model.scrolled(by: delta, in: size)
        }
        // 손을 뗀 뒤 이어지는 관성 스크롤은 확대에 쓰지 않는다.
        if momentum { return true }
        if forward != 0, size.width > 0 {
            if precise {
                model.wheelChanged(by: forward / Self.pointsPerLevel, eased: false, at: point, in: size)
            } else {
                let notches = min(3, max(1, abs(forward)))
                let delta = (forward > 0 ? 1 : -1) * notches * Self.levelPerNotch
                model.wheelChanged(by: delta, eased: true, at: point, in: size)
            }
        }
        if ended { model.wheelEnded() }
        return true
    }
}
