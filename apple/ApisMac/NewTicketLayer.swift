import SwiftUI

/// 새 티켓 화면(앱의 첫 화면, ⌘N): 코딩 도구의 새 대화처럼 본문 가운데에서 마크가 받침을 내밀어 묻는다.
/// 받침 아래의 메뉴에서 일할 곳(아는 프로젝트, 다른 폴더)을 고른다. 시키면 만들어진 티켓의 대화로 들어간다.
/// 칸반은 사이드바의 「칸반으로 보기」(⌘0)와 대화에서의 축소로 들어가는 뷰 하나다(사용자 결정 2026-12-06).
struct NewTicketLayer: View {
    let model: ZoomModel
    let size: CGSize
    let now: Date

    /// 가운데 마크의 크기와, 판 위 경계 아래로 걸치는 깊이
    static let markSize = 96.0, overlap = 22.0
    static func dockWidth(_ size: CGSize) -> Double { min(680, size.width - 120) }
    /// 판의 위 끝: 본문 높이의 가운데. 위에 물음과 마크가 설 자리는 남긴다
    static func trayTop(_ size: CGSize) -> Double { max(WindowMetrics.top + 24 + 40 + 16 + markSize - overlap, WindowMetrics.top + (size.height - WindowMetrics.top) * 0.5) }
    /// 가운데 마크의 가운데(본문 좌표). 대화로 들어갈 때 날아가는 마크가 여기서 출발한다
    static func markCenter(_ size: CGSize) -> CGPoint { CGPoint(x: size.width / 2, y: trayTop(size) - markSize / 2 + overlap) }

    var body: some View {
        let t = now.timeIntervalSinceReferenceDate
        let dockW = Self.dockWidth(size)
        let state = model.boardDockShown
        let top = Self.trayTop(size)
        let mark = Self.markCenter(size)
        let sending = model.homeSending || model.homeFlight || state.reelAt != nil
        ZStack(alignment: .topLeading) {
            NewTicketTop(model: model)
            // 물음: 마크 위에 크게. 시키거나 커진 마크가 열리면 걷힌다
            Text(state.question)
                .font(.system(size: 30, weight: .semibold)).tracking(-0.6)
                .foregroundStyle(Tok.fg)
                .fixedSize()
                .opacity(sending || model.overlayOpen ? 0 : 1)
                .animation(.easeOut(duration: 0.18), value: sending || model.overlayOpen)
                .position(x: size.width / 2, y: mark.y - Self.markSize / 2 - 16 - 20)
            VStack(alignment: .leading, spacing: 8) {
                DockView(
                    state: state, width: dockW, now: t,
                    mark: { EmptyView() },
                    field: { BoardField(model: model) },
                    onSend: { model.boardGive() },
                    onMic: { model.toggleDictation(board: true) },
                    onUnattach: { model.unattach($0) },
                    onAttach: { model.chooseAttachments() },
                    listening: Dictation.shared.listening,
                    topLine: false,
                    picker: AnyView(ModelChip(model: model, mark: "new", compact: dockW < 520)),
                    bare: true
                )
                HStack(spacing: 14) {
                    ProjectMenu(model: model, live: model.live)
                        .opacity(sending ? 0 : 1)
                        .animation(.easeOut(duration: 0.18), value: sending)
                    Spacer(minLength: 0)
                }
                // DockView(bare: true)의 ModelChip 왼쪽 가장자리(innerPad + 8)와 맞춘다
                .padding(.leading, DockMetrics.innerPad + 8)
            }
            .frame(width: dockW)
            // 커진 마크가 열린 동안 받침은 뒤로 물러난다(흐림이 받침의 반만 덮어 경계가 어색하지 않게). 연 칩은 흐림 위에 따로 얹는다
            .opacity(model.overlayOpen ? 0.25 : 1).animation(.easeOut(duration: 0.2), value: model.overlayOpen)
            .offset(x: (size.width - dockW) / 2, y: top)
            // 캐릭터가 가운데: 마크가 판 위 경계에 걸터앉아 말을 기다린다.
            // 쓰기 시작하면 귀를 기울이고(listen) 글자마다 끄덕이며, 시키면 삼키고 일할 채비를 한다(prep). 대화로 들어갈 때는 날아가는 마크가 대신 선다
            Button {
                guard !model.overlayOpen, !sending else { return }
                model.overlayFrom = model.markRects["new"]
                model.overlayChip = nil
                model.overlayKey = nil
                model.overlayOpen = true
            } label: {
                CreatureView(mood: sending ? .prep : state.text.isEmpty ? .awake : .listen, seed: 11, gulps: model.boardAppHops, keys: model.keystrokes,
                             backCorner: Tok.card, listenBelow: true, calm: true)
                    .frame(width: Self.markSize, height: Self.markSize)
                    .contentShape(Circle())
            }
            .buttonStyle(PressStyle())
            .onGeometryChange(for: CGRect.self) { $0.frame(in: .named("apisWin")) } action: { model.markRects["new"] = $0 }
            .position(mark)
            .opacity(model.homeFlight || (model.overlayOpen && model.overlayFrom != nil && model.overlayFrom == model.markRects["new"]) ? 0 : 1)
            .help("모델과 설정")
            .accessibilityLabel("Apis: 모델 프로바이더, 모델, 생각 깊이, 속도, 권한, 프리셋")
            .accessibilityAddTraits(.isButton)
        }
        .frame(width: size.width, height: size.height, alignment: .topLeading)
        .background(Tok.panel)
    }
}

/// 새 티켓 화면에서 대화로 들어갈 때(확대 0→1) 가운데 마크가 줄며 대화의 마크 자리로 날아간다.
/// 진행은 확대 값 그대로다. 도착하면 대화의 마크(RailMark)가 그 자리를 잇는다.
struct HomeFlight: View {
    let model: ZoomModel
    let size: CGSize
    let sideW: Double
    let morph: Double

    var body: some View {
        let main = CGSize(width: size.width - sideW, height: size.height)
        let from = NewTicketLayer.markCenter(main)
        let m = model.metrics(size)
        let home = model.viewport(size) + 8 + ChatMetrics.mark / 2
        let y = m.columnTop + (model.markAway ? (model.markLastY ?? home) : home)
        let to = CGPoint(x: m.columnX - sideW + ChatMetrics.rail / 2, y: y)
        let e = min(1, max(0, morph))
        // 살짝 위로 떠올랐다가 내려앉는 호
        let lift = 46 * sin(Double.pi * e)
        let s = NewTicketLayer.markSize + (ChatMetrics.mark - NewTicketLayer.markSize) * e
        CreatureView(mood: model.railMood, seed: 11, hops: 0)
            .frame(width: s, height: s)
            .position(x: from.x + (to.x - from.x) * e, y: from.y + (to.y - from.y) * e - lift)
            .allowsHitTesting(false)
    }
}

/// 새 티켓 화면의 제목 줄: 사이드바 단추와 이름. 찾기·예약 작업·설정은 사이드바에 있다.
struct NewTicketTop: View {
    let model: ZoomModel
    var body: some View {
        HStack(spacing: 10) {
            if !model.sidebarShown { Lights().padding(.trailing, 6) }
            BarButton(icon: "sidebar", on: model.sidebarShown) { model.sidebarShown.toggle() }
            Text("새 티켓").font(.system(size: 14, weight: .semibold)).foregroundStyle(Tok.fg)
            Spacer(minLength: 0)
        }
        .padding(.leading, 14).padding(.trailing, 14)
        .padding(.top, PaperShape.inset)
        .frame(height: WindowMetrics.top)
    }
}

/// 일할 곳 메뉴: 지금 고른 곳(폴더 그림과 이름)을 보이고, 누르면 아는 프로젝트·다른 폴더를 고른다.
struct ProjectMenu: View {
    let model: ZoomModel
    let live: LiveLink
    @State private var over = false
    @Environment(\.colorScheme) private var scheme

    private func label(for path: String, in all: [String]) -> String {
        let name = URL(fileURLWithPath: path).lastPathComponent
        let duplicates = all.filter { URL(fileURLWithPath: $0).lastPathComponent == name }.count > 1
        guard duplicates else { return name }
        let parent = URL(fileURLWithPath: path).deletingLastPathComponent().lastPathComponent
        return parent.isEmpty ? name : "\(parent)/\(name)"
    }

    var body: some View {
        let chosen = model.targetProject
        let projects = Array(live.knownProjects.prefix(12))
        let pill = HStack(spacing: 6) {
            SVGIcon(d: WinIcon.d("folder")).frame(width: 13, height: 13)
            Text(chosen.map { label(for: $0, in: projects) } ?? "폴더 고르기")
                .font(chosen == nil ? .system(size: 12.5) : .mono(12)).lineLimit(1)
            if !projects.isEmpty {
                SVGIcon(d: "M7 10l5 5 5-5").frame(width: 11, height: 11).opacity(0.85)
            }
        }
        .foregroundStyle(over ? Tok.fg : Tok.sub)
        .padding(.horizontal, 8).frame(height: 26)
        .background(over ? Tok.fg.color(scheme).opacity(0.05) : .clear, in: RoundedRectangle(cornerRadius: 7))
        .contentShape(Rectangle())

        Group {
            if projects.isEmpty {
                Button { model.addProject(openNewTicket: false) } label: { pill }
                    .buttonStyle(.plain)
            } else {
                Menu {
                    ForEach(projects, id: \.self) { p in
                        Toggle(label(for: p, in: projects), isOn: Binding(get: { chosen == p }, set: { _ in live.choose(project: p) }))
                    }
                    Divider()
                    Button("다른 폴더…") { model.addProject(openNewTicket: false) }
                } label: { pill }
                .menuStyle(.button)
                .buttonStyle(.plain)
                .menuIndicator(.hidden)
            }
        }
        .fixedSize()
        .onHover { over = $0 }
        .help("새 티켓이 일할 곳")
    }
}
