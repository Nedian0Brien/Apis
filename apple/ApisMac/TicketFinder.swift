import ApisSync
import SwiftUI

/// 찾기(⌘K)의 한 줄: 지금 티켓, 보관한 티켓, 다른 도구에서 하던 세션
struct FinderItem: Identifiable, Equatable {
    enum Kind: Equatable { case ticket, archived, session(AgentStore.ImportableSession) }
    let id: String
    let title: String
    let place: String
    let when: String
    let kind: Kind
    var state: TicketRow.State = .idle
}

extension LiveLink {
    /// 이름·폴더에 찾는 말이 든 티켓(보관한 것 포함)
    func finderTickets(_ query: String) -> [FinderItem] {
        let q = query.trimmingCharacters(in: .whitespaces).lowercased()
        let rows = Dictionary((model?.ticketRows ?? []).map { ($0.name, $0.state) }, uniquingKeysWith: { a, _ in a })
        return store.agents.values
            .filter { $0.snapshot.internal != true && $0.snapshot.background != true }
            .sorted { $0.snapshot.updatedAt > $1.snapshot.updatedAt }
            .compactMap { a in
                let title = TimelineMapper.title(of: a, timeline: store.timelines[a.id])
                let place = a.project?.projectName ?? URL(fileURLWithPath: a.snapshot.cwd).lastPathComponent
                guard q.isEmpty || title.lowercased().contains(q) || place.lowercased().contains(q) || a.snapshot.cwd.lowercased().contains(q) else { return nil }
                let archived = a.snapshot.archivedAt != nil
                return FinderItem(id: a.id, title: title, place: place, when: TimelineMapper.when(a.snapshot.updatedAt),
                                  kind: archived ? .archived : .ticket, state: rows[title] ?? .idle)
            }
    }

    func finderPick(_ item: FinderItem) {
        guard let model else { return }
        model.finderOpen = false
        switch item.kind {
        case .ticket:
            model.select(ticket: item.id)
            model.snap(to: 1)
        case .archived:
            Task {
                do {
                    try await store.unarchive(item.id)
                    sync()
                    model.select(ticket: item.id)
                    model.snap(to: 1)
                } catch { model.liveError("되살리지 못했다: " + error.localizedDescription) }
            }
        case .session(let s):
            Task {
                do {
                    let id = try await store.importSession(s)
                    sync()
                    if !id.isEmpty { model.select(ticket: id); model.snap(to: 1) }
                } catch { model.liveError("가져오지 못했다: " + error.localizedDescription) }
            }
        }
    }
}

extension ZoomModel {
    func openFinder() {
        finderQuery = ""
        finderOpen = true
        finderSessions = []
        finderMatches = [:]
        finderSessionsError = nil
        finderSessionsLoading = true
        Task {
            // 데몬이 Claude Code·Codex의 세션 기록을 훑느라 몇 초 걸릴 수 있다. 실패하면 이유를 남긴다
            do {
                let list = try await live.store.recentSessions()
                finderSessions = list.map { s in
                    FinderItem(id: s.id, title: s.title, place: URL(fileURLWithPath: s.cwd).lastPathComponent + " · " + s.providerLabel,
                               when: TimelineMapper.when(s.lastActivityAt), kind: .session(s))
                }
            } catch {
                finderSessionsError = error.localizedDescription
            }
            finderSessionsLoading = false
        }
    }

    /// 찾는 말이 두 글자 이상이면 티켓들의 대화 내용을 데몬에서 찾는다(최근 티켓 60개까지, 쉬었다가)
    func searchConversations() {
        let q = finderQuery.trimmingCharacters(in: .whitespaces)
        finderSearchTask?.cancel()
        guard q.count >= 2 else { finderMatches = [:]; finderSearching = false; return }
        let ids = live.store.agents.values
            .filter { $0.snapshot.internal != true && $0.snapshot.background != true }
            .sorted { $0.snapshot.updatedAt > $1.snapshot.updatedAt }
            .prefix(60).map(\.id)
        finderSearching = true
        finderSearchTask = Task {
            try? await Task.sleep(for: .seconds(0.3))
            guard !Task.isCancelled else { return }
            var found: [String: Int] = [:]
            await withTaskGroup(of: (String, Int).self) { group in
                for id in ids {
                    group.addTask { [store = live.store] in
                        let hits = (try? await store.searchTimeline(id, query: q)) ?? []
                        return (id, hits.count)
                    }
                }
                for await (id, n) in group where n > 0 { found[id] = n }
            }
            guard !Task.isCancelled, finderQuery.trimmingCharacters(in: .whitespaces) == q else { return }
            finderMatches = found
            finderSearching = false
        }
    }

    /// 사이드바의 티켓 메뉴: 이름 바꾸기
    func renameTicket(named name: String) {
        guard let t = tickets.first(where: { $0.title == name }) else { return }
        guard let next = AppTools.ask("티켓 이름 바꾸기", "칸반과 사이드바에 보일 이름", placeholder: name, value: name, button: "바꾸기"), next != name else { return }
        Task {
            do { try await live.store.rename(t.id, to: next) } catch { liveError("이름을 바꾸지 못했다: " + error.localizedDescription) }
        }
    }

    func archiveTicket(named name: String) {
        guard let t = tickets.first(where: { $0.title == name }) else { return }
        live.archiveTicket(t.id)
    }

    /// 티켓을 아주 지운다(대화 기록까지). 되돌릴 수 없어 먼저 묻는다. 워크트리 폴더와 브랜치는 건드리지 않는다
    func deleteTicket(named name: String) {
        guard let t = tickets.first(where: { $0.title == name }) else { return }
        let c = AppTools.choose("「\(name)」을 지울까요?", "대화 기록까지 지워지고 되돌릴 수 없다. 레포의 파일과 브랜치는 그대로 남는다. 나중에 다시 볼 수 있게 두려면 보관한다.",
                                buttons: ["지우기", "보관", "취소"])
        if c == "보관" { live.archiveTicket(t.id); return }
        guard c == "지우기" else { return }
        let id = t.id
        if ticketID == id { newTicket() }
        Task {
            do { try await live.store.deleteTicket(id) } catch { liveError("지우지 못했다: " + error.localizedDescription) }
        }
    }
}

/// 찾기 창: 위에 찾는 말, 아래에 티켓 · 보관함 · 다른 도구의 세션. ↑↓로 고르고 Enter로 연다.
struct TicketFinder: View {
    @Bindable var model: ZoomModel
    let live: LiveLink
    @FocusState private var focused: Bool
    @State private var cursor = 0
    @Environment(\.colorScheme) private var scheme

    private var sections: [(String, [FinderItem])] {
        let all = live.finderTickets(model.finderQuery)
        let q = model.finderQuery.trimmingCharacters(in: .whitespaces).lowercased()
        let sessions = model.finderSessions.filter { q.isEmpty || $0.title.lowercased().contains(q) || $0.place.lowercased().contains(q) }
        let named = Set(all.map(\.id))
        let said = live.finderTickets("").filter { model.finderMatches[$0.id] != nil && !named.contains($0.id) }
            .map { item -> FinderItem in
                var i = item
                i = FinderItem(id: item.id, title: item.title, place: "대화 \(model.finderMatches[item.id] ?? 0)곳", when: item.when,
                               kind: item.kind, state: item.state)
                return i
            }
        return [("티켓", Array(all.filter { $0.kind == .ticket }.prefix(12))),
                ("대화에 든 티켓", Array(said.prefix(10))),
                ("보관함", Array(all.filter { $0.kind == .archived }.prefix(8))),
                ("다른 도구에서 하던 세션", Array(sessions.prefix(8)))].filter { !$0.1.isEmpty }
    }

    var body: some View {
        let groups = sections
        let flat = groups.flatMap(\.1)
        VStack(spacing: 0) {
            HStack(spacing: 10) {
                SVGIcon(d: WinIcon.d("find")).frame(width: 16, height: 16).foregroundStyle(Tok.muted)
                TextField("티켓, 폴더, 세션 찾기", text: $model.finderQuery)
                    .textFieldStyle(.plain).font(.system(size: 16)).foregroundStyle(Tok.fg)
                    .focused($focused)
                    .onSubmit { if cursor < flat.count { live.finderPick(flat[cursor]) } }
                    .onKeyPress(.downArrow) { cursor = min(flat.count - 1, cursor + 1); return .handled }
                    .onKeyPress(.upArrow) { cursor = max(0, cursor - 1); return .handled }
                    .onKeyPress(.escape) { model.finderOpen = false; return .handled }
            }
            .padding(.horizontal, 16).frame(height: 52)
            .overlay(alignment: .bottom) { Rectangle().fill(Tok.line).frame(height: 1) }
            ScrollView {
                VStack(alignment: .leading, spacing: 2) {
                    if flat.isEmpty, !model.finderSearching, !model.finderSessionsLoading {
                        Text(model.finderQuery.isEmpty ? "티켓이 없다" : "「\(model.finderQuery)」이(가) 든 티켓이 없다")
                            .font(.system(size: 13)).foregroundStyle(Tok.muted).padding(16)
                    }
                    ForEach(groups, id: \.0) { name, items in
                        Text(name).font(.system(size: 12, weight: .medium)).foregroundStyle(Tok.muted)
                            .padding(.horizontal, 16).padding(.top, 12).padding(.bottom, 4)
                        ForEach(items) { item in
                            let index = flat.firstIndex(of: item) ?? 0
                            row(item, on: index == cursor)
                                .onHover { if $0 { cursor = index } }
                                .onTapGesture { live.finderPick(item) }
                        }
                    }
                }
                .padding(.bottom, 10)
            }
            // 찾은 것만큼만 높아진다(많으면 420에서 굴린다)
            .frame(height: min(420, flat.isEmpty ? 50 : Double(flat.count) * 38 + Double(groups.count) * 34 + 12))
            status
        }
        .frame(width: 600)
        .background(Tok.panel, in: RoundedRectangle(cornerRadius: 14))
        .overlay(RoundedRectangle(cornerRadius: 14).strokeBorder(Tok.line, lineWidth: 1))
        .shadow(color: .black.opacity(scheme == .dark ? 0.45 : 0.14), radius: 24, y: 10)
        .onAppear { focused = true; cursor = 0 }
        .onChange(of: model.finderQuery) { _, _ in cursor = 0; model.searchConversations() }
    }

    /// 아래 줄: 불러오는 중인 것, 불러오지 못한 이유
    @ViewBuilder private var status: some View {
        let busy = [model.finderSessionsLoading ? "다른 도구의 세션" : nil, model.finderSearching ? "대화 내용" : nil].compactMap { $0 }
        if !busy.isEmpty || model.finderSessionsError != nil {
            HStack(spacing: 8) {
                if !busy.isEmpty {
                    ProgressView().controlSize(.mini)
                    Text(busy.joined(separator: ", ") + " 찾는 중").foregroundStyle(Tok.muted)
                }
                if let err = model.finderSessionsError {
                    Text("다른 도구의 세션을 불러오지 못했다: " + err).foregroundStyle(Tok.minus).lineLimit(1)
                }
                Spacer()
            }
            .font(.system(size: 12)).padding(.horizontal, 16).frame(height: 30)
            .overlay(alignment: .top) { Rectangle().fill(Tok.line).frame(height: 1) }
        }
    }

    private func row(_ item: FinderItem, on: Bool) -> some View {
        HStack(spacing: 10) {
            switch item.kind {
            case .ticket: SmallMark(tint: item.state.tint).frame(width: 16, height: 16)
            case .archived: SVGIcon(d: WinIcon.d("folder")).frame(width: 15, height: 15).foregroundStyle(Tok.dim)
            case .session: SVGIcon(d: WinIcon.d("term")).frame(width: 15, height: 15).foregroundStyle(Tok.dim)
            }
            Text(item.title).font(.system(size: 14)).foregroundStyle(item.kind == .ticket ? Tok.fg : Tok.sub).lineLimit(1)
            Spacer(minLength: 8)
            Text(item.place).font(.system(size: 12, design: .monospaced)).foregroundStyle(Tok.muted).lineLimit(1)
            Text(on ? action(item) : item.when).font(.system(size: 12)).foregroundStyle(on ? Tok.fg : Tok.dim)
                .frame(width: 64, alignment: .trailing)
        }
        .padding(.horizontal, 12).frame(height: 36)
        .background(on ? Tok.hover : ThemeColor(light: .clear, dark: .clear), in: RoundedRectangle(cornerRadius: 9))
        .padding(.horizontal, 6)
        .contentShape(Rectangle())
    }

    private func action(_ item: FinderItem) -> String {
        switch item.kind {
        case .ticket: "열기"
        case .archived: "되살리기"
        case .session: "가져오기"
        }
    }
}
