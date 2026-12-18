import SwiftUI
import ApisProtocol
import ApisSync

/// 오른쪽 칸의 「변경」과 「파일」이 데몬에서 받아 오는 것. 티켓(에이전트)의 작업 폴더를 본다.
@MainActor
@Observable
final class PaneData {
    struct DiffFile: Identifiable, Equatable {
        var id: String { path }
        let path: String
        let added: Int
        let removed: Int
        let isNew: Bool
        let isDeleted: Bool
        /// [표시(@, 공백, +, -), 전 번호, 후 번호, 글]
        let lines: [DiffRow]
    }
    struct DiffRow: Equatable { let mark: String; let old: String; let new: String; let text: String }
    struct Entry: Identifiable, Equatable { var id: String { path }; let name: String; let path: String; let dir: Bool }

    var cwd = ""
    var files: [DiffFile] = []
    var selected: String?
    var diffError: String?
    var loadingDiff = false
    var message = ""
    var busy: String?
    var note: String?
    var dirs: [String: [Entry]] = [:]
    var open: Set<String> = [""]
    var filePath: String?
    var fileText: String?
    var fileNote: String?
    /// 커밋에서 뺀 파일(변경 탭의 체크를 끈 것)
    var excluded: Set<String> = []
    var branches: [String] = []
    /// 이 Mac의 git으로 읽은 지금 브랜치(데몬의 작업 폴더 정보는 파일 감시로 늦게 바뀐다)
    var current: String?

    @ObservationIgnored let store: AgentStore
    init(store: AgentStore) { self.store = store }

    func use(cwd: String) {
        guard cwd != self.cwd else { return }
        self.cwd = cwd
        files = []; selected = nil; dirs = [:]; open = [""]; filePath = nil; fileText = nil
        note = nil; message = ""; excluded = []; branches = []; current = nil
    }

    // MARK: 변경

    func loadDiff() async {
        guard !cwd.isEmpty else { return }
        loadingDiff = true
        defer { loadingDiff = false }
        await readCurrent()
        let cwd = self.cwd
        do {
            let r = try await store.conn.request({ id in
                CheckoutDiffGetRequest(cwd: cwd, compare: CheckoutDiffGetRequestCompare(mode: "uncommitted"), requestId: id)
            }, as: CheckoutDiffGetResponse.self)
            diffError = r.payload.error?.message
            files = r.payload.files.map(Self.parseFile)
            if selected == nil || !files.contains(where: { $0.path == selected }) { selected = files.first?.path }
        } catch {
            diffError = error.localizedDescription
        }
    }

    static func parseFile(_ f: CheckoutDiffGetResponsePayloadFile) -> DiffFile {
        var rows: [DiffRow] = []
        for h in f.hunks {
            var o = Int(h.oldStart), n = Int(h.newStart)
            rows.append(DiffRow(mark: "@", old: "", new: "", text: "@@ -\(o),\(Int(h.oldCount)) +\(n),\(Int(h.newCount)) @@"))
            for l in h.lines {
                switch l.type {
                case "add": rows.append(DiffRow(mark: "+", old: "", new: String(n), text: l.content)); n += 1
                case "remove": rows.append(DiffRow(mark: "-", old: String(o), new: "", text: l.content)); o += 1
                case "header": continue
                default: rows.append(DiffRow(mark: " ", old: String(o), new: String(n), text: l.content)); o += 1; n += 1
                }
            }
        }
        return DiffFile(path: f.path, added: Int(f.additions), removed: Int(f.deletions), isNew: f.isNew, isDeleted: f.isDeleted, lines: rows)
    }

    func commit() async {
        let msg = message.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !msg.isEmpty, !cwd.isEmpty else { note = "커밋 메시지를 적으세요"; return }
        await run("커밋") { store, cwd in
            let r = try await store.conn.request({ id in CheckoutCommitRequest(cwd: cwd, message: msg, addAll: true, requestId: id) },
                                                 as: CheckoutCommitResponse.self, timeout: 120)
            return (r.payload.error?.message, nil)
        }
        if note?.contains("실패") != true { message = "" }
        await loadDiff()
    }

    func push() async {
        await run("푸시", Self.pushing)
    }

    func createPR() async {
        await run("푸시", Self.pushing)
        guard note?.contains("실패") != true else { return }
        await run("PR 만들기") { store, cwd in
            let r = try await store.conn.request({ id in CheckoutPrCreateRequest(cwd: cwd, requestId: id) },
                                                 as: CheckoutPrCreateResponse.self, timeout: 120)
            return (r.payload.error?.message, r.payload.url)
        }
    }

    private static let pushing: @Sendable (AgentStore, String) async throws -> (error: String?, url: String?) = { store, cwd in
        let r = try await store.conn.request({ id in CheckoutPushRequest(cwd: cwd, requestId: id) }, as: CheckoutPushResponse.self, timeout: 120)
        return (r.payload.error?.message, nil)
    }

    /// 커밋·푸시·PR: 결과(오류, 주소)를 알림 줄에 남긴다
    private func run(_ what: String, _ body: @escaping @Sendable (AgentStore, String) async throws -> (error: String?, url: String?)) async {
        busy = what
        note = nil
        defer { busy = nil }
        do {
            let result = try await body(store, cwd)
            if let err = result.error { note = "\(what) 실패: " + err }
            else if let url = result.url { note = "\(what): \(url)" }
            else { note = "\(what) 완료" }
        } catch {
            note = "\(what) 실패: " + error.localizedDescription
        }
    }

    // MARK: 파일

    func list(_ path: String) async {
        guard !cwd.isEmpty else { return }
        let cwd = self.cwd
        do {
            let r = try await store.conn.request({ id in FileExplorerRequest(cwd: cwd, path: path, mode: "list", requestId: id) },
                                                 as: FileExplorerResponse.self)
            let entries = (r.payload.directory?.entries ?? []).map { Entry(name: $0.name, path: $0.path, dir: $0.kind == "directory") }
            dirs[path] = entries.filter { !$0.name.hasPrefix(".") || $0.name == ".github" }
                .sorted { ($0.dir ? 0 : 1, $0.name.lowercased()) < ($1.dir ? 0 : 1, $1.name.lowercased()) }
        } catch {
            fileNote = error.localizedDescription
        }
    }

    func toggle(_ e: Entry) async {
        if e.dir {
            if open.contains(e.path) { open.remove(e.path) } else { open.insert(e.path); if dirs[e.path] == nil { await list(e.path) } }
            return
        }
        filePath = e.path
        fileText = nil
        fileNote = nil
        let cwd = self.cwd
        do {
            let r = try await store.conn.request({ id in FileExplorerRequest(cwd: cwd, path: e.path, mode: "file", requestId: id, maxBytes: 400_000) },
                                                 as: FileExplorerResponse.self)
            if let f = r.payload.file {
                if f.kind == "text" { fileText = f.content ?? "" } else { fileNote = "글이 아닌 파일" }
            } else {
                fileNote = r.payload.error ?? "열 수 없는 파일"
            }
        } catch {
            fileNote = error.localizedDescription
        }
    }

    /// 펼친 폴더를 따라 그릴 줄들
    var rows: [(entry: Entry, depth: Int)] {
        var out: [(Entry, Int)] = []
        func walk(_ path: String, _ depth: Int) {
            for e in dirs[path] ?? [] {
                out.append((e, depth))
                if e.dir, open.contains(e.path) { walk(e.path, depth + 1) }
            }
        }
        walk("", 0)
        return out
    }
}

// MARK: 화면

/// 변경: 바뀐 파일 목록, 고른 파일의 바뀐 덩어리, 아래에 커밋·PR.
struct LiveChangesPane: View {
    @Bindable var data: PaneData
    let narrow: Bool
    /// 아주 좁은 칸(나눈 칸 등): 파일 목록을 diff 위로 올린다
    var stacked = false
    let branch: String?
    /// 짚기: 다음 요청에 함께 간다
    var onPick: (CtxLine, String) -> Void = { _, _ in }
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        let total = (data.files.reduce(0) { $0 + $1.added }, data.files.reduce(0) { $0 + $1.removed })
        VStack(spacing: 0) {
            PaneBar {
                PaneNote(text: data.files.isEmpty ? (data.loadingDiff ? "불러오는 중" : "바뀐 파일 없음") : "커밋하지 않은 변경 · 파일 \(data.files.count)개 · +\(total.0) −\(total.1)")
                Spacer(minLength: 0)
                if let branch = data.current ?? branch {
                    Menu {
                        ForEach(data.branches.filter { $0 != branch }, id: \.self) { b in
                            Button(b) { Task { await data.switchBranch(b) } }
                        }
                        if !data.branches.isEmpty { Divider() }
                        Button("새 브랜치…") {
                            if let name = AppTools.ask("새 브랜치", "지금 변경을 가지고 새 브랜치로 옮긴다", placeholder: "feat/이름", button: "만들기") {
                                Task { await data.newBranch(name) }
                            }
                        }
                        .disabled(!data.localGit)
                        Button("가져오기(pull)") { Task { await data.pull() } }
                    } label: {
                        ChipButton(text: data.busy == "브랜치 바꾸기" || data.busy == "가져오기" || data.busy == "새 브랜치" ? data.busy! + " 중" : branch, icon: "branch")
                    }
                    .menuStyle(.button).buttonStyle(.plain).menuIndicator(.hidden).fixedSize()
                    .disabled(data.busy != nil)
                }
                Button { Task { await data.loadDiff() } } label: { SVGIcon(d: WinIcon.d("reload")).frame(width: 13, height: 13).foregroundStyle(Tok.muted) }
                    .buttonStyle(.plain).padding(.leading, 6)
            }
            (stacked ? AnyLayout(VStackLayout(spacing: 0)) : AnyLayout(HStackLayout(spacing: 0))) {
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        ForEach(data.files) { f in
                            let on = f.path == data.selected
                            Button { data.selected = f.path } label: {
                                VStack(alignment: .leading, spacing: 2) {
                                    HStack(spacing: 10) {
                                        let picked = !data.excluded.contains(f.path)
                                        Button {
                                            if picked { data.excluded.insert(f.path) } else { data.excluded.remove(f.path) }
                                        } label: {
                                            Image(systemName: picked ? "checkmark.square.fill" : "square").font(.system(size: 12.5))
                                                .foregroundStyle(picked ? Tok.sub : Tok.dim).frame(width: 14, height: 20).contentShape(Rectangle())
                                        }
                                        .buttonStyle(.plain)
                                        .disabled(!data.localGit)
                                        .help(data.localGit ? "커밋에 넣기·빼기" : "원격 데몬에서는 모두 커밋한다")
                                        let dir = (f.path as NSString).deletingLastPathComponent
                                        HStack(spacing: 0) {
                                            if !dir.isEmpty { Text(dir + "/").foregroundStyle(Tok.muted) }
                                            Text((f.path as NSString).lastPathComponent)
                                        }
                                        .font(.mono(12.5)).monoTrack(12.5).lineLimit(1).truncationMode(.head)
                                        Spacer(minLength: 0)
                                        HStack(spacing: 0) {
                                            Text("+\(f.added)").foregroundStyle(Tok.plus)
                                            if f.removed > 0 { Text(" "); Text("−\(f.removed)").foregroundStyle(Tok.minus) }
                                        }
                                        .font(.mono(12, weight: .medium)).monoTrack(12)
                                    }
                                    .frame(height: 20)
                                    HStack(spacing: 2) {
                                        let t = max(1, Double(f.added + f.removed))
                                        Capsule().fill(Tok.plus).frame(width: Double(f.added) / t * 56, height: 3)
                                        Capsule().fill(Tok.minus).frame(width: Double(f.removed) / t * 56, height: 3)
                                    }
                                    .padding(.top, 3)
                                }
                                .foregroundStyle(on ? Tok.fg : Tok.sub)
                                .padding(.vertical, 7).padding(.horizontal, 8)
                                .background(on ? Tok.glassChip : ThemeColor(light: .clear, dark: .clear), in: RoundedRectangle(cornerRadius: 8))
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.vertical, 10).padding(.horizontal, stacked ? 8 : 8).padding(.leading, stacked ? 6 : 0).padding(.trailing, stacked ? 6 : 0)
                }
                .frame(width: stacked ? nil : narrow ? 200 : 250)
                .frame(maxWidth: stacked ? .infinity : nil, maxHeight: stacked ? min(150, Double(data.files.count) * 42 + 20) : nil)
                .overlay(alignment: stacked ? .bottom : .trailing) { Rectangle().fill(Tok.line).frame(width: stacked ? nil : 1, height: stacked ? 1 : nil) }

                // 카드는 칸 폭에 맞고(오른쪽 여백 14), 긴 줄은 카드 안에서 옆으로 민다
                GeometryReader { g in
                let cardW = max(120, g.size.width - 28)
                ScrollView(.vertical) {
                    if let f = data.files.first(where: { $0.path == data.selected }) {
                        VStack(spacing: 0) {
                            HStack(spacing: 6) {
                                Text(f.path).font(.mono(12, weight: .semibold)).monoTrack(12).foregroundStyle(Tok.fg)
                                if f.isNew { Text("새 파일").font(.system(size: 11)).foregroundStyle(Tok.plus) }
                                if f.isDeleted { Text("지운 파일").font(.system(size: 11)).foregroundStyle(Tok.minus) }
                                Spacer(minLength: 0)
                                Button {
                                    let body = f.lines.prefix(120).map { ($0.mark == "@" ? "" : $0.mark) + $0.text }.joined(separator: "\n")
                                    onPick(CtxLine(icon: "diff", text: "이 변경", addr: f.path), body)
                                } label: { pickLabel }
                                    .buttonStyle(.plain)
                            }
                            .padding(.horizontal, 12).frame(height: 36)
                            .background(Tok.panelTop)
                            .overlay(alignment: .bottom) { Rectangle().fill(Tok.chipLine).frame(height: 1) }
                            ScrollView(.horizontal) {
                                DiffBox(lines: f.lines.prefix(1500).map { ($0.mark, $0.old, $0.new, $0.text, "") })
                                    .frame(minWidth: cardW, alignment: .leading)
                            }
                            .scrollIndicators(.automatic)
                        }
                        .frame(width: cardW)
                        .background(Tok.panel)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                        .overlay(RoundedRectangle(cornerRadius: 10).strokeBorder(Tok.chipLine, lineWidth: 1))
                        .padding(14)
                    } else if let err = data.diffError {
                        Text(err).font(.system(size: 13)).foregroundStyle(Tok.muted).padding(20)
                    }
                }
                }
            }
            if let note = data.note {
                Text(note).font(.system(size: 12)).foregroundStyle(Tok.sub).lineLimit(2).textSelection(.enabled)
                    .padding(.horizontal, 12).padding(.vertical, 6)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .overlay(alignment: .top) { Rectangle().fill(Tok.line).frame(height: 1) }
            }
            // 아주 좁은 칸에서는 입력칸이 한 줄을 다 쓰고 단추는 그 아래 오른쪽에 선다
            (stacked ? AnyLayout(VStackLayout(alignment: .trailing, spacing: 8)) : AnyLayout(HStackLayout(spacing: 8))) {
                TextField("커밋 메시지", text: $data.message)
                    .textFieldStyle(.plain)
                    .font(.system(size: 13.5)).foregroundStyle(Tok.fg)
                    .padding(.horizontal, 12).frame(maxWidth: .infinity, alignment: .leading).frame(height: 32)
                    .background(Tok.glassChip, in: RoundedRectangle(cornerRadius: 9))
                    .overlay(RoundedRectangle(cornerRadius: 9).strokeBorder(Tok.glassLine, lineWidth: 1))
                    .onSubmit { Task { await data.commitPicked() } }
                HStack(spacing: 8) {
                Button { Task { await data.createPR() } } label: { ChipButton(text: data.busy == "PR 만들기" ? "PR 만드는 중" : "PR 만들기") }
                    .buttonStyle(.plain).disabled(data.busy != nil)
                Button { Task { await data.push() } } label: { ChipButton(text: data.busy == "푸시" ? "푸시하는 중" : "푸시") }
                    .buttonStyle(.plain).disabled(data.busy != nil)
                Button { Task { await data.commitPicked() } } label: {
                    ChipButton(text: data.busy == "커밋" ? "커밋하는 중" : data.excluded.isEmpty ? "커밋" : "\(data.files.count - data.excluded.intersection(data.files.map(\.path)).count)개 커밋", pri: !data.files.isEmpty)
                }
                    .buttonStyle(.plain).disabled(data.busy != nil || data.files.isEmpty)
                }
            }
            .padding(.vertical, 10).padding(.horizontal, 12)
            .overlay(alignment: .top) { if data.note == nil { Rectangle().fill(Tok.line).frame(height: 1) } }
        }
        .task(id: data.cwd) { await data.loadDiff(); await data.loadBranches() }
    }
}

/// 파일: 작업 폴더의 나무와 고른 파일(읽기 전용, 편집은 외부 편집기).
/// 「짚기」 단추의 모양(시안의 act("aim", "짚기"))
var pickLabel: some View {
    HStack(spacing: 5) {
        SVGIcon(d: WinIcon.d("aim")).frame(width: 12, height: 12)
        Text("짚기").font(.system(size: 12))
    }
    .foregroundStyle(Tok.muted).padding(.horizontal, 8).frame(height: 24).fixedSize().contentShape(Rectangle())
}

struct LiveFilesPane: View {
    @Bindable var data: PaneData
    let narrow: Bool
    /// 아주 좁은 칸: 파일 나무를 파일 내용 위로 올린다
    var stacked = false
    var onPick: (CtxLine, String) -> Void = { _, _ in }

    var body: some View {
        VStack(spacing: 0) {
            PaneBar {
                PaneNote(text: (data.cwd as NSString).lastPathComponent)
                Spacer(minLength: 0)
                if let path = data.filePath {
                    Button {
                        let lines = (data.fileText ?? "").split(separator: "\n", omittingEmptySubsequences: false)
                        let body = lines.count <= 200 ? (data.fileText ?? "") : lines.prefix(200).joined(separator: "\n") + "\n…(\(lines.count)줄 중 200줄)"
                        onPick(CtxLine(icon: "code", text: (path as NSString).lastPathComponent, addr: path), body)
                    } label: { pickLabel }
                        .buttonStyle(.plain)
                    Button { NSWorkspace.shared.open(URL(fileURLWithPath: data.cwd).appendingPathComponent(path)) } label: { ChipButton(text: "편집기에서 열기", icon: "code") }
                        .buttonStyle(.plain)
                }
            }
            (stacked ? AnyLayout(VStackLayout(spacing: 0)) : AnyLayout(HStackLayout(spacing: 0))) {
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        ForEach(data.rows, id: \.entry.path) { row in
                            let e = row.entry, on = e.path == data.filePath
                            Button { Task { await data.toggle(e) } } label: {
                                HStack(spacing: 7) {
                                    SVGIcon(d: WinIcon.d(e.dir ? "folder" : "code")).frame(width: 13, height: 13).foregroundStyle(Tok.muted)
                                    Text(e.name).font(.system(size: 13)).foregroundStyle(e.dir || on ? Tok.fg : Tok.sub).lineLimit(1)
                                    Spacer(minLength: 0)
                                }
                                .padding(.leading, 8 + Double(row.depth) * 14).padding(.trailing, 8).frame(height: 28)
                                .background(on ? Tok.glassChip : ThemeColor(light: .clear, dark: .clear), in: RoundedRectangle(cornerRadius: 7))
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.vertical, 10).padding(.horizontal, 8)
                }
                .frame(width: stacked ? nil : narrow ? 190 : 220)
                .frame(maxWidth: stacked ? .infinity : nil, maxHeight: stacked ? 200 : nil)
                .overlay(alignment: stacked ? .bottom : .trailing) { Rectangle().fill(Tok.line).frame(width: stacked ? nil : 1, height: stacked ? 1 : nil) }

                ScrollView([.vertical, .horizontal]) {
                    if let text = data.fileText {
                        let lines = text.split(separator: "\n", omittingEmptySubsequences: false).prefix(4000)
                        LazyVStack(alignment: .leading, spacing: 0) {
                            ForEach(Array(lines.enumerated()), id: \.offset) { i, l in
                                HStack(spacing: 0) {
                                    Text(String(i + 1)).font(.mono(12.5)).monoTrack(12.5).foregroundStyle(Tok.dim)
                                        .frame(width: 40, alignment: .trailing).padding(.trailing, 14)
                                    CodeText(text: String(l)).foregroundStyle(Tok.sub).fixedSize()
                                }
                                .frame(height: 21)
                            }
                        }
                        .padding(.vertical, 10)
                        .textSelection(.enabled)
                    } else if let note = data.fileNote {
                        Text(note).font(.system(size: 13)).foregroundStyle(Tok.muted).padding(20)
                    }
                }
            }
        }
        .task(id: data.cwd) { if data.dirs[""] == nil { await data.list("") } }
    }
}
