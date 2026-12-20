import AppKit
import SwiftUI

/// 마크를 그리는 따로 떼어 낸 판. 정해진 간격마다 그 시각의 마크 한 장을 그림으로 만들어 이 판에만 그린다.
/// 창 전체가 SwiftUI 호스팅 뷰 하나라서, 마크를 SwiftUI의 TimelineView로 움직이면 몸짓마다 창 전체의 그래프와 표시 목록이 다시 돈다
/// (일하는 동안 새로 올 것이 없어도 CPU 15%). 이 판은 SwiftUI가 아니라 그 비용이 없다. 누르기와 포인터는 받지 않는다.
struct CreatureCanvas: NSViewRepresentable {
    let mk: Double
    /// 다시 그리는 간격(초). nil이면 멈춘다(창이 보이지 않을 때)
    let interval: Double?
    /// 테마가 바뀌면 다시 그린다(그림 판은 창의 환경을 물려받지 않는다)
    let scheme: ColorScheme
    /// 마크 밖 여백 비율(기본 0.5)
    var pad: Double = CreatureCanvas.pad
    let picture: @MainActor (Double) -> CreaturePicture

    /// 마크 밖으로 나가는 것(떠오르는 z, 모자, 폴짝)의 여백
    static let pad = 0.5

    func makeNSView(context: Context) -> CreatureNSView { CreatureNSView() }

    func updateNSView(_ view: CreatureNSView, context: Context) {
        view.mk = mk
        view.pad = pad
        view.make = picture
        view.run(every: interval)
        view.redraw()
    }

    static func dismantleNSView(_ view: CreatureNSView, coordinator: ()) { view.run(every: nil) }

    func sizeThatFits(_ proposal: ProposedViewSize, nsView: CreatureNSView, context: Context) -> CGSize? {
        CGSize(width: mk, height: mk)
    }
}

final class CreatureNSView: NSView {
    var mk = 54.0
    var pad = CreatureCanvas.pad
    var make: (@MainActor (Double) -> CreaturePicture)?
    private var timer: Timer?
    private var every: Double?
    private var image: CGImage?
    private let renderer = ImageRenderer(content: AnyView(EmptyView()))

    override var isFlipped: Bool { true }
    /// 그림을 층(layer)에 바로 건넨다: 그릴 때 그림을 다시 옮겨 그리지 않는다. 마크 밖의 여백까지 펼친 아래층을 쓴다
    private let picture = CALayer()
    override var wantsUpdateLayer: Bool { true }
    override func updateLayer() { placeContents() }
    private func placeContents() {
        guard let layer else { return }
        if picture.superlayer !== layer { layer.addSublayer(picture); layer.masksToBounds = false }
        CATransaction.begin(); CATransaction.setDisableActions(true)
        let out = mk * pad
        picture.frame = CGRect(x: -out, y: -out, width: mk + 2 * out, height: mk + 2 * out)
        picture.contentsScale = window?.backingScaleFactor ?? 2
        picture.contents = image
        CATransaction.commit()
    }
    override func hitTest(_ point: NSPoint) -> NSView? { nil }
    override var acceptsFirstResponder: Bool { false }

    func run(every interval: Double?) {
        guard interval != every else { return }
        every = interval
        timer?.invalidate(); timer = nil
        guard let interval else { return }
        let t = Timer(timeInterval: interval, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated { if self?.onScreen == true { self?.redraw() } }
        }
        t.tolerance = interval * 0.1
        RunLoop.main.add(t, forMode: .common)
        timer = t
    }

    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        wantsLayer = true
        if window == nil { timer?.invalidate(); timer = nil; every = nil } else if image == nil { redraw() }   // 창에 붙은 첫 모습(이미 그렸으면 중복 래스터화하지 않는다)
    }

    /// 지금 화면에 보이는지: 창이 가려지지 않았고 이 판이 스크롤 밖으로 나가지 않았다(칸반의 화면 밖 카드).
    /// 타이머만 이것을 본다. 처음 모습과 값이 바뀐 때는 그대로 그려 둔다(다시 보일 때 빈 판이 되지 않게)
    var onScreen: Bool {
        guard let window, AppActivity.forceActive || window.occlusionState.contains(.visible) else { return false }
        return !visibleRect.isEmpty
    }

    func redraw() {
        guard let make, window != nil else { return }
        let side = mk * (1 + 2 * pad)
        let pic = make(Date().timeIntervalSinceReferenceDate)
        // 그림 판은 창의 환경을 물려받지 않는다: 테마를 직접 건넨다
        renderer.content = AnyView(pic.frame(width: side, height: side).environment(\.colorScheme, pic.scheme))
        renderer.scale = window?.backingScaleFactor ?? 2
        renderer.isOpaque = false
        image = renderer.cgImage
        if layer != nil { placeContents() } else { needsDisplay = true }
    }

    override func draw(_ dirtyRect: NSRect) {
        guard let image else { return }
        let out = mk * pad
        let rect = NSRect(x: -out, y: -out, width: mk + 2 * out, height: mk + 2 * out)
        NSImage(cgImage: image, size: rect.size).draw(in: rect, from: .zero, operation: .sourceOver, fraction: 1, respectFlipped: true, hints: nil)
    }
}
