import SwiftUI

// 오른쪽 칸을 그린다: 칸 나무(`PaneNode`)를 좌우·상하로 나누고, 칸마다 머리줄(탭, +, 나누기)과 고른 탭의 내용을 둔다.
// 맨 위 칸의 머리줄은 제목 줄 높이라 대화 칸의 제목 줄과 한 줄로 읽힌다(intent_right-panes).

enum PaneSize {
    /// 칸 하나의 가장 작은 크기: 이보다 작아지는 방향으로는 나누지도 끌지도 않는다
    static let minW = 280.0
    static let minH = 180.0
    /// 칸 사이(끄는 손잡이)
    static let gap = 7.0
    /// 맨 위가 아닌 칸의 머리줄
    static let bar = 40.0
}

/// 칸 나무의 한 마디
struct PaneNodeView: View {
    let model: ZoomModel
    let metrics: WindowMetrics
    let node: PaneNode
    let now: Date
    /// 창 위에 닿는지(머리줄이 제목 줄 높이), 오른쪽 끝에 닿는지(오른쪽 칸 숨기기 단추를 둔다), 왼쪽 끝에 닿는지
    let top: Bool
    let trailing: Bool
    let leading: Bool

    var body: some View {
        switch node {
        case .group(let g):
            PaneGroupView(model: model, metrics: metrics, group: g, now: now, top: top, trailing: trailing, leading: leading)
        case .split(let id, let axis, let ratio, let a, let b):
            GeometryReader { geo in
                let total = (axis == .h ? geo.size.width : geo.size.height) - PaneSize.gap
                let first = max(0, total * ratio)
                if axis == .h {
                    HStack(spacing: 0) {
                        AnyView(PaneNodeView(model: model, metrics: metrics, node: a, now: now, top: top, trailing: false, leading: leading)).frame(width: first)
                        PaneDivider(model: model, splitID: id, axis: axis, total: total, ratio: ratio)
                        AnyView(PaneNodeView(model: model, metrics: metrics, node: b, now: now, top: top, trailing: trailing, leading: false))
                    }
                } else {
                    VStack(spacing: 0) {
                        AnyView(PaneNodeView(model: model, metrics: metrics, node: a, now: now, top: top, trailing: trailing, leading: leading)).frame(height: first)
                        PaneDivider(model: model, splitID: id, axis: axis, total: total, ratio: ratio)
                        AnyView(PaneNodeView(model: model, metrics: metrics, node: b, now: now, top: false, trailing: trailing, leading: leading))
                    }
                }
            }
        }
    }
}

/// 칸 사이: 1px 선과 그 둘레의 끄는 자리(7). 끌면 두 칸의 크기가 바뀐다.
struct PaneDivider: View {
    let model: ZoomModel
    let splitID: UUID
    let axis: PaneAxis
    let total: Double
    let ratio: Double
    @State private var start: Double?
    @State private var hover = false

    var body: some View {
        let h = axis == .h
        ZStack {
            Rectangle().fill(hover || start != nil ? Tok.accent : Tok.line)
                .frame(width: h ? (hover || start != nil ? 2 : 1) : nil, height: h ? nil : (hover || start != nil ? 2 : 1))
        }
        .frame(width: h ? PaneSize.gap : nil, height: h ? nil : PaneSize.gap)
        .frame(maxWidth: h ? nil : .infinity, maxHeight: h ? .infinity : nil)
        .contentShape(Rectangle())
        .onHover { inside in
            hover = inside
            if inside { (h ? NSCursor.resizeLeftRight : NSCursor.resizeUpDown).push() } else { NSCursor.pop() }
        }
        .gesture(
            DragGesture(minimumDistance: 1, coordinateSpace: .global)
                .onChanged { v in
                    let s = start ?? ratio
                    if start == nil { start = ratio }
                    let d = h ? v.translation.width : v.translation.height
                    let minS = h ? PaneSize.minW : PaneSize.minH
                    let lo = min(0.5, minS / max(1, total)), hi = 1 - lo
                    model.resizePane(splitID, ratio: min(hi, max(lo, s + d / max(1, total))), save: false)
                }
                .onEnded { _ in start = nil; model.savePanes() }
        )
        .help(h ? "끌어서 좌우 크기 바꾸기" : "끌어서 위아래 크기 바꾸기")
    }
}

/// 칸 하나: 머리줄과 고른 탭의 내용. 빈 칸이면 열 것을 고르는 목록.
struct PaneGroupView: View {
    let model: ZoomModel
    let metrics: WindowMetrics
    let group: PaneGroup
    let now: Date
    let top: Bool
    let trailing: Bool
    let leading: Bool

    var body: some View {
        GeometryReader { geo in
            VStack(spacing: 0) {
                PaneHeader(model: model, metrics: metrics, group: group, size: geo.size, top: top, trailing: trailing, leading: leading)
                content(width: geo.size.width)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                    .clipped()
            }
        }
    }

    @ViewBuilder private func content(width: Double) -> some View {
        let narrow = width < 560
        switch group.current {
        case "info": SessionInfoPane(model: model)
        case "term": LiveTermPane(data: model.live.terminal, onPick: { model.pick($0, content: $1) })
        case "chat": LiveSideChatPane(data: model.live.side)
        case "browser": LiveBrowserPane(data: model.live.browser, onPick: { model.pick($0, content: $1) })
        case "files": LiveFilesPane(data: model.live.panes, narrow: narrow, stacked: width < 480, onPick: { model.pick($0, content: $1) })
        case "changes": LiveChangesPane(data: model.live.panes, narrow: narrow, stacked: width < 480, branch: model.branchName, onPick: { model.pick($0, content: $1) })
        case "bench":
            // 작업대가 움직이지 않을 때는 시각을 주지 않는다: 대화 칸만 움직이는 동안 작업대를 다시 그리지 않는다
            BenchPane(model: model, metrics: metrics, now: model.benchBusy ? now : .distantFuture)
                .onGeometryChange(for: CGRect.self) { $0.frame(in: .named("apisWin")) } action: { model.benchFrame = $0 }
                .onDisappear { model.benchFrame = nil }
        default:
            PaneOpenList(model: model, group: group, compact: false, done: {})
                .frame(maxWidth: 340)
                .padding(.top, 28)
                .frame(maxWidth: .infinity)
        }
    }
}

/// 칸의 머리줄: 탭들, +(골라 열기), 나누기, (오른쪽 위 칸이면) 오른쪽 칸 숨기기
struct PaneHeader: View {
    let model: ZoomModel
    let metrics: WindowMetrics
    let group: PaneGroup
    let size: CGSize
    let top: Bool
    let trailing: Bool
    let leading: Bool
    @State private var adding = false

    var body: some View {
        // 탭이 다 들어가지 않으면 고르지 않은 탭은 그림만 남긴다
        let compact = size.width < Double(group.tabs.count) * 118 + 110
        let canH = size.width >= PaneSize.minW * 2 + PaneSize.gap
        let canV = size.height - (top ? WindowMetrics.top : PaneSize.bar) >= PaneSize.minH * 2 + PaneSize.gap
        HStack(spacing: 2) {
            // 작업대 넓게(대화 줄 접음): 대화 칸 제목 줄의 사이드바 단추와 이름이 맨 위 왼쪽 칸의 머리줄 앞에 선다
            if top && leading && metrics.mini {
                TitleLead(model: model, metrics: metrics).fixedSize().padding(.trailing, 12)
            }
            HStack(spacing: 2) {
                ForEach(group.tabs, id: \.self) { kind in
                    PaneTab(model: model, kind: kind, on: group.current == kind, compact: compact && group.current != kind,
                            canH: canH, canV: canV,
                            select: { model.selectPane(kind, in: group.id) },
                            close: { model.closePane(kind) },
                            split: { axis in model.splitPane(group.id, axis: axis, moving: kind) })
                }
                BarButton(icon: "plus", on: adding, size: 15, glass: true) { adding.toggle() }
                    .padding(.leading, 2)
                    .help("열기")
                    .popover(isPresented: $adding, arrowEdge: .bottom) {
                        PaneOpenList(model: model, group: group, compact: true, done: { adding = false })
                            .frame(width: 300)
                            .padding(6)
                    }
            }
            .fixedSize(horizontal: true, vertical: false)
            .frame(minWidth: 0, maxWidth: .infinity, alignment: .leading)
            .clipped()

            // 나누기: 단추를 누르면 메뉴가 열린다(오른쪽으로·아래로·이 칸 닫기)
            Menu {
                Button { model.splitPane(group.id, axis: .h, moving: nil) } label: { Label("오른쪽으로 나누기", systemImage: "rectangle.split.2x1") }
                    .disabled(!canH)
                Button { model.splitPane(group.id, axis: .v, moving: nil) } label: { Label("아래로 나누기", systemImage: "rectangle.split.1x2") }
                    .disabled(!canV)
                if model.panes.groups.count > 1 {
                    Divider()
                    Button("이 칸 닫기") { model.closeGroup(group.id) }
                }
            } label: {
                Image(systemName: "rectangle.split.2x1").font(.system(size: 13, weight: .regular)).foregroundStyle(Tok.muted)
            }
            .menuStyle(.button)
            .buttonStyle(.borderless)
            .menuIndicator(.hidden)
            .frame(width: 28, height: 28)
            .help("칸 나누기")

            if top && trailing {
                BarButton(icon: "panel", on: true, glass: true) { model.rightShown = false }
                    .padding(.leading, 2)
                    .help("오른쪽 칸 숨기기")
            }
        }
        .padding(.leading, 10).padding(.trailing, top && trailing ? PaperShape.inset + 8 : 8)
        .padding(.top, top ? PaperShape.inset : 0)
        .frame(height: top ? WindowMetrics.top : PaneSize.bar)
        .overlay(alignment: .bottom) { Rectangle().fill(Tok.line).frame(height: 1) }
    }
}

/// 칸 머리줄의 탭: 그림과 이름, 고른 탭은 닫기(×)와 아래의 포인트 색 점. 오른쪽 클릭으로 나누기·닫기.
struct PaneTab: View {
    let model: ZoomModel
    let kind: String
    let on: Bool
    let compact: Bool
    let canH: Bool
    let canV: Bool
    let select: () -> Void
    let close: () -> Void
    let split: (PaneAxis) -> Void
    @State private var hover = false

    var body: some View {
        let t = PaneTab.label(model, kind)
        HStack(spacing: 0) {
            Button(action: select) {
                HStack(spacing: 7) {
                    SVGIcon(d: WinIcon.d(t.icon)).frame(width: 15, height: 15)
                    if !compact {
                        let natural = TextMeasure.width(t.name, size: t.mono ? 12.5 : 13, mono: t.mono) + 0.5
                        Text(t.name)
                            .font(t.mono ? .system(size: 12.5, design: .monospaced) : .system(size: 13))
                            .tracking(t.mono ? TextMeasure.monoTracking(12.5) : 0)
                            .lineLimit(1).truncationMode(.tail).frame(width: min(140, natural), alignment: .leading)
                    }
                }
                .padding(.leading, 9).padding(.trailing, on || hover ? 2 : 9)
                .frame(maxHeight: .infinity)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            if on || hover {
                Button(action: close) {
                    SVGIcon(d: WinIcon.d("x")).frame(width: 10, height: 10).foregroundStyle(Tok.dim)
                        .frame(width: 18, height: 18).contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .padding(.trailing, 5)
                .help("닫기")
            }
        }
        .foregroundStyle(on ? Tok.fg : Tok.muted)
        .frame(maxHeight: .infinity)
        .overlay(alignment: .bottom) {
            // 아래 칸의 유리(NSView)가 SwiftUI 위에 그려져 선 아래로 내려간 부분이 가려지므로 점은 선 바로 위에 둔다
            if on { Circle().fill(Tok.accent).frame(width: 8, height: 8).offset(y: -3) }
        }
        .onHover { hover = $0 }
        .contextMenu {
            Button("오른쪽으로 나누기") { split(.h) }.disabled(!canH)
            Button("아래로 나누기") { split(.v) }.disabled(!canV)
            Divider()
            Button("닫기", action: close)
        }
        .help(t.name)
    }

    /// 탭의 이름: 파일 탭은 연 파일의 이름, 브라우저는 페이지 제목, 터미널은 고른 셸의 이름. 주소·파일 이름은 고정폭.
    @MainActor static func label(_ model: ZoomModel, _ kind: String) -> (name: String, icon: String, mono: Bool) {
        let item = ZoomModel.paneItems.first { $0.kind == kind }
        switch kind {
        case "files":
            if let p = model.live.panes.filePath { return ((p as NSString).lastPathComponent, "code", true) }
        case "browser":
            if !model.live.browser.title.isEmpty { return (model.live.browser.title, "web", false) }
        case "term":
            if let name = model.live.terminal.terminals.first(where: { $0.id == model.live.terminal.current })?.name { return (name, "term", true) }
        default: break
        }
        return (item?.name ?? kind, item?.icon ?? "", false)
    }
}

/// 열 수 있는 것의 목록: + 단추의 풍선과 빈 칸이 함께 쓴다. 다른 칸에 열린 것은 고르면 이 칸으로 옮겨 온다.
struct PaneOpenList: View {
    let model: ZoomModel
    let group: PaneGroup
    let compact: Bool
    let done: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            if !compact {
                Text("이 칸에 열 것").font(.system(size: 13, weight: .semibold)).foregroundStyle(Tok.fg)
                    .padding(.horizontal, 10).padding(.bottom, 8)
            }
            ForEach(ZoomModel.paneItems, id: \.kind) { item in
                let here = group.tabs.contains(item.kind)
                let elsewhere = !here && model.panes.group(holding: item.kind) != nil
                Button {
                    if here { model.selectPane(item.kind, in: group.id) } else { model.openPane(item.kind, in: group.id) }
                    done()
                } label: {
                    PaneOpenRow(icon: item.icon, name: item.name, note: item.note, tag: here ? "열림" : elsewhere ? "옮겨 오기" : nil)
                }
                .buttonStyle(.plain)
            }
            Rectangle().fill(Tok.line).frame(height: 1).padding(.vertical, 4).padding(.horizontal, 10)
            Button {
                model.openPane("term", in: group.id)
                Task { do { try await model.live.terminal.add() } catch { model.liveError("터미널을 열지 못했다: " + error.localizedDescription) } }
                done()
            } label: {
                PaneOpenRow(icon: "plus", name: "새 터미널", note: "티켓 폴더에서 셸 하나 더", tag: nil)
            }
            .buttonStyle(.plain)
        }
    }
}

struct PaneOpenRow: View {
    let icon: String
    let name: String
    let note: String
    let tag: String?
    @State private var hover = false

    var body: some View {
        HStack(spacing: 11) {
            SVGIcon(d: WinIcon.d(icon)).frame(width: 15, height: 15).foregroundStyle(Tok.sub)
                .frame(width: 30, height: 30)
                .background(Tok.glassChip, in: RoundedRectangle(cornerRadius: 8))
            VStack(alignment: .leading, spacing: 1) {
                Text(name).font(.system(size: 13, weight: .medium)).foregroundStyle(Tok.fg)
                Text(note).font(.system(size: 11.5)).foregroundStyle(Tok.muted).lineLimit(1)
            }
            Spacer(minLength: 0)
            if let tag { Text(tag).font(.system(size: 11)).foregroundStyle(Tok.dim) }
        }
        .padding(.horizontal, 8).padding(.vertical, 5)
        .background(hover ? Tok.glassChip : ThemeColor(light: .clear, dark: .clear), in: RoundedRectangle(cornerRadius: 9))
        .contentShape(Rectangle())
        .onHover { hover = $0 }
    }
}
