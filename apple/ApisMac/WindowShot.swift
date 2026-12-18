import AppKit

/// 확인용: 실제 창의 내용을 PNG로 쓴다(`-shot <경로> -shotafter <초>`, 여러 장이면 `-shotevery <초> -shotcount <n>`).
/// 화면 녹화 권한 없이, 창을 앞으로 띄우지 않고 찍는다. `-shotzoom <0~3>`, `-shotticket <제목 일부>`, `-shottab <탭>`으로 그 화면을 연다.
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
            // `-shottab <탭>`: 오른쪽 칸을 열고 그 탭(bench, browser, files, changes, term, chat, pick)을 고른다
            if let tab = d.string(forKey: "shottab") { model.rightShown = true; model.rightTab = tab }
            // `-shotgive <글>`: 지금 화면의 판 받침(새 티켓 화면 또는 칸반)에서 그 글로 새 티켓을 시킨다
            if let text = d.string(forKey: "shotgive") { model.boardDock.text = text; model.boardGive() }
            // `-shottype <글>`: 판 받침에 한 글자씩(.09초) 친다. 찍기와 함께 돈다
            if let text = d.string(forKey: "shottype") {
                Task { @MainActor in
                    let gap = d.object(forKey: "shottypegap") == nil ? 0.09 : d.double(forKey: "shottypegap"); for ch in text { model.boardDock.text.append(ch); model.keystrokes += 1; try? await Task.sleep(for: .seconds(gap)) }
                }
            }
            // `-shotsettings <줄>`: 설정을 열고 그 줄을 펼친다(none이면 펼치지 않는다)
            if let pick = d.string(forKey: "shotsettings") { model.settingsOpen = true; model.settingsPick = pick == "none" ? nil : pick }
            try? await Task.sleep(for: .seconds(1.2))
            // `-shotinput <글>`: 터미널 탭이면 그 글과 Enter를 넣고 출력이 올 때까지 기다린다
            if let text = d.string(forKey: "shotinput"), let id = model.live.terminal.current {
                let term = model.live.terminal
                term.hub.input(id, text + "\r")
                try? await Task.sleep(for: .seconds(2))
            }
            // `-shotpick YES`: 브라우저 탭이면 그 페이지를 짚는다(다음 요청에 함께 전해질 줄에 오른다)
            if d.bool(forKey: "shotpick"), model.paneVisible("browser") {
                let b = model.live.browser
                try? await Task.sleep(for: .seconds(1.5))
                let s = await b.snapshot()
                model.pick(CtxLine(icon: "web", text: s.title.isEmpty ? "이 페이지" : s.title, addr: s.url), content: "주소: \(s.url)\n제목: \(s.title)")
                try? await Task.sleep(for: .seconds(1))
            }
            // `-shotattach <파일>`: 사용자 클립보드 대신 이름 붙인 클립보드에 그 파일을 올려 ⌘V와 같은 길로 붙인다
            if let file = d.string(forKey: "shotattach") {
                let pb = NSPasteboard(name: NSPasteboard.Name("apis.shotattach"))
                pb.clearContents()
                pb.writeObjects([URL(fileURLWithPath: file) as NSURL])
                print("shotattach:", LiveImages.paste(pb, model: model), "picks:", model.picks.count, "board:", model.boardImages.count)
                pb.releaseGlobally()
                // 받침의 글 쓰는 자리가 파일·그림 드롭을 받지 않는지(InputDropTrim)
                var stack: [NSView] = NSApp.windows.compactMap(\.contentView)
                while let v = stack.popLast() {
                    if let tv = v as? NSTextView, tv.isEditable { print("shotattach drag types:", tv.registeredDraggedTypes.map(\.rawValue)) }
                    stack.append(contentsOf: v.subviews)
                }
                try? await Task.sleep(for: .seconds(1))
            }
            for i in 0..<count {
                write(count == 1 ? path : path.replacingOccurrences(of: ".png", with: "-\(i).png"))
                if every > 0 { try? await Task.sleep(for: .seconds(every)) }
            }
            if d.bool(forKey: "shotexit") { exit(0) }
        }
    }

    static func write(_ path: String) {
        // `-perfnoshots YES`: 재생에서 잴 때 찍기 비용(CPU로 창을 그린다)을 빼려고 찍지 않는다
        if UserDefaults.standard.bool(forKey: "perfnoshots") { return }
        guard let window = NSApp.windows.first(where: { $0.isVisible && $0.contentView != nil }), let view = window.contentView else { return }
        guard let rep = view.bitmapImageRepForCachingDisplay(in: view.bounds) else { return }
        view.cacheDisplay(in: view.bounds, to: rep)
        if let png = rep.representation(using: .png, properties: [:]) { try? png.write(to: URL(fileURLWithPath: path)) }
    }
}
