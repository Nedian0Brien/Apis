import AppKit

/// 확인용: 실제 창의 내용을 PNG로 쓴다(`-shot <경로> -shotafter <초>`, 여러 장이면 `-shotevery <초> -shotcount <n>`).
/// 화면 녹화 권한 없이, 창을 앞으로 띄우지 않고 찍는다. `-shotzoom <0~3>`과 `-shotticket <제목 일부>`로 그 화면을 연다.
@MainActor
enum WindowShot {
    static func schedule(_ model: ZoomModel) {
        let d = UserDefaults.standard
        guard let path = d.string(forKey: "shot") else { return }
        let after = d.object(forKey: "shotafter") == nil ? 6.0 : d.double(forKey: "shotafter")
        let every = d.double(forKey: "shotevery")
        let count = max(1, d.integer(forKey: "shotcount"))
        Task { @MainActor in
            try? await Task.sleep(for: .seconds(after))
            if let name = d.string(forKey: "shotticket"), let t = model.tickets.first(where: { $0.title.contains(name) }) {
                model.select(ticket: t.id)
            }
            if d.object(forKey: "shotzoom") != nil { model.snap(to: d.double(forKey: "shotzoom")) }
            try? await Task.sleep(for: .seconds(1.2))
            // `-shotinput <글>`: 터미널 탭이면 그 글과 Enter를 넣고 출력이 올 때까지 기다린다
            if let text = d.string(forKey: "shotinput"), let term = model.live?.terminal, let id = term.current {
                term.hub.input(id, text + "\r")
                try? await Task.sleep(for: .seconds(2))
            }
            for i in 0..<count {
                write(count == 1 ? path : path.replacingOccurrences(of: ".png", with: "-\(i).png"))
                if every > 0 { try? await Task.sleep(for: .seconds(every)) }
            }
            if d.bool(forKey: "shotexit") { exit(0) }
        }
    }

    static func write(_ path: String) {
        guard let window = NSApp.windows.first(where: { $0.isVisible && $0.contentView != nil }), let view = window.contentView else { return }
        guard let rep = view.bitmapImageRepForCachingDisplay(in: view.bounds) else { return }
        view.cacheDisplay(in: view.bounds, to: rep)
        if let png = rep.representation(using: .png, properties: [:]) { try? png.write(to: URL(fileURLWithPath: path)) }
    }
}
