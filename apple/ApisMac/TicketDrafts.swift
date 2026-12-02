import AppKit
import Foundation

/// 티켓마다 쓰던 글과 받침 위에 쌓인 말을 앱을 껐다 켜도 남긴다(UserDefaults `ticketDrafts`).
/// 티켓을 옮길 때, 쌓인 말이 바뀔 때, 앱이 뒤로 가거나 끝날 때 적는다.
extension ZoomModel {
    static let draftsKey = "ticketDrafts"

    func loadDrafts() {
        guard !draftsLoaded else { return }
        draftsLoaded = true
        let saved = UserDefaults.standard.dictionary(forKey: Self.draftsKey) as? [String: [String: Any]] ?? [:]
        for (id, d) in saved where liveDrafts[id] == nil {
            let text = d["text"] as? String ?? ""
            let queue = (d["queue"] as? [String] ?? []).map { t -> DockState.Item in
                defer { nextItem += 1 }
                return DockState.Item(id: nextItem, text: t, born: -100)
            }
            if !text.isEmpty || !queue.isEmpty { liveDrafts[id] = (text, queue) }
        }
        for name in [NSApplication.willTerminateNotification, NSApplication.didResignActiveNotification] {
            NotificationCenter.default.addObserver(forName: name, object: nil, queue: .main) { [weak self] _ in
                MainActor.assumeIsolated { self?.saveDrafts() }
            }
        }
    }

    func saveDrafts() {
        guard draftsLoaded else { return }
        var all = liveDrafts
        if !ticketID.isEmpty, previousTicket == ticketID { all[ticketID] = (dock.text, dock.queue.filter { $0.goneAt == nil }) }
        var out: [String: [String: Any]] = [:]
        for (id, d) in all where live.store.agents[id] != nil || live.store.agents.isEmpty {
            let q = d.queue.filter { $0.goneAt == nil }.map(\.text)
            if d.text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, q.isEmpty { continue }
            out[id] = ["text": d.text, "queue": q]
        }
        UserDefaults.standard.set(out, forKey: Self.draftsKey)
    }
}
