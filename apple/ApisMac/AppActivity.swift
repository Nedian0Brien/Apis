import AppKit
import Observation

/// 앱이 앞에 있는지, 창이 보이는지. 마크처럼 계속 움직이는 그림이 보이지 않을 때 쉬게 한다.
@MainActor
@Observable
final class AppActivity {
    static let shared = AppActivity()
    private(set) var active = true
    private(set) var visible = true

    private init() {
        active = NSApplication.shared.isActive
        let nc = NotificationCenter.default
        nc.addObserver(forName: NSApplication.didFinishLaunchingNotification, object: nil, queue: .main) { _ in
            MainActor.assumeIsolated { AppActivity.shared.active = NSApplication.shared.isActive; AppActivity.shared.refreshVisibility() }
        }
        // 숨긴 채 실행했거나 창을 내리고 올릴 때도 다시 본다
        for name in [NSWindow.didMiniaturizeNotification, NSWindow.didDeminiaturizeNotification, NSWindow.willCloseNotification] {
            nc.addObserver(forName: name, object: nil, queue: .main) { _ in
                MainActor.assumeIsolated { DispatchQueue.main.async { AppActivity.shared.refreshVisibility() } }
            }
        }
        nc.addObserver(forName: NSApplication.didBecomeActiveNotification, object: nil, queue: .main) { _ in
            MainActor.assumeIsolated { AppActivity.shared.active = true }
        }
        nc.addObserver(forName: NSApplication.didResignActiveNotification, object: nil, queue: .main) { _ in
            MainActor.assumeIsolated { AppActivity.shared.active = false }
        }
        nc.addObserver(forName: NSWindow.didChangeOcclusionStateNotification, object: nil, queue: .main) { _ in
            MainActor.assumeIsolated { AppActivity.shared.refreshVisibility() }
        }
        nc.addObserver(forName: NSApplication.didHideNotification, object: nil, queue: .main) { _ in
            MainActor.assumeIsolated { AppActivity.shared.refreshVisibility() }
        }
        nc.addObserver(forName: NSApplication.didUnhideNotification, object: nil, queue: .main) { _ in
            MainActor.assumeIsolated { AppActivity.shared.refreshVisibility() }
        }
    }

    private func refreshVisibility() {
        // 확인용 `-forceActive`는 다른 세션에서 찍을 때 가려진 창도 보이는 것으로 둔다
        let now = Self.forceActive || NSApp.windows.contains { $0.isVisible && $0.occlusionState.contains(.visible) }
        if now != visible { visible = now }
    }

    /// 마크가 다시 그리는 간격. 보이지 않으면 nil(멈춤), 뒤에 있으면 드물게, 조용한 몸짓은 덜 자주.
    /// 확인용: `-forceActive YES`면 앞에 있는 것처럼 그린다(창을 앞으로 가져오지 않고 잰다)
    static let forceActive = UserDefaults.standard.bool(forKey: "forceActive")

    /// - quiet: 칸반 카드처럼 작고 여럿인 마크. 쉬는 몸짓이면 멈춘 자세로 둔다.
    func interval(calm: Bool, quiet: Bool = false) -> Double? {
        guard visible else { return nil }
        let active = self.active || Self.forceActive
        // 앱이 뒤에 있으면 조용한 마크는 멈추고, 일하거나 묻는 마크만 드물게 움직인다
        if !active { return calm ? nil : 1.0 / 10 }
        if quiet { return calm ? nil : 1.0 / 15 }
        // 일하는 마크도 초당 30번이면 몸짓이 이어져 보인다(60번의 절반 CPU)
        return calm ? 1.0 / 15 : 1.0 / 30
    }
}
