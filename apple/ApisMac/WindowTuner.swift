import AppKit
import SwiftUI

/// 창의 신호등(닫기·줄이기·키우기)을 시안의 자리로 옮긴다: 제목 줄(44)의 가운데, 시안의 동그라미 자리(x 18~70)와 가운데를 맞춘다.
/// 창 크기가 바뀌거나 전체 화면에서 돌아오면 AppKit이 다시 놓으므로 그때마다 옮긴다.
struct WindowTuner: NSViewRepresentable {
    func makeNSView(context: Context) -> NSView { TunerView() }
    func updateNSView(_ nsView: NSView, context: Context) { (nsView as? TunerView)?.place() }

    final class TunerView: NSView {
        private var observers: [NSObjectProtocol] = []
        override func viewDidMoveToWindow() {
            super.viewDidMoveToWindow()
            observers.forEach(NotificationCenter.default.removeObserver)
            guard let window else { return }
            for name in [NSWindow.didResizeNotification, NSWindow.didExitFullScreenNotification, NSWindow.didBecomeKeyNotification, NSWindow.didResignKeyNotification] {
                observers.append(NotificationCenter.default.addObserver(forName: name, object: window, queue: .main) { [weak self] _ in
                    MainActor.assumeIsolated { self?.place() }
                })
            }
            DispatchQueue.main.async { self.place() }
        }
        func place() {
            guard let window, !window.styleMask.contains(.fullScreen) else { return }
            let types: [NSWindow.ButtonType] = [.closeButton, .miniaturizeButton, .zoomButton]
            let buttons = types.compactMap { window.standardWindowButton($0) }
            guard buttons.count == 3, let bar = buttons[0].superview else { return }
            let gap = buttons[1].frame.minX - buttons[0].frame.maxX
            let total = buttons.reduce(0) { $0 + $1.frame.width } + gap * 2
            var x = 44 - total / 2
            for b in buttons {
                // 제목 줄 띠 안의 좌표(아래가 원점): 창 위에서 22 아래가 단추의 가운데
                let y = bar.bounds.height - 22 - b.frame.height / 2
                b.setFrameOrigin(NSPoint(x: x, y: y))
                x += b.frame.width + gap
            }
        }
    }
}
