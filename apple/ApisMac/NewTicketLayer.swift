import SwiftUI

/// 새 티켓 화면(앱의 첫 화면, ⌘N): 코딩 도구의 새 대화처럼 본문 가운데에서 마크가 받침을 내밀어 묻는다.
/// 받침 아래의 메뉴에서 일할 곳(홈 레포의 포인터로 찾기, 아는 프로젝트, 다른 폴더)을 고른다. 시키면 만들어진 티켓의 대화로 들어간다.
/// 칸반은 사이드바의 「칸반으로 보기」(⌘0)와 대화에서의 축소로 들어가는 뷰 하나다(사용자 결정 2026-12-06).
struct NewTicketLayer: View {
    let model: ZoomModel
    let size: CGSize
    let now: Date

    var body: some View {
        let t = now.timeIntervalSinceReferenceDate
        // 대화 기둥과 같은 폭(738)을 넘지 않는다
        let dockW = min(680, size.width - 120)
        let state = model.boardDockShown
        let reel = DockMotion.reel(state.reelAt, now: t)
        VStack(spacing: 0) {
            NewTicketTop(model: model)
            GeometryReader { proxy in
                VStack(spacing: 0) {
                    Spacer(minLength: 0)
                    // 캐릭터가 가운데: 마크가 크게 서서 말을 기다린다. 쓰기 시작하면 귀를 기울이고(listen), 글자마다 끄덕이며, 시키면 삼킨다
                    CreatureView(mood: state.text.isEmpty ? .awake : .listen, seed: 11, gulps: model.boardAppHops, keys: model.keystrokes)
                        .frame(width: 112, height: 112)
                        .padding(.bottom, 22)
                    Text(state.question)
                        .font(.system(size: 30, weight: .semibold)).tracking(-0.6)
                        .foregroundStyle(Tok.fg)
                        .opacity(reel.map { 1 - clamp01($0 / 0.14) } ?? 1)
                        .padding(.bottom, 30)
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
                            bare: true
                        )
                        HStack(spacing: 14) {
                            ProjectMenu(model: model, live: model.live)
                            if let s = model.live.seeking.last {
                                HStack(spacing: 7) {
                                    ProgressView().controlSize(.mini)
                                    Text("「\(s.name)」 할 레포를 찾는 중").lineLimit(1)
                                }
                                .font(.system(size: 12.5)).foregroundStyle(Tok.muted)
                                .transition(.opacity)
                            }
                            Spacer(minLength: 0)
                        }
                        .padding(.leading, 4)
                    }
                    .frame(width: dockW)
                    // 무게 중심을 가운데보다 조금 위에 둔다
                    Spacer(minLength: 0).frame(height: max(24, proxy.size.height * 0.16))
                    Spacer(minLength: 0)
                }
                .frame(width: proxy.size.width, height: proxy.size.height)
            }
        }
        .frame(width: size.width, height: size.height)
        .background(Tok.panel)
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
        .padding(.leading, 14).padding(.trailing, 12)
        .frame(height: 44)
    }
}

/// 일할 곳 메뉴: 지금 고른 곳(폴더 그림과 이름)을 보이고, 누르면 레포 자동으로 찾기·아는 프로젝트·다른 폴더를 고른다.
struct ProjectMenu: View {
    let model: ZoomModel
    let live: LiveLink
    @State private var over = false
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        let auto = LiveLink.homeRepo != nil
        let chosen = live.targetChosen || !auto ? live.targetProject : nil
        Menu {
            if auto {
                Toggle("레포 자동으로 찾기", isOn: Binding(get: { chosen == nil }, set: { _ in live.choose(project: nil) }))
                Divider()
            }
            ForEach(Array(live.knownProjects.prefix(12)), id: \.self) { p in
                Toggle(URL(fileURLWithPath: p).lastPathComponent, isOn: Binding(get: { chosen == p }, set: { _ in live.choose(project: p) }))
            }
            Divider()
            Button("다른 폴더…") { model.addProject() }
        } label: {
            HStack(spacing: 6) {
                SVGIcon(d: WinIcon.d(chosen == nil ? "find" : "folder")).frame(width: 13, height: 13)
                Text(chosen.map { URL(fileURLWithPath: $0).lastPathComponent } ?? "레포 자동으로 찾기")
                    .font(chosen == nil ? .system(size: 12.5) : .mono(12)).lineLimit(1)
                SVGIcon(d: "M7 10l5 5 5-5").frame(width: 11, height: 11).opacity(0.7)
            }
            .foregroundStyle(over ? Tok.fg : Tok.sub)
            .padding(.horizontal, 8).frame(height: 26)
            .background(over ? Tok.fg.color(scheme).opacity(0.05) : .clear, in: RoundedRectangle(cornerRadius: 7))
            .contentShape(Rectangle())
        }
        .menuStyle(.button)
        .buttonStyle(.plain)
        .menuIndicator(.hidden)
        .fixedSize()
        .onHover { over = $0 }
        .help("새 티켓이 일할 곳")
    }
}
