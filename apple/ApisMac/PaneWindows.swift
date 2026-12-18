import AppKit
import SwiftUI

// 오른쪽 칸의 탭을 창 밖으로 끌어 놓으면 그 탭만 담은 창을 놓은 자리에 띄운다(intent_pane-window).
// 끄는 손끝이 창 밖으로 나가면 대화 창 안에 그릴 수 없으므로, 화면 위에 뜨는 작은 판으로 탭 알약과 「새 창」을 따라 보인다.

@MainActor
final class PaneWindows: NSObject, NSWindowDelegate {
    static let shared = PaneWindows()
    private var windows: [String: NSWindow] = [:]
    private weak var model: ZoomModel?
    private var ghostPanel: NSPanel?
    private var ghostKind: String?
    /// 대화 창(창을 밖으로 끄는 기준). WindowTuner가 창에 붙을 때 넣는다
    weak var mainWindow: NSWindow?

    /// 떼어 낼 수 있는지: 작업대는 손 조작이 대화 창 좌표에 묶여 있어 떼지 않고, 혼자 남은 세션 정보는 칸이 비면 다시 서므로 떼지 않는다
    static func canDetach(_ model: ZoomModel, _ kind: String) -> Bool {
        guard kind != "bench" else { return false }
        if kind == "info", model.panes.groups.count == 1, model.panes.groups[0].tabs == ["info"] { return false }
        return true
    }

    // MARK: 창

    /// 그 종류의 창을 화면 자리(왼쪽 아래가 원점인 화면 좌표)에 띄운다. 손끝이 새 창의 제목 줄에 오게 놓는다
    func open(_ model: ZoomModel, _ kind: String, at point: NSPoint) {
        self.model = model
        if let w = windows[kind] { w.makeKeyAndOrderFront(nil); return }
        let size: NSSize = switch kind {
        case "browser": NSSize(width: 960, height: 720)
        case "term": NSSize(width: 760, height: 480)
        case "changes", "files": NSSize(width: 720, height: 680)
        default: NSSize(width: 460, height: 640)
        }
        let w = NSWindow(contentRect: NSRect(origin: .zero, size: size),
                         styleMask: [.titled, .closable, .miniaturizable, .resizable, .fullSizeContentView],
                         backing: .buffered, defer: false)
        w.titlebarAppearsTransparent = true
        w.isReleasedWhenClosed = false
        w.title = PaneTab.label(model, kind).name
        w.minSize = NSSize(width: PaneSize.minW, height: PaneSize.minH + 40)
        w.contentView = NSHostingView(rootView: DetachedPane(model: model, kind: kind))
        w.delegate = self
        w.identifier = NSUserInterfaceItemIdentifier("pane-\(kind)")
        var frame = NSRect(x: point.x - 80, y: point.y + 14 - size.height, width: size.width, height: size.height)
        if let screen = NSScreen.screens.first(where: { $0.frame.contains(point) }) ?? NSScreen.main {
            frame = w.constrainFrameRect(frame, to: screen)
            let v = screen.visibleFrame
            frame.origin.x = min(max(frame.origin.x, v.minX), v.maxX - frame.width)
            frame.origin.y = min(max(frame.origin.y, v.minY), v.maxY - frame.height)
        }
        w.setFrame(frame, display: false)
        windows[kind] = w
        w.makeKeyAndOrderFront(nil)
    }

    /// 창을 닫는다(칸으로 가져올 때). 닫히며 떼어 낸 목록에서 빠진다
    func close(_ kind: String) {
        windows[kind]?.close()
    }

    func windowWillClose(_ notification: Notification) {
        guard let w = notification.object as? NSWindow, let kind = windows.first(where: { $0.value === w })?.key else { return }
        windows[kind] = nil
        model?.detachedPanes.removeAll { $0 == kind }
    }

    /// 떼어 낸 창의 제목을 탭 이름(파일 이름, 페이지 제목, 셸 이름)에 맞춘다
    func retitle(_ kind: String, _ title: String) {
        if let w = windows[kind], w.title != title { w.title = title }
    }

    // MARK: 창 밖으로 끄는 동안의 알약

    func showGhost(_ model: ZoomModel, _ kind: String, at point: NSPoint) {
        if ghostPanel == nil || ghostKind != kind {
            ghostPanel?.orderOut(nil)
            let p = NSPanel(contentRect: NSRect(x: 0, y: 0, width: 10, height: 10), styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
            p.isOpaque = false
            p.backgroundColor = .clear
            p.hasShadow = false
            p.level = .floating
            p.ignoresMouseEvents = true
            p.collectionBehavior = [.canJoinAllSpaces, .transient]
            let host = NSHostingView(rootView: PaneGhost(model: model, kind: kind, caption: "새 창").padding(14))
            host.sizingOptions = [.intrinsicContentSize]
            p.contentView = host
            p.setContentSize(host.fittingSize)
            ghostPanel = p
            ghostKind = kind
        }
        guard let p = ghostPanel else { return }
        // 손끝 오른쪽 아래(그림자 여백 14를 뺀다)
        p.setFrameTopLeftPoint(NSPoint(x: point.x + 12 - 14, y: point.y - 10 + 14))
        if !p.isVisible { p.orderFrontRegardless() }
    }

    func hideGhost() {
        ghostPanel?.orderOut(nil)
        ghostPanel = nil
        ghostKind = nil
    }

    /// 대화 창 좌표(내용 왼쪽 위가 원점, 아래로 커진다)의 점을 화면 좌표로
    func screenPoint(_ p: CGPoint) -> NSPoint? {
        guard let w = mainWindow, let content = w.contentView else { return nil }
        let inWindow = content.convert(NSPoint(x: p.x, y: content.isFlipped ? p.y : content.bounds.height - p.y), to: nil)
        return w.convertPoint(toScreen: inWindow)
    }
}

/// 떼어 낸 창의 내용: 오른쪽 칸과 같은 유리 바탕 위에 그 탭 하나
struct DetachedPane: View {
    let model: ZoomModel
    let kind: String

    var body: some View {
        GeometryReader { geo in
            PaneBody(model: model, kind: kind, width: geo.size.width)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                .padding(.top, 30)
                .clipped()
        }
        .background(PaneGlass())
        .ignoresSafeArea()
        .onChange(of: PaneTab.label(model, kind).name, initial: true) { _, name in PaneWindows.shared.retitle(kind, name) }
    }
}

/// 끄는 탭의 알약(이름과 그림). 창 밖에서는 아래에 「새 창」을 단다
struct PaneGhost: View {
    let model: ZoomModel
    let kind: String
    var caption: String? = nil
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        let t = PaneTab.label(model, kind)
        let pill = Capsule(style: .continuous)
        HStack(spacing: 7) {
            SVGIcon(d: WinIcon.d(t.icon)).frame(width: 15, height: 15)
            Text(t.name).font(.system(size: 13)).lineLimit(1).frame(maxWidth: 140)
            if let caption {
                Text(caption).font(.system(size: 12)).foregroundStyle(Tok.accent)
                    .padding(.leading, 2)
            }
        }
        .foregroundStyle(Tok.fg)
        .padding(.horizontal, 12).frame(height: 28)
        .background(pill.fill(Tok.card))
        .overlay(pill.strokeBorder(scheme == .dark ? Color.white.opacity(0.14) : Tok.chipLine.color(scheme), lineWidth: 1))
        .shadow(color: .black.opacity(scheme == .dark ? 0.5 : 0.16), radius: 9, y: 3)
        .fixedSize()
    }
}
