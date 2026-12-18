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
            Rectangle().fill(hover || start != nil ? Tok.accent : Tok.chipLine)
                .frame(width: h ? (hover || start != nil ? 2 : 1) : nil, height: h ? nil : (hover || start != nil ? 2 : 1))
        }
        .frame(width: h ? PaneSize.gap : nil, height: h ? nil : PaneSize.gap)
        .frame(maxWidth: h ? nil : .infinity, maxHeight: h ? .infinity : nil)
        .contentShape(Rectangle())
        .onHover { hover = $0 }
        // 끄는 동안 띠를 벗어나도 커서가 그대로다
        .pointerStyle(h ? .columnResize : .rowResize)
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
                    // 칸을 누르면 그 칸이 고른 칸이 된다(+ 없이 여는 것과 세션 정보의 「열기」가 이 칸에 열린다)
                    .simultaneousGesture(TapGesture().onEnded { if model.focusedGroup != group.id { model.focusedGroup = group.id } })
                    .onGeometryChange(for: CGRect.self) { $0.frame(in: .named("apisWin")) } action: { model.paneBodyRects[group.id] = $0 }
            }
        }
    }

    @ViewBuilder private func content(width: Double) -> some View {
        switch group.current {
        case "info", "term", "chat", "browser", "files", "changes":
            PaneBody(model: model, kind: group.current ?? "", width: width)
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
    @State private var splitting = false

    var body: some View {
        // 탭이 다 들어가지 않으면 고르지 않은 탭은 그림만 남긴다: 탭마다 그림·이름·닫기의 폭과 뒤의 단추들(+, 나누기, 숨기기)을 더해 잰다
        let need = group.tabs.reduce(0.0) { sum, k in
            let t = PaneTab.label(model, k)
            return sum + min(140, TextMeasure.width(t.name, size: t.mono ? 12.5 : 13, mono: t.mono)) + 15 + 7 + 10 + 25 + 2
        } + 32 + 36 + (top && trailing ? 44 : 0) + 24
        let compact = size.width < need
        let active = model.panes.groups.count < 2 || model.focusedGroup == group.id
        let lone = model.panes.groups.count == 1 && group.tabs.count == 1
        let canH = size.width >= PaneSize.minW * 2 + PaneSize.gap
        let canV = size.height - (top ? WindowMetrics.top : PaneSize.bar) >= PaneSize.minH * 2 + PaneSize.gap
        HStack(spacing: 2) {
            // 작업대 넓게(대화 줄 접음): 대화 칸 제목 줄의 사이드바 단추와 이름이 맨 위 왼쪽 칸의 머리줄 앞에 선다
            if top && leading && metrics.mini {
                TitleLead(model: model, metrics: metrics).fixedSize().padding(.trailing, 12)
            }
            HStack(spacing: 2) {
                ForEach(group.tabs, id: \.self) { kind in
                    PaneTab(model: model, kind: kind, group: group.id, on: group.current == kind, compact: compact && group.current != kind,
                            active: active, closable: !lone, canH: canH, canV: canV,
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

            // 나누기: 풍선에 오른쪽으로·아래로·이 칸 닫기
            BarButton(icon: "splitr", on: splitting, size: 15, glass: true) { splitting.toggle() }
                .help("칸 나누기")
                .popover(isPresented: $splitting, arrowEdge: .bottom) {
                    VStack(alignment: .leading, spacing: 2) {
                        Button { splitting = false; model.splitPane(group.id, axis: .h, moving: nil) } label: {
                            PaneOpenRow(icon: "splitr", name: "오른쪽으로 나누기", note: canH ? "이 칸 옆에 빈 칸" : "칸이 좁아 나눌 수 없다", tag: nil)
                        }
                        .buttonStyle(.plain).disabled(!canH).opacity(canH ? 1 : 0.45)
                        Button { splitting = false; model.splitPane(group.id, axis: .v, moving: nil) } label: {
                            PaneOpenRow(icon: "splitd", name: "아래로 나누기", note: canV ? "이 칸 아래에 빈 칸" : "칸이 낮아 나눌 수 없다", tag: nil)
                        }
                        .buttonStyle(.plain).disabled(!canV).opacity(canV ? 1 : 0.45)
                        if model.panes.groups.count > 1 {
                            Rectangle().fill(Tok.line).frame(height: 1).padding(.vertical, 4).padding(.horizontal, 10)
                            Button { splitting = false; model.closeGroup(group.id) } label: {
                                PaneOpenRow(icon: "x", name: "이 칸 닫기", note: "탭도 함께 닫힌다", tag: nil)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .frame(width: 260)
                    .padding(6)
                }

            if top && trailing {
                // 오른쪽 칸 숨기기는 칸 단추들과 떨어뜨린다
                Rectangle().fill(Tok.line).frame(width: 1, height: 16).padding(.horizontal, 6)
                BarButton(icon: "panel", on: true, glass: true) { model.rightShown = false }
                    .help("오른쪽 칸 숨기기")
            }
        }
        .onAppear {
            // 확인용(`-shotadd YES`, `-shotsplit YES`): 맨 위 오른쪽 칸의 풍선을 열어 둔다
            guard top && trailing else { return }
            if UserDefaults.standard.bool(forKey: "shotadd") { adding = true }
            if UserDefaults.standard.bool(forKey: "shotsplit") { splitting = true }
        }
        .padding(.leading, 10).padding(.trailing, top && trailing ? PaperShape.inset + 8 : 8)
        .padding(.top, top ? PaperShape.inset : 0)
        .frame(height: top ? WindowMetrics.top : PaneSize.bar)
        .overlay(alignment: .bottom) { Rectangle().fill(Tok.line).frame(height: 1) }
        .onGeometryChange(for: CGRect.self) { $0.frame(in: .named("apisWin")) } action: { model.paneBarRects[group.id] = $0 }
    }
}

/// 칸 머리줄의 탭: 그림과 이름, 고른 탭은 알약 바탕과 닫기(×). 끌어 다른 칸이나 칸 가장자리에 놓는다. 오른쪽 클릭으로 나누기·닫기.
struct PaneTab: View {
    let model: ZoomModel
    let kind: String
    let group: UUID
    let on: Bool
    let compact: Bool
    /// 고른 칸인지(칸이 둘 이상일 때 고르지 않은 칸의 고른 탭은 테두리 알약)
    let active: Bool
    /// 오른쪽 칸 전체에 탭이 하나뿐이면 닫을 수 없다(빈 오른쪽 칸은 없다)
    let closable: Bool
    let canH: Bool
    let canV: Bool
    let select: () -> Void
    let close: () -> Void
    let split: (PaneAxis) -> Void
    @State private var hover = false
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        let t = PaneTab.label(model, kind)
        let dragging = model.paneDrag?.kind == kind
        let pill = Capsule(style: .continuous)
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
                .padding(.leading, 10).padding(.trailing, closable && (on || hover) ? 2 : 10)
                .frame(maxHeight: .infinity)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            if closable && (on || hover) {
                Button(action: close) {
                    SVGIcon(d: WinIcon.d("x")).frame(width: 10, height: 10).foregroundStyle(Tok.dim)
                        .frame(width: 18, height: 18).contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .padding(.trailing, 5)
                .help("닫기")
            }
        }
        .frame(height: 28)
        .foregroundStyle(on ? (active ? Tok.fg : Tok.sub) : Tok.muted)
        // 고른 탭: 고른 칸은 찬 알약(유리 위의 밝은 면과 옅은 테두리), 고르지 않은 칸은 테두리만. 고르지 않은 탭은 가리킬 때 옅은 알약
        .background {
            if on && active {
                pill.fill(Tok.glassOn).overlay(pill.strokeBorder(Tok.glassLine.color(scheme), lineWidth: 1))
                    .shadow(color: .black.opacity(scheme == .dark ? 0 : 0.06), radius: 1.5, y: 1)
            } else if on {
                // 고르지 않은 칸: 테두리만(유리 위에서 보이도록 글자색 계열로 한 단 진하게)
                pill.strokeBorder(Tok.dim.color(scheme).opacity(scheme == .dark ? 0.55 : 0.6), lineWidth: 1)
            } else if hover {
                pill.fill(Tok.glassChip)
            }
        }
        .opacity(dragging ? 0.35 : 1)
        .frame(maxHeight: .infinity)
        .onGeometryChange(for: CGRect.self) { $0.frame(in: .named("apisWin")) } action: { model.paneTabRects[kind] = $0 }
        .onHover { hover = $0 }
        // 끌어 옮기기: 5pt 넘게 움직이면 끌기가 된다(누르기만 하면 탭을 고른다)
        .highPriorityGesture(
            DragGesture(minimumDistance: 5, coordinateSpace: .named("apisWin"))
                .onChanged { v in
                    // 창 밖으로 나가면 놓을 때 새 창이 된다: 손끝을 따라 화면 위에 「새 창」 알약을 띄운다
                    let out = !CGRect(origin: .zero, size: model.winSize).contains(v.location) && PaneWindows.canDetach(model, kind)
                    if out { PaneWindows.shared.showGhost(model, kind, at: NSEvent.mouseLocation) } else { PaneWindows.shared.hideGhost() }
                    let drop = out ? nil : model.paneDrop(at: v.location, kind: kind)
                    model.paneDrag = PaneDragState(kind: kind, from: group, point: v.location, drop: drop, out: out)
                }
                .onEnded { v in
                    let out = !CGRect(origin: .zero, size: model.winSize).contains(v.location) && PaneWindows.canDetach(model, kind)
                    PaneWindows.shared.hideGhost()
                    let drop = out ? nil : model.paneDrop(at: v.location, kind: kind)
                    model.paneDrag = nil
                    if out { model.detachPane(kind, at: NSEvent.mouseLocation); return }
                    if let drop { withAnimation(.snappy(duration: 0.22)) { model.dropPane(kind, drop) } }
                }
        )
        .contextMenu {
            Button("오른쪽으로 나누기") { split(.h) }.disabled(!canH)
            Button("아래로 나누기") { split(.v) }.disabled(!canV)
            if PaneWindows.canDetach(model, kind) {
                Button("새 창으로 열기") {
                    let f = PaneWindows.shared.mainWindow?.frame ?? .zero
                    model.detachPane(kind, at: NSPoint(x: f.maxX - 200, y: f.maxY - 60))
                }
            }
            if closable {
                Divider()
                Button("닫기", action: close)
            }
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
                    .padding(.horizontal, 10).padding(.bottom, 6)
            }
            ForEach(ZoomModel.paneItems, id: \.kind) { item in
                let here = group.tabs.contains(item.kind)
                let windowed = model.detachedPanes.contains(item.kind)
                let elsewhere = !here && (windowed || model.panes.group(holding: item.kind) != nil)
                Button {
                    if here { model.selectPane(item.kind, in: group.id) } else { model.openPane(item.kind, in: group.id) }
                    done()
                } label: {
                    PaneOpenRow(icon: item.icon, name: item.name, note: item.note, tag: here ? "열림" : windowed ? "창에서 가져오기" : elsewhere ? "옮겨 오기" : nil)
                }
                .buttonStyle(.plain)
            }
            Rectangle().fill(Tok.line).frame(height: 1).padding(.vertical, 4).padding(.horizontal, 10)
            Button {
                // 터미널이 다른 칸에 열려 있으면 그 칸에 셸만 더한다(탭을 옮기지 않는다)
                if model.panes.group(holding: "term") != nil { model.openPane("term") } else { model.openPane("term", in: group.id) }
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
            if let tag {
                Text(tag).font(.system(size: 11)).foregroundStyle(Tok.muted)
                    .padding(.horizontal, 6).frame(height: 18)
                    .background(Tok.glassChip, in: RoundedRectangle(cornerRadius: 5))
            }
        }
        .padding(.horizontal, 10).padding(.vertical, 5)
        .background(hover ? Tok.glassChip : ThemeColor(light: .clear, dark: .clear), in: RoundedRectangle(cornerRadius: 9))
        .contentShape(Rectangle())
        .onHover { hover = $0 }
    }
}

/// 탭을 끄는 동안의 표시: 놓일 자리(칸 가장자리면 그쪽 반, 칸 가운데면 칸 전체, 탭 줄이면 넣을 자리의 세로 선)와 손끝을 따라오는 탭
struct PaneDropOverlay: View {
    let model: ZoomModel
    /// 오른쪽 칸의 창 좌표 원점(창 좌표로 기록한 칸 자리를 이 표시의 좌표로 옮긴다)
    let origin: CGPoint
    /// 오른쪽 칸의 폭(끄는 탭이 오른쪽 끝에서 잘리지 않게)
    let width: Double
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        let local = { (r: CGRect) in r.offsetBy(dx: -origin.x, dy: -origin.y) }
        ZStack(alignment: .topLeading) {
            Color.clear
            if let drag = model.paneDrag {
                if let drop = drag.drop { zone(drop, drag: drag, local: local) }
                // 끄는 탭은 손끝 오른쪽 아래. 칸 오른쪽 끝에 닿으면 손끝 왼쪽으로 넘겨 잘리지 않게 한다
                let t = PaneTab.label(model, drag.kind)
                let w = TextMeasure.width(t.name, size: 13, mono: false) + 15 + 7 + 24
                let x = drag.point.x - origin.x
                // 창 밖이면 화면 위의 알약(PaneWindows)이 손끝을 따라간다
                if !drag.out {
                    PaneGhost(model: model, kind: drag.kind)
                        .offset(x: x + 12 + w > width - 4 ? x - 12 - w : x + 12, y: drag.point.y - origin.y + 10)
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .allowsHitTesting(false)
    }

    @ViewBuilder private func zone(_ drop: PaneDrop, drag: PaneDragState, local: (CGRect) -> CGRect) -> some View {
        let shape = RoundedRectangle(cornerRadius: 10, style: .continuous)
        switch drop {
        case .edge(let gid, let edge):
            if let body = model.paneBodyRects[gid] {
                let r = local(Self.half(body.insetBy(dx: 6, dy: 6), edge))
                shape.fill(Tok.accent.color(scheme).opacity(scheme == .dark ? 0.22 : 0.16))
                    .overlay(shape.strokeBorder(Tok.accent.color(scheme).opacity(0.95), lineWidth: 2))
                    .frame(width: r.width, height: r.height).offset(x: r.minX, y: r.minY)
            }
        case .into(let gid, let index):
            if let bar = model.paneBarRects[gid], bar.contains(drag.point), let g = model.panes.group(gid) {
                // 탭 줄: 넣을 자리의 세로 선
                let x = index < g.tabs.count ? (model.paneTabRects[g.tabs[index]]?.minX ?? bar.minX) - 1
                    : (g.tabs.last.flatMap { model.paneTabRects[$0]?.maxX } ?? bar.minX + 8) + 1
                // 탭 알약과 같은 높이(28), 탭 줄 가운데(맨 위 칸은 위 여백만큼 내려간다)
                let r = local(CGRect(x: x - 1, y: bar.midY - 14 + (bar.height - PaneSize.bar) / 2, width: 2, height: 28))
                Capsule().fill(scheme == .dark ? Tok.accent.color(scheme) : Color(hex: 0x5a7396)).frame(width: r.width, height: r.height).offset(x: r.minX, y: r.minY)
            } else if let body = model.paneBodyRects[gid] {
                let r = local(body.insetBy(dx: 6, dy: 6))
                shape.fill(Tok.accent.color(scheme).opacity(scheme == .dark ? 0.16 : 0.14))
                    .overlay(shape.strokeBorder(Tok.accent.color(scheme).opacity(0.9), lineWidth: 2))
                    .frame(width: r.width, height: r.height).offset(x: r.minX, y: r.minY)
            }
        }
    }

    /// 칸 몸통에서 그 가장자리 쪽 반
    static func half(_ r: CGRect, _ e: PaneEdge) -> CGRect {
        switch e {
        case .left: CGRect(x: r.minX, y: r.minY, width: r.width / 2, height: r.height)
        case .right: CGRect(x: r.midX, y: r.minY, width: r.width / 2, height: r.height)
        case .top: CGRect(x: r.minX, y: r.minY, width: r.width, height: r.height / 2)
        case .bottom: CGRect(x: r.minX, y: r.midY, width: r.width, height: r.height / 2)
        }
    }
}

/// SwiftUI 내용을 별도의 NSView로 띄운다: 앞서 붙은 NSView(터미널, 웹뷰, 유리)보다 위에 그려진다. 누르기는 아래로 흘려보낸다
struct FloatingHost<Content: View>: NSViewRepresentable {
    let content: Content
    func makeNSView(context: Context) -> PassThroughHost<Content> {
        let v = PassThroughHost(rootView: content)
        v.sizingOptions = []
        // 창 제목 줄의 안전 영역만큼 내용이 내려가지 않게 한다(칸 자리는 창 좌표 그대로다)
        v.safeAreaRegions = []
        return v
    }
    func updateNSView(_ v: PassThroughHost<Content>, context: Context) { v.rootView = content }
}

final class PassThroughHost<Content: View>: NSHostingView<Content> {
    override func hitTest(_ point: NSPoint) -> NSView? { nil }
}

/// 칸 하나의 내용(작업대와 빈 칸 목록 밖의 것): 오른쪽 칸과 떼어 낸 창이 함께 쓴다
struct PaneBody: View {
    let model: ZoomModel
    let kind: String
    let width: Double

    var body: some View {
        let narrow = width < 560
        switch kind {
        case "info": SessionInfoPane(model: model)
        case "term": LiveTermPane(data: model.live.terminal, onPick: { model.pick($0, content: $1) })
        case "chat": LiveSideChatPane(data: model.live.side)
        case "browser": LiveBrowserPane(data: model.live.browser, onPick: { model.pick($0, content: $1) })
        case "files": LiveFilesPane(data: model.live.panes, narrow: narrow, stacked: width < 480, onPick: { model.pick($0, content: $1) })
        case "changes": LiveChangesPane(data: model.live.panes, narrow: narrow, stacked: width < 480, branch: model.branchName, onPick: { model.pick($0, content: $1) })
        default: EmptyView()
        }
    }
}
