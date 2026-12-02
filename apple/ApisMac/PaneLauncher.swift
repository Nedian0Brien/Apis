import SwiftUI

/// 오른쪽 칸의 「+」(새 탭): 이 칸에서 열 수 있는 것을 고른다. 고르면 그 탭이 앞에 온다.
/// 터미널은 새 셸을 하나 더 열고, 파일은 이 Mac의 파일을 골라 연다.
struct PaneLauncher: View {
    let model: ZoomModel

    private struct Item: Identifiable { let id: String; let icon: String; let name: String; let note: String }
    private var items: [Item] {
        [Item(id: "bench", icon: "bench", name: "작업대", note: "마크와 함께 보는 캔버스"),
         Item(id: "changes", icon: "diff", name: "변경", note: "커밋하지 않은 변경과 커밋·푸시"),
         Item(id: "files", icon: "code", name: "파일", note: "티켓 폴더의 파일 나무"),
         Item(id: "term-new", icon: "term", name: "새 터미널", note: "티켓 폴더에서 셸 하나 더"),
         Item(id: "browser", icon: "web", name: "브라우저", note: "띄운 서버나 문서를 옆에"),
         Item(id: "chat", icon: "chat", name: "사이드 채팅", note: "이 대화를 아는 곁의 마크에게 묻기"),
         Item(id: "schedules", icon: "clock", name: "예약 작업", note: "정한 때마다 시킬 일")]
    }

    var body: some View {
        ScrollView {
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 200), spacing: 10)], alignment: .leading, spacing: 10) {
                ForEach(items) { item in
                    Button { open(item.id) } label: {
                        HStack(alignment: .top, spacing: 12) {
                            SVGIcon(d: WinIcon.d(item.icon)).frame(width: 16, height: 16).foregroundStyle(Tok.sub).padding(.top, 2)
                            VStack(alignment: .leading, spacing: 3) {
                                Text(item.name).font(.system(size: 14, weight: .medium)).foregroundStyle(Tok.fg)
                                Text(item.note).font(.system(size: 12)).foregroundStyle(Tok.muted).lineLimit(2)
                            }
                            Spacer(minLength: 0)
                        }
                        .padding(14).frame(maxWidth: .infinity, minHeight: 74, alignment: .topLeading)
                        .background(Tok.card, in: RoundedRectangle(cornerRadius: 10))
                        .overlay(RoundedRectangle(cornerRadius: 10).strokeBorder(Tok.chipLine, lineWidth: 1))
                        .contentShape(RoundedRectangle(cornerRadius: 10))
                    }
                    .buttonStyle(PressStyle())
                }
            }
            .padding(16)
        }
    }

    private func open(_ id: String) {
        switch id {
        case "term-new":
            model.rightTab = "term"
            Task { do { try await model.live.terminal.add() } catch { model.liveError("터미널을 열지 못했다: " + error.localizedDescription) } }
        case "schedules":
            model.schedulesOpen = true
            model.rightTab = "bench"
        default:
            model.rightTab = id
        }
    }
}
