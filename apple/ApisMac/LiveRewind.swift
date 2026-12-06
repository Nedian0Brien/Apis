import AppKit
import ApisSync

/// 요청 말풍선의 메뉴: 되감기(대화만, 파일도), 이 대화를 이어받는 새 티켓, 요청 복사.
extension ZoomModel {
    func requestAction(_ action: RequestAction, turn turnId: String) {
        guard let t = ticket.turns.first(where: { $0.id == turnId }) else { return }
        switch action {
        case .copy:
            NSPasteboard.general.clearContents()
            NSPasteboard.general.setString(t.request, forType: .string)
        case .fork:
            pendingFork = ticketID
            snap(to: 0)
            boardView = false
            boardDock.question = "이 대화를 이어받아 무엇을 할까요?"
            boardDock.drawAt = now
            focusTick += 1
        case .rewind, .rewindFiles:
            rewind(to: turnId, request: t.request, files: action == .rewindFiles)
        }
    }

    /// 그 요청 앞으로 되감는다. 그 요청과 뒤의 대화가 사라지고, 요청 글은 받침에 돌아와 고쳐 다시 시킬 수 있다.
    private func rewind(to turnId: String, request: String, files: Bool) {
        let id = ticketID
        guard let a = live.store.agents[id] else { return }
        let caps = a.snapshot.capabilities
        let can = files ? (caps.supportsRewindBoth ?? false) : (caps.supportsRewindConversation ?? false)
        guard can else {
            liveError("\(Self.providerLabel(a.snapshot.provider))는 " + (files ? "파일까지 " : "") + "되감기를 지원하지 않는다")
            return
        }
        // 턴 id는 「t」+사용자 메시지 id(TimelineMapper). 메시지 id가 없던 턴은 되감을 수 없다
        let entries = live.store.timelines[id] ?? []
        let messageId = entries.lazy.compactMap { e -> String? in
            if case .userMessage(let m) = e.item, let mid = m.messageId, "t" + mid == turnId { return mid }
            return nil
        }.first
        guard let messageId else { liveError("이 요청은 되감을 자리를 찾지 못했다"); return }
        let what = files ? "이 요청과 그 뒤의 대화, 그 뒤에 에이전트가 고친 파일" : "이 요청과 그 뒤의 대화"
        guard AppTools.choose("이 요청 앞으로 되감을까요?", what + "이 사라진다. 요청 글은 입력칸에 돌아온다.", buttons: ["되감기", "취소"]) == "되감기" else { return }
        Task {
            do {
                try await live.store.rewind(id, messageId: messageId, mode: files ? "both" : "conversation")
                if ticketID == id {
                    dock.text = dock.text.isEmpty ? request : request + "\n" + dock.text
                    focusTick += 1
                }
            } catch {
                liveError("되감지 못했다: " + error.localizedDescription)
            }
        }
    }
}
