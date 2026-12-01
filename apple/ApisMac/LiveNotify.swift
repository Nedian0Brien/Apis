import AppKit
import UserNotifications

/// 앱이 뒤에 있을 때 티켓이 답을 기다리거나 결과를 내면 알린다. Dock 배지는 답을 기다림 + 안 본 결과의 수.
@MainActor
enum LiveNotify {
    private static var last: [String: TicketRow.State] = [:]
    private static var asked = false

    static func update(_ rows: [TicketRow], ids: [String: String]) {
        let count = rows.filter { $0.state == .ask || $0.state == .new }.count
        NSApp.dockTile.badgeLabel = count > 0 ? String(count) : nil
        defer { last = Dictionary(rows.map { ($0.name, $0.state) }, uniquingKeysWith: { a, _ in a }) }
        guard !last.isEmpty, !NSApp.isActive else { return }
        for r in rows where (r.state == .ask || r.state == .new) && last[r.name] != nil && last[r.name] != r.state {
            post(title: r.name, body: r.state == .ask ? "답을 기다린다 · " + r.line : "끝냈다 · " + r.line, id: ids[r.name] ?? r.name)
        }
    }

    private static func post(title: String, body: String, id: String) {
        Task {
            let center = UNUserNotificationCenter.current()
            if !asked {
                asked = true
                _ = try? await center.requestAuthorization(options: [.alert, .sound, .badge])
            }
            let c = UNMutableNotificationContent()
            c.title = title
            c.body = body
            c.sound = .default
            c.userInfo = ["ticket": id]
            try? await center.add(UNNotificationRequest(identifier: "apis-\(id)-\(Date().timeIntervalSince1970)", content: c, trigger: nil))
        }
    }
}
