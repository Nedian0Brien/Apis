import SwiftUI

/// iPhone의 판: Mac 칸반(`KanbanLayer`)을 폰 폭에 맞춘 것.
/// 열(상태)을 위에서 아래로 쌓고 카드는 Mac과 같은 모습(`KanbanCardFace`)을 쓴다. Mac의 프로젝트 줄은 카드의 작은 글(프로젝트 · 시각)로 옮긴다.
/// 끝난 티켓은 맨 아래에 접어 둔다. 새 티켓은 Mac처럼 판 아래의 받침(마크)에게 시켜 만든다.
struct PhoneBoard: View {
    @Bindable var model: PhoneModel
    let open: (String) -> Void
    @State private var doneShown = UserDefaults.standard.bool(forKey: "doneOpen")
    @State private var dock = PhoneBoardDock()

    static let order: [PhoneModel.Column] = [.ask, .new, .run, .idle]

    var body: some View {
        GeometryReader { geo in
            let width = PhoneChatColumn.width(geo.size.width)
            let rows = model.rows
            VStack(spacing: 0) {
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 0) {
                        if !model.connected { ConnectingLine().padding(.bottom, 12) }
                        ForEach(Self.order) { col in
                            let mine = rows.filter { $0.column == col }
                            if !mine.isEmpty {
                                header(col, count: mine.count).padding(.top, col == Self.order.first(where: { c in rows.contains { $0.column == c } }) ? 4 : 18)
                                ForEach(mine) { r in card(r, width: width).padding(.bottom, 8) }
                            }
                        }
                        let done = rows.filter { $0.column == .done }
                        if !done.isEmpty { doneSection(done, width: width).padding(.top, 18) }
                        if rows.isEmpty && model.connected { empty.frame(width: width) }
                    }
                    .frame(width: width)
                    .padding(.bottom, 16)
                    .frame(maxWidth: .infinity)
                }
                .defaultScrollAnchor(UserDefaults.standard.bool(forKey: "boardBottom") ? .bottom : .top)
                .swipeActionsContainer()
                .scrollIndicators(.hidden)
                // 판은 받침 앞에서 흐려진다(Mac 판의 아래 22pt)
                .mask(LinearGradient(stops: [.init(color: .black, location: 0), .init(color: .black, location: max(0, 1 - 22 / max(1, geo.size.height - 200))), .init(color: .clear, location: 1)], startPoint: .top, endPoint: .bottom))
                .task(id: rows.filter { $0.column != .done }.map(\.id)) { model.preview(rows.filter { $0.column != .done }.map(\.id)) }
                PhoneBoardDockView(dock: dock, model: model, width: width, open: open)
                    .frame(width: width, height: DockView<EmptyView, EmptyView>.height(dock.state(model), width: width) + 8, alignment: .topLeading)
            }
            .frame(width: geo.size.width)
        }
        .background(Tok.bg)
    }

    // MARK: 부분

    /// 열 머리: Mac 판의 머리 줄과 같은 색 점, 이름, 개수
    private func header(_ col: PhoneModel.Column, count: Int) -> some View {
        HStack(spacing: 7) {
            Circle().fill(Self.state(col).tint).frame(width: 7, height: 7)
            Text(col.title).foregroundStyle(Tok.sub)
            Text("\(count)").foregroundStyle(Tok.muted)
        }
        .font(.system(size: 13, weight: .medium))
        .padding(.horizontal, 4)
        .frame(height: 34, alignment: .center)
    }

    private func card(_ r: PhoneModel.Row, width: Double) -> some View {
        let t = Self.ticket(r)
        let m = KanbanCardFace.measure(t, width: width)
        return Button { open(r.id) } label: {
            KanbanCardFace(ticket: t, titleLines: m.titleLines, lineLines: m.lineLines, size: CGSize(width: width, height: m.height),
                           meta: r.project + " · " + r.when)
                .contentShape(RoundedRectangle(cornerRadius: 12))
        }
        .buttonStyle(CardPress())
        .accessibilityLabel(r.title + ", " + r.column.title)
        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
            if r.column == .new || r.column == .idle {
                Button { model.finish(r.id) } label: { Label("끝내기", systemImage: "checkmark") }.tint(Tok.plus.light)
            }
            if r.column == .run {
                Button(role: .destructive) { model.stop(r.id) } label: { Label("멈추기", systemImage: "stop.fill") }
            }
        }
        .contextMenu {
            Button { open(r.id) } label: { Label("대화 열기", systemImage: "bubble.left") }
            if r.column == .run { Button(role: .destructive) { model.stop(r.id) } label: { Label("멈추기", systemImage: "stop.fill") } }
            if r.column == .new || r.column == .idle { Button { model.finish(r.id) } label: { Label("끝내기", systemImage: "checkmark") } }
        }
    }

    /// 끝남: Mac 판의 끝남 열처럼 작은 마크와 이름 한 줄. 처음에는 접혀 있다
    private func doneSection(_ done: [PhoneModel.Row], width: Double) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Button { withAnimation(.easeOut(duration: 0.22)) { doneShown.toggle() } } label: {
                HStack(spacing: 7) {
                    Circle().fill(TicketRow.State.done.tint).frame(width: 7, height: 7)
                    Text("끝남").foregroundStyle(Tok.sub)
                    Text("\(done.count)").foregroundStyle(Tok.muted)
                    Image(systemName: "chevron.right").font(.system(size: 11, weight: .semibold)).foregroundStyle(Tok.dim)
                        .rotationEffect(.degrees(doneShown ? 90 : 0))
                    Spacer(minLength: 0)
                }
                .font(.system(size: 13, weight: .medium))
                .padding(.horizontal, 4)
                .frame(height: 34)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            if doneShown {
                ForEach(done) { r in
                    Button { open(r.id) } label: {
                        HStack(spacing: 8) {
                            SmallMark(tint: TicketRow.State.done.tint).frame(width: 16, height: 16).opacity(0.7)
                            Text(r.title).font(.system(size: 14)).foregroundStyle(Tok.muted).lineLimit(1)
                            Spacer(minLength: 8)
                            Text(r.when).font(.system(size: 12)).foregroundStyle(Tok.dim)
                        }
                        .padding(.horizontal, 6).frame(width: width, height: 40, alignment: .leading).contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var empty: some View {
        VStack(spacing: 8) {
            Text("아직 티켓이 없습니다").font(.system(size: 15, weight: .medium)).foregroundStyle(Tok.sub)
            Text("아래 받침에 시킬 일을 적으면 새 티켓이 생깁니다").font(.system(size: 13)).foregroundStyle(Tok.muted)
        }
        .padding(.top, 120)
    }

    static func state(_ c: PhoneModel.Column) -> TicketRow.State { [.ask, .new, .run, .idle, .done][c.rawValue] }

    static func ticket(_ r: PhoneModel.Row) -> TicketRow {
        TicketRow(name: r.title, state: state(r.column), project: r.project, when: r.when, line: r.line)
    }
}

/// 연결이 끊긴 동안 판 위에 서는 한 줄
struct ConnectingLine: View {
    var body: some View {
        HStack(spacing: 8) {
            ProgressView().controlSize(.small)
            Text("Mac에 붙는 중").font(.system(size: 13)).foregroundStyle(Tok.muted)
        }
        .padding(.horizontal, 4).frame(height: 34)
    }
}

/// 카드를 누르는 동안 살짝 눌린다
struct CardPress: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .opacity(configuration.isPressed ? 0.85 : 1)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}

// MARK: 판 아래 받침

/// 새 티켓 받침의 상태: 적은 글, 일할 프로젝트, 보내는 중
@MainActor @Observable
final class PhoneBoardDock {
    var text = ""
    var cwd: String?
    var sending = false
    var reelAt: Double?

    func state(_ model: PhoneModel) -> DockState {
        var d = DockState()
        d.question = DockState.ask
        d.text = text
        d.model = ""
        d.captionRest = ""
        d.reelAt = reelAt
        return d
    }

    func project(_ model: PhoneModel) -> String? { cwd ?? model.projects.first }
}

struct PhoneBoardDockView: View {
    @Bindable var dock: PhoneBoardDock
    let model: PhoneModel
    let width: Double
    let open: (String) -> Void

    var body: some View {
        TimelineView(.animation(paused: dock.reelAt == nil)) { tl in
            let state = dock.state(model)
            DockView(
                state: state, width: width, now: tl.date.timeIntervalSinceReferenceDate,
                mark: { CreatureView(mood: dock.text.isEmpty ? .awake : .listen, seed: 11) },
                field: { field(state) },
                onSend: send,
                topLine: false,
                picker: AnyView(projectMenu)
            )
        }
    }

    /// 받침 머리의 일할 곳: 누르면 프로젝트를 고른다
    private var projectMenu: some View {
        Menu {
            ForEach(model.projects, id: \.self) { p in
                Button { dock.cwd = p } label: {
                    if p == dock.project(model) { Label(URL(fileURLWithPath: p).lastPathComponent, systemImage: "checkmark") }
                    else { Text(URL(fileURLWithPath: p).lastPathComponent) }
                }
            }
        } label: {
            HStack(spacing: 4) {
                Text(dock.project(model).map { URL(fileURLWithPath: $0).lastPathComponent + "에서" } ?? "프로젝트 고르기")
                Image(systemName: "chevron.up.chevron.down").font(.system(size: 9, weight: .semibold))
            }
            .font(.system(size: 12.5)).foregroundStyle(Tok.muted)
        }
        .disabled(model.projects.isEmpty)
    }

    private func field(_ state: DockState) -> some View {
        let top = DockMetrics.textTop(state)
        return ZStack(alignment: .topLeading) {
            if state.text.isEmpty {
                Text("시킬 일을 적거나 말하세요").font(.system(size: 15.5)).foregroundStyle(Tok.dim)
                    .padding(.top, top + 2.2).padding(.leading, 14).allowsHitTesting(false)
            }
            TextEditor(text: $dock.text)
                .font(.system(size: 15.5))
                .scrollContentBackground(.hidden)
                .foregroundStyle(Tok.fg)
                .padding(.top, top - 6).padding(.horizontal, 9).padding(.bottom, DockMetrics.textBottom)
        }
    }

    private func send() {
        let text = dock.text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty, !dock.sending, let cwd = dock.project(model) else { return }
        dock.sending = true
        dock.reelAt = Date().timeIntervalSinceReferenceDate
        Task {
            let id = await model.create(cwd: cwd, prompt: text)
            dock.text = ""
            dock.reelAt = nil
            dock.sending = false
            if let id { open(id) }
        }
    }
}
