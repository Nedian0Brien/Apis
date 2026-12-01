import AppKit
import UserNotifications

/// 앱이 뒤에 있을 때 티켓이 답을 기다리거나 결과를 내면 알린다. Dock 배지는 답을 기다림 + 안 본 결과의 수.
@MainActor
enum LiveNotify {
    private static var last: [String: TicketRow.State] = [:]
    private static var asked = false
    static weak var model: ZoomModel?

    static func update(_ rows: [TicketRow], ids: [String: String], model: ZoomModel) {
        if self.model == nil {
            self.model = model
            UNUserNotificationCenter.current().delegate = NotifyDelegate.shared
        }
        let count = rows.filter { $0.state == .ask || $0.state == .new }.count
        NSApp.dockTile.badgeLabel = count > 0 ? String(count) : nil
        defer { last = Dictionary(rows.map { ($0.name, $0.state) }, uniquingKeysWith: { a, _ in a }) }
        guard !last.isEmpty, !NSApp.isActive else { return }
        for r in rows where (r.state == .ask || r.state == .new) && last[r.name] != nil && last[r.name] != r.state {
            post(title: r.name, body: r.state == .ask ? "답을 기다린다 · " + r.line : "끝냈다 · " + r.line, id: ids[r.name] ?? r.name)
        }
    }

    /// 알림을 누르면 앱을 앞으로 가져와 그 티켓의 대화를 연다
    static func open(_ id: String) {
        NSApp.activate()
        NSApp.windows.first { $0.isVisible && $0.canBecomeMain }?.makeKeyAndOrderFront(nil)
        guard let model, model.tickets.contains(where: { $0.id == id }) else { return }
        model.select(ticket: id)
        model.snap(to: 1)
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

final class NotifyDelegate: NSObject, UNUserNotificationCenterDelegate, Sendable {
    static let shared = NotifyDelegate()

    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse) async {
        guard let id = response.notification.request.content.userInfo["ticket"] as? String else { return }
        await MainActor.run { LiveNotify.open(id) }
    }

    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification) async -> UNNotificationPresentationOptions {
        [.banner, .sound]
    }
}
