import SwiftUI

/// 새 티켓 화면(앱의 첫 화면, ⌘N): 코딩 도구의 새 대화처럼 본문 가운데에서 마크가 받침을 내밀어 묻는다.
/// 받침 위에서 일할 곳(홈 레포의 포인터로 찾기, 아는 프로젝트, 폴더 추가)을 고른다. 시키면 만들어진 티켓의 대화로 들어간다.
/// 칸반은 사이드바의 「칸반으로 보기」(⌘0)와 대화에서의 축소로 들어가는 뷰 하나다(사용자 결정 2026-12-06).
struct NewTicketLayer: View {
    let model: ZoomModel
    let size: CGSize
    let now: Date

    var body: some View {
        let t = now.timeIntervalSinceReferenceDate
        let dockW = min(760, size.width) - 36
        VStack(spacing: 0) {
            NewTicketTop(model: model)
            GeometryReader { proxy in
                VStack(spacing: 0) {
                    // 가운데보다 조금 위: 위 여백 2, 아래 여백 3의 비
                    Spacer(minLength: 0).frame(height: max(0, proxy.size.height - 260) * 0.4)
                    VStack(alignment: .leading, spacing: 10) {
                        ProjectChoice(model: model, live: model.live)
                            .padding(.leading, 18)
                        KanbanDock(model: model, now: t, width: dockW)
                            .padding(.horizontal, 18)
                        if let s = model.live.seeking.last {
                            HStack(spacing: 8) {
                                ProgressView().controlSize(.mini)
                                Text("「\(s.name)」 할 레포를 찾는 중").font(.system(size: 12.5)).foregroundStyle(Tok.muted).lineLimit(1)
                            }
                            .padding(.leading, 22)
                            .transition(.opacity)
                        }
                    }
                    .frame(width: dockW + 36)
                    .frame(maxWidth: .infinity)
                    Spacer(minLength: 0)
                }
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

/// 일할 곳 고르기: 홈 레포가 있으면 「레포 찾기」(포인터로 찾기), 아는 프로젝트 몇 개, 폴더 추가.
struct ProjectChoice: View {
    let model: ZoomModel
    let live: LiveLink
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        let auto = LiveLink.homeRepo != nil
        let chosen = live.targetChosen || !auto ? live.targetProject : nil
        HStack(spacing: 6) {
            if auto {
                chip(icon: "find", text: "레포 자동으로 찾기", mono: false, on: chosen == nil) { live.choose(project: nil) }
            }
            ForEach(Array(live.knownProjects.prefix(5)), id: \.self) { p in
                chip(icon: nil, text: URL(fileURLWithPath: p).lastPathComponent, mono: true, on: chosen == p) { live.choose(project: p) }
            }
            chip(icon: "plus", text: "폴더", mono: false, on: false) { model.addProject() }
        }
    }

    private func chip(icon: String?, text: String, mono: Bool, on: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 5) {
                if let icon { SVGIcon(d: WinIcon.d(icon)).frame(width: 12, height: 12) }
                Text(text).font(mono ? .mono(12) : .system(size: 12.5)).lineLimit(1)
            }
            .foregroundStyle(on ? Tok.fg : Tok.muted)
            .padding(.horizontal, 10).frame(height: 28)
            .background(on ? Tok.fg.color(scheme).opacity(0.06) : .clear, in: RoundedRectangle(cornerRadius: 8))
            .overlay(RoundedRectangle(cornerRadius: 8).strokeBorder(on ? Tok.line.color(scheme) : .clear, lineWidth: 1))
            .contentShape(Rectangle())
        }
        .buttonStyle(HoverRowStyle())
    }
}
