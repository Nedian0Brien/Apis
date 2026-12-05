import AppKit
import SwiftUI

/// 받침의 글 쓰는 자리(TextEditor)가 파일·그림 드롭을 가로채지 않게 한다.
/// TextEditor의 NSTextView는 파일을 놓으면 경로를 글로 넣는다. AppKit은 놓은 자리에서 가장 안쪽의 받는 뷰에 드롭을 주므로
/// 그 형식을 빼야 창의 `.onDrop`(ZoomScreen → LiveImages.drop)이 받는다. 글을 끌어다 넣는 것은 그대로 받는다.
struct InputDropTrim: NSViewRepresentable {
    func makeNSView(context: Context) -> Probe { Probe() }
    func updateNSView(_ view: Probe, context: Context) { view.trimSoon() }

    final class Probe: NSView {
        private weak var textView: NSTextView?
        private var watch: NSObjectProtocol?

        override func viewDidMoveToWindow() {
            super.viewDidMoveToWindow()
            if let watch { NotificationCenter.default.removeObserver(watch) }
            watch = nil
            guard let window else { return }
            // NSTextView는 편집 상태가 바뀌면 받는 형식을 다시 등록한다. 창이 갱신될 때마다 확인한다(비교 한 번)
            watch = NotificationCenter.default.addObserver(forName: NSWindow.didUpdateNotification, object: window, queue: .main) { [weak self] _ in
                MainActor.assumeIsolated { self?.trim() }
            }
            trimSoon()
        }


        override func hitTest(_ point: NSPoint) -> NSView? { nil }

        func trimSoon() { DispatchQueue.main.async { [weak self] in self?.trim() } }

        private func trim() {
            if textView?.window == nil { textView = find() }
            guard let tv = textView else { return }
            // 글만 받는다. 파일·그림·URL은 옛 이름(Apple URL pasteboard type 등)으로도 등록되어 있어 빼는 목록으로는 다 막지 못한다
            guard tv.registeredDraggedTypes != [.string] else { return }
            tv.unregisterDraggedTypes()
            tv.registerForDraggedTypes([.string])
        }

        /// 이 뷰가 놓인 자리를 덮는 NSTextView(같은 TextEditor 안의 것)
        private func find() -> NSTextView? {
            guard let window, let root = window.contentView, bounds.width > 0 else { return nil }
            let mid = convert(NSPoint(x: bounds.midX, y: bounds.midY), to: nil)
            var stack: [NSView] = [root]
            while let v = stack.popLast() {
                if let tv = v as? NSTextView, tv.isEditable {
                    let box = tv.enclosingScrollView ?? tv
                    if box.convert(box.bounds, to: nil).contains(mid) { return tv }
                }
                stack.append(contentsOf: v.subviews)
            }
            return nil
        }

    }
}
