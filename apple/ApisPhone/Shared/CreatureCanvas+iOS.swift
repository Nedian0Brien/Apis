import Observation
import SwiftUI
import UIKit

/// 앱이 앞에 있는지. 마크처럼 계속 움직이는 그림이 앱이 뒤로 가면 쉬게 한다(Mac의 `AppActivity`와 같은 일, UIKit 알림으로).
@MainActor
@Observable
final class AppActivity {
    static let shared = AppActivity()
    private(set) var active = true

    /// 확인용: `-forceActive YES`면 앞에 있는 것처럼 그린다
    static let forceActive = UserDefaults.standard.bool(forKey: "forceActive")

    private init() {
        let nc = NotificationCenter.default
        nc.addObserver(forName: UIApplication.didBecomeActiveNotification, object: nil, queue: .main) { _ in
            MainActor.assumeIsolated { AppActivity.shared.active = true }
        }
        nc.addObserver(forName: UIApplication.willResignActiveNotification, object: nil, queue: .main) { _ in
            MainActor.assumeIsolated { AppActivity.shared.active = false }
        }
    }

    /// 마크가 다시 그리는 간격. 뒤에 있으면 멈춘다. 조용한 몸짓과 작은 마크는 덜 자주.
    func interval(calm: Bool, quiet: Bool = false) -> Double? {
        guard active || Self.forceActive else { return nil }
        if quiet { return calm ? nil : 1.0 / 15 }
        return calm ? 1.0 / 15 : 1.0 / 30
    }
}

/// 마크를 그리는 따로 떼어 낸 판(Mac `CreatureCanvas`의 iOS판). 정해진 간격마다 그 시각의 마크 한 장을 그림으로 만들어
/// 이 층에만 놓는다. 마크가 움직여도 화면의 SwiftUI 그래프는 다시 돌지 않는다. 누르기는 받지 않는다.
struct CreatureCanvas: UIViewRepresentable {
    let mk: Double
    let interval: Double?
    let scheme: ColorScheme
    let picture: @MainActor (Double) -> CreaturePicture

    static let pad = 0.5

    func makeUIView(context: Context) -> CreatureUIView { CreatureUIView() }

    func updateUIView(_ view: CreatureUIView, context: Context) {
        view.mk = mk
        view.make = picture
        view.run(every: interval)
        view.redraw()
    }

    static func dismantleUIView(_ view: CreatureUIView, coordinator: ()) { view.run(every: nil) }

    func sizeThatFits(_ proposal: ProposedViewSize, uiView: CreatureUIView, context: Context) -> CGSize? {
        CGSize(width: mk, height: mk)
    }
}

final class CreatureUIView: UIView {
    var mk = 54.0
    var make: (@MainActor (Double) -> CreaturePicture)?
    private var timer: Timer?
    private var every: Double?
    private let renderer = ImageRenderer(content: AnyView(EmptyView()))
    private let picture = CALayer()

    override init(frame: CGRect) {
        super.init(frame: frame)
        isUserInteractionEnabled = false
        backgroundColor = .clear
        clipsToBounds = false
        layer.addSublayer(picture)
    }

    required init?(coder: NSCoder) { fatalError() }

    func run(every interval: Double?) {
        guard interval != every else { return }
        every = interval
        timer?.invalidate(); timer = nil
        guard let interval else { return }
        let t = Timer(timeInterval: interval, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated { if self?.window != nil { self?.redraw() } }
        }
        t.tolerance = interval * 0.1
        RunLoop.main.add(t, forMode: .common)
        timer = t
    }

    override func didMoveToWindow() {
        super.didMoveToWindow()
        if window == nil { timer?.invalidate(); timer = nil; every = nil } else { redraw() }
    }

    func redraw() {
        guard let make, window != nil else { return }
        let side = mk * (1 + 2 * CreatureCanvas.pad)
        let pic = make(Date().timeIntervalSinceReferenceDate)
        renderer.content = AnyView(pic.frame(width: side, height: side).environment(\.colorScheme, pic.scheme))
        let scale = window?.screen.scale ?? traitCollection.displayScale
        renderer.scale = scale
        renderer.isOpaque = false
        CATransaction.begin(); CATransaction.setDisableActions(true)
        let out = mk * CreatureCanvas.pad
        picture.frame = CGRect(x: -out, y: -out, width: mk + 2 * out, height: mk + 2 * out)
        picture.contentsScale = scale
        picture.contents = renderer.cgImage
        CATransaction.commit()
    }
}
