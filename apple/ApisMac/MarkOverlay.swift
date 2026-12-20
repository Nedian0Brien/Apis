import SwiftUI

/// 마크를 누르면: 큰 마크가 레일 마크 자리에서 커지며 나오고 뒤쪽만 흐려지며, 여섯 면이 역할을 하나씩 맡는다.
/// 기준: design `chat-input.html`의 .over, .haze, .stage, .big, .role, ROLES, heat, slider, toggle, options, place, aim.
/// 면에 포인터를 올리면 그 면이 빛나고 가운데 셀이 그쪽으로 다가가며, 고를 것이 면의 바깥쪽으로 펼쳐진다.
struct MarkRole: Identifiable {
    enum Kind { case list, slider, toggle, scroll }
    let face: Int
    let key: String
    let name: String
    let icon: String
    let pick: Bool
    var kind: Kind = .list
    var hint = ""
    let items: [(String, String)]
    var id: String { key }

    /// 여섯 면의 역할. face는 면의 번호(0 오른쪽 위에서 시계 방향).
    static let all: [MarkRole] = [
        MarkRole(face: 5, key: "model", name: "모델", icon: "cube", pick: true, items: [("Fable 5.2", ""), ("Opus 5.5", ""), ("Sonnet 5.5", ""), ("Haiku 5.5", "")]),
        MarkRole(face: 0, key: "effort", name: "생각 깊이", icon: "gauge", pick: true, kind: .slider, items: [("낮음", ""), ("보통", ""), ("높음", ""), ("아주 높음", ""), ("최대", "")]),
        MarkRole(face: 1, key: "speed", name: "속도", icon: "bolt", pick: true, kind: .toggle, items: [("표준", ""), ("빠름", "")]),
        MarkRole(face: 2, key: "perm", name: "권한", icon: "shield", pick: true, items: [("매번 묻기", ""), ("고칠 때 묻지 않음", ""), ("계획만", ""), ("묻지 않음", "")]),
        MarkRole(face: 3, key: "preset", name: "프리셋", icon: "sliders", pick: true, kind: .slider, items: [("빠름", ""), ("균형", ""), ("깊음", ""), ("자율", "")]),
        MarkRole(face: 4, key: "provider", name: "모델 프로바이더", icon: "terminal", pick: true, items: [("Claude Code", ""), ("Codex", ""), ("OpenCode", "")]),
    ]
    /// 데몬의 모델 목록을 아직 받지 못했을 때 보이는 모델
    static let models: [String: [String]] = ["Claude Code": ["Fable 5.2", "Opus 5.5", "Sonnet 5.5", "Haiku 5.5"], "Codex": ["기본 모델"], "OpenCode": ["기본 모델"]]

    static let icons: [String: String] = [
        "cube": "M12 3l8 4.5v9L12 21l-8-4.5v-9zM4 7.5l8 4.5 8-4.5M12 12v9",
        "gauge": "M4.5 17.5a8.5 8.5 0 1 1 15 0M12 14l3.8-5",
        "bolt": "M13 3L5.5 13.5H11L10 21l8.5-10.5H13z",
        "shield": "M12 3.5l7 2.5v5.5c0 4.2-2.9 7.4-7 9-4.1-1.6-7-4.8-7-9V6zM9 11.8l2.2 2.2 3.8-4",
        "sliders": "M4 7h10M18 7h2M14 5v4M4 17h4M12 17h8M8 15v4",
        "terminal": "M5 7.5l5 4.5l-5 4.5M12.5 17h7",
        "ok": "M5 12.5l4.5 4.5L19 7.5",
    ]

    /// 면의 바깥 방향(시안의 cx, cy)
    var out: CGSize { let a = (-60 + 60 * Double(face)) * Double.pi / 180; return CGSize(width: cos(a), height: sin(a)) }
}

struct MarkOverlay: View {
    let model: ZoomModel
    let size: CGSize
    /// 레일 마크의 가운데(창 좌표)
    let origin: CGPoint
    @State private var hot: Int?
    @State private var shown = false
    /// 각 역할(제목 + 펼쳐진 조작)의 실제 화면 영역(markOverlay 좌표). 펼쳐진 목록·슬라이더 위에서 흔들리지 않게 우선 판정한다
    @State private var roleFrames: [Int: CGRect] = [:]
    /// 포인터 이동 감시자(AppKit 로컬 모니터: 0×0 프레임이나 자식 버튼에 가리지 않고 모든 mouseMoved를 받는다)
    @State private var moveMonitor: Any?
    /// 로컬 모니터가 항상 최신 기하 값과 호스트 창을 읽도록 참조 상자에 둔다
    @State private var hoverBox = HoverBox()

    private final class HoverBox {
        var center: CGPoint = .zero
        var k: Double = 1
        var reach: Double = 0
        weak var window: NSWindow?
    }

    /// 출발하는 마크의 크기(대화 받침의 레일 마크, 새 티켓 화면의 큰 마크)
    let startSize: Double
    /// 큰 마크가 덮지 않을 왼쪽(사이드바의 오른쪽 끝). 큰 마크와 둘레 글은 이보다 오른쪽에 선다
    let minX: Double
    /// 큰 마크를 출발 자리보다 위로 올리는 거리(새 티켓 화면: 아래 면이 컴포저에 얹히지 않게)
    let lift: Double
    /// 흐림이 닿는 오른쪽 끝(가운데 판의 오른쪽). 흐림은 가운데 판 안에만 깔리고 사이드바와 오른쪽 칸은 그대로 둔다
    let maxX: Double

    init(model: ZoomModel, size: CGSize, origin: CGPoint, startSize: Double = ChatMetrics.mark, minX: Double = 0, maxX: Double? = nil, lift: Double = 0) {
        self.model = model; self.size = size; self.origin = origin; self.startSize = startSize; self.minX = minX; self.maxX = maxX ?? size.width; self.lift = lift
        _hot = State(initialValue: model.overlayKey.flatMap { key in MarkRole.all.first { $0.key == key }?.face })
    }
    @Environment(\.colorScheme) private var scheme

    private let d = 220.0

    var body: some View {
        let k = min(1, (size.height - 24) / 580, (size.width - 24) / 594)
        let reach = d * 154 / 452 + 20
        // 큰 마크의 가운데는 레일 마크의 가운데다. 면 둘레의 글이 화면 밖으로 나갈 때만 비켜난다
        let side = (reach + 190) * k, up = (reach + 150) * k, down = (reach + 215) * k
        let cx = max(max(12, minX + 16) + side, min(size.width - 12 - side, origin.x))
        let cy = max(12 + up, min(size.height - 12 - down, origin.y - lift))
        let open = model.overlayOpen && shown

        let hazeW = max(1, maxX - minX)
        let panel = Tok.panel.color(scheme)
        ZStack(alignment: .topLeading) {
            // 바깥을 누르면 닫는다
            Color.black.opacity(0.001).onTapGesture { close() }

            // 흐림은 가운데 판 [minX, maxX] 안에서만 깔린다.
            // 1040×1040 scaled .ultraThinMaterial + 4000pt 이중 마스크는 매 프레임 대용량 오프스크린 버퍼를 다시 계산해 열릴 때 버벅인다.
            RadialGradient(
                stops: [
                    .init(color: panel, location: 0),
                    .init(color: panel.opacity(0.96), location: 0.48),
                    .init(color: panel.opacity(scheme == .dark ? 0.65 : 0.68), location: 0.78),
                    .init(color: panel.opacity(0), location: 1),
                ],
                center: UnitPoint(x: (cx - minX) / hazeW, y: cy / max(1, size.height)),
                startRadius: 0,
                endRadius: 520 * k
            )
            .frame(width: hazeW, height: size.height)
            .position(x: minX + hazeW / 2, y: size.height / 2)
            .opacity(open ? 1 : 0)
            .animation(open ? .timingCurve(0.22, 1, 0.36, 1, duration: 0.34) : .timingCurve(0.4, 0, 0.6, 1, duration: 0.22), value: open)
            .allowsHitTesting(false)

            ZStack {
                // 큰 마크: 레일 마크의 자리와 크기에서 출발한다
                bigMark
                    .frame(width: d, height: d)
                    .scaleEffect(open ? 1 : startSize / d / k)
                    .offset(x: open ? 0 : (origin.x - cx) / k, y: open ? 0 : (origin.y - cy) / k)
                    .animation(open ? .timingCurve(0.22, 1, 0.36, 1, duration: 0.46) : .timingCurve(0.4, 0, 0.6, 1, duration: 0.3), value: open)

                ForEach(Array(MarkRole.all.enumerated()), id: \.element.id) { order, role in
                    roleView(role, order: order, open: open)
                        .offset(x: reach * role.out.width, y: reach * role.out.height)
                }
            }
            .frame(width: 0, height: 0)
            .scaleEffect(k)
            .position(x: cx, y: cy)
        }
        .frame(width: size.width, height: size.height)
        .coordinateSpace(name: "markOverlay")
        .onAppear {
            shown = false
            hoverBox.center = CGPoint(x: cx, y: cy)
            hoverBox.k = k
            hoverBox.reach = reach
            hoverBox.window = PaneWindows.shared.mainWindow
            installMonitor()
            DispatchQueue.main.async { shown = true }
        }
        .onChange(of: CGPoint(x: cx, y: cy)) { _, pt in hoverBox.center = pt }
        .onChange(of: k) { _, v in hoverBox.k = v }
        .onChange(of: reach) { _, v in hoverBox.reach = v }
        .onDisappear { removeMonitor() }
        .onExitCommand { close() }
        .onChange(of: model.overlayCloseTick) { close() }
    }

    private func installMonitor() {
        removeMonitor()
        let box = hoverBox
        moveMonitor = NSEvent.addLocalMonitorForEvents(matching: .mouseMoved) { event in
            MainActor.assumeIsolated {
                guard shown, model.overlayOpen, let win = event.window, let content = win.contentView else { return }
                if let host = box.window ?? PaneWindows.shared.mainWindow, win !== host { return }
                let h = content.bounds.height
                let p = CGPoint(x: event.locationInWindow.x, y: h - event.locationInWindow.y)
                updateHover(at: p, center: box.center, k: box.k, reach: box.reach)
            }
            return event
        }
    }

    private func removeMonitor() {
        if let moveMonitor { NSEvent.removeMonitor(moveMonitor) }
        moveMonitor = nil
    }

    /// 포인터 위치로 활성 면을 고른다. 펼쳐진 조작 위를 지나갈 때는 그 면을 유지해 흔들림을 막는다.
    private func updateHover(at p: CGPoint, center: CGPoint, k: Double, reach: Double) {
        if let h = hot, let r = roleFrames[h], r.insetBy(dx: -12, dy: -10).contains(p) { return }
        if let hit = MarkRole.all.first(where: { roleFrames[$0.face]?.insetBy(dx: -6, dy: -6).contains(p) == true }) {
            if hot != hit.face { hot = hit.face }
            return
        }
        let dx = p.x - center.x, dy = p.y - center.y
        let dist = hypot(dx, dy)
        // 가운데 육각형(닫기)은 비워 두고, 면과 둘레 글 영역에서 각도로 면(0~5)을 고른다
        guard dist > 36 * k, dist < (reach + 200) * k else { return }
        let deg = atan2(dy, dx) * 180 / .pi
        let shifted = (deg + 90).truncatingRemainder(dividingBy: 360)
        let norm = shifted < 0 ? shifted + 360 : shifted
        let face = Int(norm / 60) % 6
        if hot != face { hot = face }
    }

    private func close() {
        guard shown else { return }
        removeMonitor()
        hot = nil
        shown = false
        roleFrames = [:]
        model.overlayKey = nil
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { model.overlayOpen = false; model.overlayFrom = nil; model.overlayChip = nil }
    }

    // MARK: 큰 마크와 면

    private var bigMark: some View {
        ZStack {
            CreatureView(mood: .awake, seed: 11, back: ThemeColor(light: .clear, dark: .clear), hotFace: hot,
                         gaze: hot.map { h in let o = MarkRole.all.first { $0.face == h }!.out; return CGSize(width: o.width * 28, height: o.height * 28) },
                         pad: 0.15)
            // 면을 누르는 자리(면의 사각형)와 가운데(닫기)
            Canvas { _, _ in }.allowsHitTesting(false)
            ForEach(MarkRole.all) { role in
                FaceShape(face: role.face)
                    .fill(Color.black.opacity(0.001))
                    .onTapGesture { hot = role.face }
                    .accessibilityLabel(role.name).accessibilityAddTraits(.isButton)
            }
            FaceShape(face: -1).fill(Color.black.opacity(0.001)).onTapGesture { close() }
                .accessibilityLabel("닫기").accessibilityAddTraits(.isButton)
        }
    }

    // MARK: 역할

    @ViewBuilder
    private func roleView(_ role: MarkRole, order: Int, open: Bool) -> some View {
        let isHot = hot == role.face
        let right = role.out.width > 0
        let upward = role.out.height < -0.5, downward = role.out.height > 0.5
        let anchor: Alignment = upward ? (right ? .bottomLeading : .bottomTrailing) : downward ? (right ? .topLeading : .topTrailing) : (right ? .leading : .trailing)
        VStack(alignment: right ? .leading : .trailing, spacing: 2) {
            if upward { body(role, hot: isHot, right: right); title(role, hot: isHot, right: right) }
            else { title(role, hot: isHot, right: right); body(role, hot: isHot, right: right) }
        }
        .fixedSize()
        .contentShape(Rectangle())
        .onGeometryChange(for: CGRect.self) { $0.frame(in: .named("markOverlay")) } action: { roleFrames[role.face] = $0 }
        .onTapGesture { if hot != role.face { hot = role.face } }
        .frame(width: 0, height: 0, alignment: anchor.opposite)
        .opacity(open ? (hot != nil && !isHot ? (scheme == .dark ? 0.48 : 0.36) : 1) : 0)
        .animation(open ? .easeOut(duration: 0.28).delay(0.2 + Double(order) * 0.034) : .easeOut(duration: 0.16), value: open)
        .animation(.easeOut(duration: 0.18), value: hot)
    }

    private func title(_ role: MarkRole, hot: Bool, right: Bool) -> some View {
        HStack(spacing: 6) {
            if right { roleIcon(role) }
            Text(role.name).font(.system(size: 12.5))
            if !right { roleIcon(role) }
        }
        .foregroundStyle(hot ? Tok.accentText : Tok.muted)
        .frame(height: 18)
        .padding(.horizontal, 10)
    }

    private func roleIcon(_ role: MarkRole) -> some View {
        SVGIcon(d: MarkRole.icons[role.icon] ?? "").frame(width: 13, height: 13)
    }

    @ViewBuilder
    private func body(_ role: MarkRole, hot: Bool, right: Bool) -> some View {
        if !hot {
            HStack(spacing: 8) {
                if role.key == "preset" {
                    let cur = model.activePreset
                    Pips(names: model.availablePresets.map(\.name), value: cur)
                    Text(cur).foregroundStyle(cur == "자율" ? AnyShapeStyle(Tok.minus) : AnyShapeStyle(Tok.fg))
                } else {
                    Text(role.pick ? (model.shown(role.key).isEmpty ? "없음" : model.shown(role.key)) : role.hint)
                    if role.key == "effort" { Pips(names: model.options("effort").map(\.label), value: model.shown("effort")) }
                }
            }
            .font(.system(size: 16.5, weight: .semibold)).tracking(-0.165)
            .foregroundStyle(Tok.fg)
            .frame(height: 26).padding(.horizontal, 10).padding(.vertical, 1)
            .contentShape(Rectangle())
            .onTapGesture { self.hot = role.face }
        } else {
            switch role.kind {
            case .slider:
                if role.key == "preset" { PresetSlider(model: model, role: role, right: right) }
                else { EffortSlider(model: model, role: role) }
            case .toggle: SpeedToggle(model: model, role: role)
            default: OptionList(model: model, role: role, right: right, close: close)
            }
        }
    }
}

private extension Alignment {
    /// 역할 글을 면 바깥쪽 점에 거는 자리: 위로 가는 면은 아래쪽을, 왼쪽 면은 오른쪽을 그 점에 둔다.
    var opposite: Alignment {
        switch self {
        case .bottomLeading: .bottomLeading
        case .bottomTrailing: .bottomTrailing
        case .topLeading: .topLeading
        case .topTrailing: .topTrailing
        case .leading: .leading
        default: .trailing
        }
    }
}

/// 마크의 면 하나(-1이면 가운데 70 육각형): 452 상자(30~482)를 그 크기로 줄인다.
struct FaceShape: Shape {
    let face: Int
    func path(in rect: CGRect) -> Path {
        let k = min(rect.width, rect.height) / 452
        func map(_ p: CGPoint) -> CGPoint { CGPoint(x: rect.minX + (p.x - 30) * k, y: rect.minY + (p.y - 30) * k) }
        var p = Path()
        if face < 0 {
            p.addLines((0..<6).map { map(MarkRenderer.vertex(70, $0)) })
        } else {
            let j = (face + 1) % 6
            p.addLines([MarkRenderer.vertex(178, face), MarkRenderer.vertex(178, j), MarkRenderer.vertex(104, j), MarkRenderer.vertex(104, face)].map(map))
        }
        p.closeSubpath()
        return p
    }
}

/// 생각 깊이의 단계(막대 다섯, 높이 5부터 2씩)
struct Pips: View {
    let names: [String]
    let value: String
    var body: some View {
        let level = names.firstIndex { $0 == value } ?? -1
        HStack(alignment: .bottom, spacing: 2) {
            ForEach(names.indices, id: \.self) { i in
                RoundedRectangle(cornerRadius: 1.5)
                    .fill(i <= level ? AnyShapeStyle(.foreground) : AnyShapeStyle(Tok.bracket.opacity(0.45)))
                    .frame(width: 3, height: 5 + Double(i) * 2)
            }
        }
    }
}

/// 고를 것의 목록(모델, 권한, 프로바이더는 하나를 골라 둔다, 명령은 고르면 채우는 자리에 들어간다). 들어올 때 면의 바깥쪽에서 26ms씩 차례로.
struct OptionList: View {
    let model: ZoomModel
    let role: MarkRole
    let right: Bool
    let close: () -> Void
    @State private var appeared = false

    var body: some View {
        let items: [(String, String)] = role.pick ? model.options(role.key).map { ($0.label, "") } : role.items
        let list = VStack(alignment: right ? .leading : .trailing, spacing: 1) {
            ForEach(Array(items.enumerated()), id: \.offset) { j, item in
                let on = role.pick && model.shown(role.key) == item.0
                Button {
                    if role.pick { model.choose(role.key, item.0) }
                } label: {
                    HStack(alignment: .firstTextBaseline, spacing: 9) {
                        if !right && role.pick { tick(on) }
                        Text(item.0).font(.system(size: 15.5, weight: on ? .semibold : .regular))
                        if !item.1.isEmpty { Text(item.1).font(.system(size: 12.5)).foregroundStyle(Tok.muted) }
                        if right && role.pick { tick(on) }
                    }
                    .foregroundStyle(on ? Tok.fg : Tok.sub)
                    .padding(.horizontal, 10).padding(.vertical, 3)
                    .frame(height: 30)
                    .contentShape(RoundedRectangle(cornerRadius: 9))
                }
                .buttonStyle(HoverRowStyle())
                .opacity(appeared ? 1 : 0)
                .offset(x: appeared ? 0 : -10 * role.out.width, y: appeared ? 0 : -10 * role.out.height)
                .animation(.timingCurve(0.22, 1, 0.36, 1, duration: 0.26).delay(Double(min(j, 6)) * 0.026), value: appeared)
            }
        }
        Group {
            if items.isEmpty {
                Text("없음")
                    .font(.system(size: 13.5))
                    .foregroundStyle(Tok.muted)
                    .padding(.horizontal, 10)
                    .frame(height: 28)
            } else if role.kind == .scroll {
                // 길어질 수 있는 목록은 정해진 높이 안에서 스크롤된다(가운데 높이의 면은 128, 아래쪽 끝이 풀린다)
                ScrollView(.vertical) { list.padding(.bottom, 14) }
                    .frame(height: abs(role.out.height) < 0.5 ? 128 : 176)
                    .mask(LinearGradient(stops: [.init(color: .black, location: 0), .init(color: .black, location: 0.86), .init(color: .clear, location: 1)], startPoint: .top, endPoint: .bottom))
            } else { list }
        }
        .onAppear { appeared = true }
    }

    private func tick(_ on: Bool) -> some View {
        SVGIcon(d: MarkRole.icons["ok"]!).frame(width: 14, height: 14).foregroundStyle(Tok.accentText).opacity(on ? 1 : 0)
    }
}

/// 목록 한 줄: 포인터를 올리면 옅은 바탕.
struct HoverRowStyle: ButtonStyle {
    @State private var over = false
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .background(Tok.hover.opacity(over ? 1 : 0), in: RoundedRectangle(cornerRadius: 9))
            .onHover { over = $0 }
    }
}

/// 생각 깊이: 슬라이더(184 폭, 막대 4, 손잡이 16). 위에 지금 값과 단계, 아래에 양 끝 이름.
struct EffortSlider: View {
    let model: ZoomModel
    let role: MarkRole

    var body: some View {
        let options = model.options("effort").map(\.label)
        let names = options.isEmpty ? ["없음"] : options
        let index = names.firstIndex(of: model.shown("effort")) ?? 0
        VStack(alignment: .leading, spacing: 5) {
            HStack(spacing: 8) {
                Text(names[index]).font(.system(size: 16.5, weight: .semibold)).tracking(-0.165)
                Pips(names: names, value: names[index])
            }
            .frame(height: 26)
            GeometryReader { geo in
                let w = geo.size.width, fill = names.count > 1 ? Double(index) / Double(names.count - 1) : 0
                ZStack(alignment: .leading) {
                    Capsule().fill(Tok.fg.opacity(0.18)).frame(height: 4)
                    Capsule().fill(Tok.accent).frame(width: w * fill, height: 4)
                    Circle().fill(.white).overlay(Circle().strokeBorder(Tok.accent, lineWidth: 1.5)).frame(width: 16, height: 16)
                        .shadow(color: .black.opacity(0.28), radius: 1.5, y: 1)
                        .offset(x: (w - 16) * fill)
                }
                .frame(height: 20)
                .contentShape(Rectangle())
                .gesture(DragGesture(minimumDistance: 0).onChanged { v in
                    guard !options.isEmpty else { return }
                    let i = Int((clamp01(v.location.x / w) * Double(names.count - 1)).rounded())
                    if names[i] != model.shown("effort") { model.choose("effort", names[i]) }
                })
            }
            .frame(height: 20)
            HStack { Text(names.first!); Spacer(); Text(names.last!) }
                .font(.system(size: 12)).foregroundStyle(Tok.muted).frame(height: 16)
        }
        .frame(width: 184 - 20)
        .padding(.horizontal, 10).padding(.top, 2).padding(.bottom, 4)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(role.name).accessibilityValue(names[index])
        .accessibilityAdjustableAction { dir in
            let i = max(0, min(names.count - 1, index + (dir == .increment ? 1 : -1)))
            model.choose("effort", names[i])
        }
    }
}

/// 프리셋: 단일 슬라이더(빠름 · 균형 · 깊음 · 자율). 드래그 중에는 로컬 상태로만 미리 보여 주고 손을 뗄 때 한 번 적용한다.
struct PresetSlider: View {
    let model: ZoomModel
    let role: MarkRole
    let right: Bool
    @State private var dragPreset: String?

    private func stepIndex(x: Double, width: Double, count: Int) -> Int {
        guard width > 0, count > 1 else { return 0 }
        return Int((clamp01(x / width) * Double(count - 1)).rounded())
    }

    @ViewBuilder
    private func sliderTrack(names: [String], current: String, matched: Int?) -> some View {
        let isMatched = matched != nil
        let index = matched ?? 0
        let ratio = (isMatched && names.count > 1) ? Double(index) / Double(names.count - 1) : 0
        let isAuto = current == "자율"
        let activeColor: AnyShapeStyle = isAuto ? AnyShapeStyle(Tok.minus) : AnyShapeStyle(Tok.accent)
        GeometryReader { geo in
            let w = geo.size.width
            let fillW = isMatched ? w * ratio : 0
            let knobX = (w - 16) * ratio
            ZStack(alignment: .leading) {
                Capsule().fill(Tok.fg.opacity(0.18)).frame(height: 4)
                if isMatched {
                    Capsule().fill(activeColor).frame(width: fillW, height: 4)
                }
                HStack {
                    ForEach(names.indices, id: \.self) { i in
                        let dotStyle: AnyShapeStyle = (isMatched && i <= index) ? activeColor : AnyShapeStyle(Tok.fg.opacity(0.28))
                        Circle().fill(dotStyle).frame(width: 5, height: 5)
                        if i < names.count - 1 { Spacer(minLength: 0) }
                    }
                }
                .padding(.horizontal, 5.5)
                if isMatched {
                    Circle()
                        .fill(.white)
                        .overlay(Circle().strokeBorder(activeColor, lineWidth: 1.5))
                        .frame(width: 16, height: 16)
                        .shadow(color: .black.opacity(0.28), radius: 1.5, y: 1)
                        .offset(x: knobX)
                }
            }
            .frame(height: 20)
            .contentShape(Rectangle())
            .gesture(DragGesture(minimumDistance: 0)
                .onChanged { v in
                    let chosen = names[stepIndex(x: v.location.x, width: w, count: names.count)]
                    if dragPreset != chosen { dragPreset = chosen }
                }
                .onEnded { v in
                    let chosen = names[stepIndex(x: v.location.x, width: w, count: names.count)]
                    dragPreset = nil
                    model.applyPreset(chosen)
                })
        }
        .frame(height: 20)
    }

    var body: some View {
        let names = model.availablePresets.map(\.name)
        let current = dragPreset ?? model.activePreset
        let matched = names.firstIndex(of: current)
        VStack(alignment: right ? .leading : .trailing, spacing: 5) {
            HStack(spacing: 8) {
                if !right { Pips(names: names, value: current) }
                Text(current)
                    .font(.system(size: 16.5, weight: .semibold)).tracking(-0.165)
                    .foregroundStyle(current == "자율" ? AnyShapeStyle(Tok.minus) : AnyShapeStyle(Tok.fg))
                if right { Pips(names: names, value: current) }
            }
            .frame(height: 26)
            sliderTrack(names: names, current: current, matched: matched)
            if names.count > 1 {
                HStack { Text(names.first ?? ""); Spacer(); Text(names.last ?? "") }
                    .font(.system(size: 12)).foregroundStyle(Tok.muted).frame(height: 16)
            }
            Text(model.presetSummary(current))
                .font(.system(size: 11.5)).foregroundStyle(Tok.muted)
                .lineLimit(1).truncationMode(.tail)
                .frame(maxWidth: .infinity, alignment: right ? .leading : .trailing)
        }
        .frame(width: 204)
        .padding(.horizontal, 10).padding(.top, 2).padding(.bottom, 4)
        .onDisappear { dragPreset = nil }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(role.name).accessibilityValue(current)
        .accessibilityAdjustableAction { dir in
            let base = matched ?? 0
            let i = max(0, min(names.count - 1, base + (dir == .increment ? 1 : -1)))
            model.applyPreset(names[i])
        }
    }
}

/// 속도: 토글(36×20, 켜면 포인트 색, 손잡이가 16 움직인다).
struct SpeedToggle: View {
    let model: ZoomModel
    let role: MarkRole

    var body: some View {
        let off = role.items[0].0, on = role.items[1].0, fast = model.shown("speed") == on
        Button { model.choose("speed", fast ? off : on) } label: {
            HStack(spacing: 10) {
                ZStack(alignment: .leading) {
                    Capsule().fill(fast ? AnyShapeStyle(Tok.accent) : AnyShapeStyle(Tok.fg.opacity(0.2))).frame(width: 36, height: 20)
                    Circle().fill(.white).frame(width: 16, height: 16).shadow(color: .black.opacity(0.3), radius: 1, y: 1)
                        .offset(x: fast ? 18 : 2)
                        .animation(.timingCurve(0.34, 1.36, 0.64, 1, duration: 0.24), value: fast)
                }
                Text(fast ? on : off).font(.system(size: 16.5, weight: .semibold)).tracking(-0.165).foregroundStyle(Tok.fg)
            }
            .padding(.horizontal, 10).padding(.vertical, 3)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(role.name): \(on)")
        .accessibilityAddTraits(.isToggle)
    }
}
