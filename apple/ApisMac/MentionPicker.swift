import ApisProtocol
import ApisSync
import SwiftUI

/// `@파일`: 입력칸 끝에 `@` 뒤 글을 치면 지금 티켓 폴더의 파일을 데몬에서 찾아(directory_suggestions) 받침 위에 작은 목록으로 보인다.
/// ↑↓로 고르고 Enter·Tab으로 넣는다. 넣으면 `@상대경로 `가 되고, 에이전트는 그 경로를 읽는다.
struct MentionState: Equatable {
    var query: String
    var results: [String] = []
    var selected = 0
    var loading = true
}

extension ZoomModel {
    /// 글 끝의 `@낱말`(앞이 비었거나 공백). 없으면 nil
    static func mentionQuery(_ text: String) -> String? {
        guard let at = text.lastIndex(of: "@") else { return nil }
        if at != text.startIndex, !text[text.index(before: at)].isWhitespace { return nil }
        let q = text[text.index(after: at)...]
        return q.contains(where: \.isWhitespace) ? nil : String(q)
    }

    func updateMention() {
        guard zoom >= 0.5, let t = live.store.agents[ticketID], dock.asking == nil, let q = Self.mentionQuery(dock.text) else {
            if mention != nil { mention = nil }
            mentionTask?.cancel()
            return
        }
        if mention?.query != q { mention = MentionState(query: q, results: mention?.results ?? [], selected: 0, loading: true) }
        mentionTask?.cancel()
        let cwd = t.snapshot.cwd
        let store = live.store
        mentionTask = Task { [weak self] in
            try? await Task.sleep(for: .milliseconds(q.isEmpty ? 0 : 140))
            guard !Task.isCancelled else { return }
            let res = try? await store.conn.request({ id in
                DirectorySuggestionsRequest(query: q, cwd: cwd, includeFiles: true, includeDirectories: true, matchMode: "fuzzy", limit: 8, requestId: id)
            }, as: DirectorySuggestionsResponse.self)
            guard !Task.isCancelled, let self, self.mention?.query == q else { return }
            let paths = (res?.payload.entries ?? []).map { $0.kind == "directory" ? $0.path + "/" : $0.path }
            self.mention = MentionState(query: q, results: paths, selected: 0, loading: false)
        }
    }

    /// ↑↓: 고른 줄을 옮긴다
    func moveMention(_ by: Int) {
        guard var m = mention, !m.results.isEmpty else { return }
        m.selected = (m.selected + by + m.results.count) % m.results.count
        mention = m
    }

    /// 고른 경로를 넣는다(디렉터리면 이어서 그 안을 찾는다)
    func pickMention(_ index: Int? = nil) {
        guard let m = mention, !m.results.isEmpty else { return }
        let path = m.results[index ?? m.selected]
        guard let at = dock.text.lastIndex(of: "@") else { return }
        let dir = path.hasSuffix("/")
        dock.text = String(dock.text[..<at]) + "@" + path + (dir ? "" : " ")
        mention = nil
        if dir { updateMention() }
        focusTick += 1
    }
}

/// 받침 위의 작은 파일 목록
struct MentionPicker: View {
    let model: ZoomModel
    let state: MentionState
    /// 글 쓰는 자리의 안쪽 너비(받침 양옆 8씩 들인다)
    let width: Double
    static let rowH = 26.0

    static func height(_ s: MentionState) -> Double {
        s.results.isEmpty ? 34 : Double(s.results.count) * rowH + 10
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if state.results.isEmpty {
                Text(state.loading ? "찾는 중" : "맞는 파일이 없다").font(.system(size: 12.5)).foregroundStyle(Tok.dim)
                    .padding(.horizontal, 12).frame(height: 34)
            } else {
                VStack(alignment: .leading, spacing: 0) {
                ForEach(Array(state.results.enumerated()), id: \.offset) { i, path in
                    let name = (path.hasSuffix("/") ? String(path.dropLast()) : path).split(separator: "/").last.map(String.init) ?? path
                    let dir = path.dropLast(path.hasSuffix("/") ? 1 : 0).split(separator: "/").dropLast().joined(separator: "/")
                    Button { model.pickMention(i) } label: {
                        HStack(spacing: 8) {
                            Image(systemName: path.hasSuffix("/") ? "folder" : "doc").font(.system(size: 11)).foregroundStyle(Tok.dim).frame(width: 14)
                            Text(name + (path.hasSuffix("/") ? "/" : "")).font(.system(size: 13)).foregroundStyle(Tok.fg).lineLimit(1)
                            Text(dir).font(.system(size: 12)).foregroundStyle(Tok.dim).lineLimit(1).truncationMode(.head)
                            Spacer(minLength: 0)
                        }
                        .padding(.horizontal, 10).frame(height: Self.rowH)
                        .background(i == state.selected ? Tok.hover : ThemeColor(light: .clear, dark: .clear), in: RoundedRectangle(cornerRadius: 6))
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
                }
                .padding(5)
            }
        }
        .frame(width: width, alignment: .leading)
        .background(Tok.card, in: RoundedRectangle(cornerRadius: 10))
        .overlay(RoundedRectangle(cornerRadius: 10).strokeBorder(Tok.line, lineWidth: 1))
        .shadow(color: .black.opacity(0.12), radius: 10, y: 3)
    }
}
