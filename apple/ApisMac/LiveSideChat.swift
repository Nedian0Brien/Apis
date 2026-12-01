import ApisProtocol
import ApisSync
import SwiftUI

/// 사이드 채팅: 본 작업의 대화를 넘겨받은 곁의 에이전트(배경 에이전트, 라벨 apisSide=<티켓>).
/// 본 작업은 그대로 일하고, 곁의 마크는 같은 폴더에서 묻고 답하고 고친다. 고친 것은 같은 폴더라 본 작업에 그대로 보인다.
@MainActor
@Observable
final class SideChatData {
    var ticketId = ""
    var draft = ""
    var sending = false
    var note: String?
    @ObservationIgnored let store: AgentStore
    @ObservationIgnored weak var model: ZoomModel?
    static let model = "claude-sonnet-5-5"

    init(store: AgentStore) { self.store = store }

    func use(ticket id: String) {
        guard id != ticketId else { return }
        ticketId = id
        draft = ""
        note = nil
        if let side = sideId { store.watchTimeline(side) }
    }

    /// 이 티켓의 곁의 에이전트
    var sideId: String? {
        store.agents.values
            .filter { $0.snapshot.labels?["apisSide"] == ticketId && $0.snapshot.archivedAt == nil }
            .max { $0.snapshot.createdAt < $1.snapshot.createdAt }?.id
    }

    var running: Bool {
        guard let id = sideId else { return sending }
        let st = store.agents[id]?.snapshot.status
        return sending || st == "running" || st == "initializing"
    }

    var turns: [Turn] {
        guard let id = sideId, let a = store.agents[id] else { return [] }
        return LiveLink.turns(from: store.timelines[id] ?? [], agent: a.snapshot, cwd: a.snapshot.cwd)
    }

    func send() {
        let text = draft.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty, !ticketId.isEmpty, !sending else { return }
        draft = ""
        sending = true
        let parent = ticketId
        Task {
            defer { sending = false }
            do {
                if let side = sideId {
                    try await store.send(side, text: text)
                } else {
                    guard let main = store.agents[parent]?.snapshot else { return }
                    let context = try? await store.forkContext(parent)
                    let id = try await store.create(
                        cwd: main.cwd, prompt: text, provider: main.provider,
                        model: main.provider == "claude" ? Self.model : nil,
                        title: "곁의 마크", labels: ["apis": "side", "apisSide": parent],
                        attachments: context.map { [$0] }, background: true
                    )
                    store.watchTimeline(id)
                }
            } catch {
                note = error.localizedDescription
            }
        }
    }

    /// 곁의 마크가 한 말을 본 작업의 받침에 옮긴다(다음 요청에 함께 간다).
    func hand(_ text: String) {
        guard let model else { return }
        let quote = "곁의 마크: " + LiveLink.firstLine(text, limit: 400)
        model.dock.text = model.dock.text.isEmpty ? quote : model.dock.text + "\n" + quote
        if !model.dock.trayShown { model.dockAsk(model.dock.working ? DockState.more : DockState.ask, soft: model.dock.working) }
        model.focusTick += 1
    }
}

struct LiveSideChatPane: View {
    @Bindable var data: SideChatData
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        VStack(spacing: 0) {
            PaneBar {
                HStack(spacing: 8) {
                    CreatureView(mood: data.running ? .work : .awake, seed: 3).frame(width: 20, height: 20)
                    Text("곁의 마크").font(.system(size: 13, weight: .semibold)).foregroundStyle(Tok.fg)
                }
                .fixedSize()
                PaneNote(text: "본 작업은 계속")
                Spacer(minLength: 0)
                ChipButton(text: "Sonnet 5.5")
            }
            ScrollViewReader { proxy in
                ScrollView {
                    VStack(alignment: .leading, spacing: 14) {
                        ForEach(data.turns) { turn in
                            if !turn.request.isEmpty { user(turn.request) }
                            ForEach(turn.steps) { step in
                                switch step {
                                case .say(_, let text): answer(text, last: step.id == turn.steps.last?.id && turn.done)
                                case .user(_, let text): user(text)
                                case .tool(let t): tool(t)
                                }
                            }
                        }
                        if data.running { CreatureView(mood: .work, seed: 3).frame(width: 18, height: 18).padding(.leading, 2) }
                        if let note = data.note { Text(note).font(.system(size: 12)).foregroundStyle(Tok.muted) }
                        Color.clear.frame(height: 1).id("end")
                    }
                    .padding(.vertical, 18).padding(.horizontal, 20)
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .defaultScrollAnchor(.bottom)
                .onChange(of: data.turns.count + (data.turns.last?.steps.count ?? 0)) { _, _ in proxy.scrollTo("end", anchor: .bottom) }
            }
            HStack(spacing: 8) {
                TextField("곁에서 물어보기", text: $data.draft, axis: .vertical)
                    .textFieldStyle(.plain)
                    .font(.system(size: 14.5)).foregroundStyle(Tok.fg)
                    .lineLimit(1...5)
                    .onSubmit { data.send() }
                Button { data.send() } label: { PaneButton(icon: "send") }
                    .buttonStyle(.plain)
                    .disabled(data.draft.trimmingCharacters(in: .whitespaces).isEmpty)
            }
            .padding(.leading, 14).padding(.trailing, 8).padding(.vertical, 8)
            .background(Tok.card, in: RoundedRectangle(cornerRadius: 14))
            .overlay(RoundedRectangle(cornerRadius: 14).strokeBorder(Tok.chipLine, lineWidth: 1))
            .padding(.horizontal, 16).padding(.bottom, 16)
        }
    }

    private func user(_ text: String) -> some View {
        HStack {
            Spacer(minLength: 40)
            Text(text).font(.system(size: 14.5)).foregroundStyle(Tok.fg).lineSpacing(14.5 * 0.6 - 4)
                .textSelection(.enabled)
                .padding(.horizontal, 14).padding(.vertical, 9)
                .background(Tok.bubble, in: UnevenRoundedRectangle(topLeadingRadius: 16, bottomLeadingRadius: 16, bottomTrailingRadius: 5, topTrailingRadius: 16))
        }
    }

    private func answer(_ text: String, last: Bool) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(text).font(.system(size: 14.5)).foregroundStyle(Tok.fg).lineSpacing(14.5 * 0.6 - 4)
                .textSelection(.enabled)
                .frame(maxWidth: .infinity, alignment: .leading)
            if last {
                Button { data.hand(text) } label: {
                    HStack(spacing: 5) {
                        SVGIcon(d: WinIcon.d("aim")).frame(width: 12, height: 12)
                        Text("본 작업에 전하기").font(.system(size: 12))
                    }
                    .foregroundStyle(Tok.muted).contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func tool(_ t: ToolStep) -> some View {
        HStack(spacing: 8) {
            Text(t.name).font(.system(size: 12.5, weight: .semibold)).foregroundStyle(t.kind == .edit ? Tok.kEdit : Tok.muted)
            Text(t.target).font(.mono(12)).monoTrack(12).foregroundStyle(Tok.fg).lineLimit(1)
                .padding(.horizontal, 7).padding(.vertical, 2).background(Tok.chip, in: RoundedRectangle(cornerRadius: 6))
            if let a = t.added, let r = t.removed {
                HStack(spacing: 0) { Text("+\(a)").foregroundStyle(Tok.plus); Text(" "); Text("−\(r)").foregroundStyle(Tok.minus) }.font(.mono(12)).monoTrack(12)
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 12).frame(height: 36)
        .background(Tok.card, in: RoundedRectangle(cornerRadius: 10))
        .overlay(RoundedRectangle(cornerRadius: 10).strokeBorder(Tok.chipLine, lineWidth: 1))
    }
}
