import AppKit
import ApisSync
import SwiftUI

/// 메뉴의 「iPhone·iPad 연결…」(창을 연다)
struct PairMenuButton: View {
    @Environment(\.openWindow) private var openWindow
    var body: some View { Button("iPhone·iPad 연결…") { openWindow(id: "pair") } }
}

@main
struct ApisApp: App {
    @State private var model: ZoomModel

    /// 예시 데이터로 움직이는 실행인지(`-sample`, 또는 화면을 찍는 확인용 실행 인자).
    /// 아니면 앱이 데몬을 띄우고 거기에 붙는다. `-daemon ws://…`로 다른 데몬에 붙을 수 있다.
    static let sampleMode: Bool = {
        let d = UserDefaults.standard
        return d.bool(forKey: "sample") || ["snapshot", "film", "livefilm", "marksheet", "chatsheet", "chatdump", "docksheet", "docktest",
                                            "boardtest", "benchcheck", "eventcheck", "bench", "ticket"].contains { d.string(forKey: $0) != nil }
    }()

    /// 실행 인자 `-theme light`나 `-theme dark`로 테마를 고정한다. 없으면 시스템을 따른다.
    private static let scheme: ColorScheme? = {
        switch UserDefaults.standard.string(forKey: "theme") {
        case "light": .light
        case "dark": .dark
        default: nil
        }
    }()

    /// 확인용 실행 인자.
    /// `-snapshot <경로>`: 창을 띄우지 않고 지금 상태의 화면을 PNG로 쓰고 끝낸다.
    /// `-film <폴더> -filmturn <턴>`: 그 턴의 작업 줄을 눌렀을 때의 움직임을 1/120초 간격의 PNG로 쓰고 끝낸다. 한 번 더 눌러 되돌아가는 움직임까지 담는다.
    /// 화면 밖에서 그림으로 찍는 실행인지. 글 쓰는 칸(AppKit의 글 상자)은 그림으로 찍히지 않아 정지 모습으로 바꾼다.
    nonisolated(unsafe) static var offscreen = false

    init() {
        let defaults = UserDefaults.standard
        // `-installcli YES`: 명령줄 도구를 설치하고 결과를 찍은 뒤 끝낸다
        if defaults.bool(forKey: "installcli") {
            print(MainActor.assumeIsolated { AppTools.installCLI() })
            exit(0)
        }
        if Self.sampleMode {
            model = ZoomModel()
        } else {
            let external = defaults.string(forKey: "daemon").flatMap(URL.init(string:))
                ?? defaults.string(forKey: "ssh").map { AppTools.startTunnel($0) }
            let store = AgentStore(url: external ?? DaemonHost.shared.url)
            let link = LiveLink(store: store)
            model = ZoomModel(live: link)
            if external == nil { Task { @MainActor in await DaemonHost.shared.ensureRunning() } }
        }
        Self.offscreen = ["snapshot", "film", "livefilm", "marksheet", "chatsheet", "chatdump", "docksheet", "docktest", "boardtest", "benchcheck"].contains { defaults.string(forKey: $0) != nil }
        if defaults.string(forKey: "eventcheck") != nil { let m = model; Task { @MainActor in EventCheck.run(m) } }
        let width = defaults.object(forKey: "width") == nil ? 1240.0 : defaults.double(forKey: "width")
        let height = defaults.object(forKey: "height") == nil ? 800.0 : defaults.double(forKey: "height")
        let size = CGSize(width: width, height: height)

        if let folder = defaults.string(forKey: "film") {
            let model = ZoomModel()
            let turn = defaults.string(forKey: "filmturn") ?? model.ticket.turns.last?.id ?? ""
            var index = 0
            func shoot() {
                Self.write(model, size: size, scale: 1, to: "\(folder)/f\(String(format: "%03d", index)).png")
                index += 1
            }
            var time = Date(timeIntervalSinceReferenceDate: 0)
            model.frozenTime = time
            for _ in 0..<2 {
                shoot()
                model.toggle(turn: turn, in: size)
                for _ in 0..<26 {
                    time += 1.0 / 120
                    model.frozenTime = time
                    shoot()
                }
            }
            exit(0)
        }

        // `-marksheet <경로>`: 마크의 몸짓 아홉 가지를 두 테마로 늘어놓은 그림을 쓰고 끝낸다(시안 mark-alive.html의 무대 크기 132pt).
        // `-marktime <초>`와 함께 써서 몸짓을 바꾼 뒤 그 시각의 모습을 시안의 같은 시각과 견준다. `-markside`로 크기를 바꾼다.
        if let path = defaults.string(forKey: "marksheet") {
            let side = defaults.object(forKey: "markside") == nil ? 132.0 : defaults.double(forKey: "markside")
            let sheet = VStack(spacing: 0) {
                ForEach([ColorScheme.light, .dark], id: \.self) { scheme in
                    HStack(spacing: 24) {
                        ForEach(Mood.allCases, id: \.self) { mood in
                            VStack(spacing: 10) {
                                CreatureView(mood: mood, seed: 7, announce: true, tool: defaults.string(forKey: "marktool")).frame(width: side, height: side)
                                Text(mood.name).font(.system(size: 12)).foregroundStyle(Tok.sub)
                            }
                        }
                    }
                    .padding(.horizontal, 40).padding(.vertical, 46)
                    .background(Tok.panel)
                    .environment(\.colorScheme, scheme)
                }
            }
            let renderer = ImageRenderer(content: sheet)
            renderer.scale = 2
            if let image = renderer.nsImage, let tiff = image.tiffRepresentation,
               let bitmap = NSBitmapImageRep(data: tiff), let png = bitmap.representation(using: .png, properties: [:]) {
                try? png.write(to: URL(fileURLWithPath: path))
            }
            exit(0)
        }

        // `-chatsheet <경로>`: 대화 기둥 하나를 시안의 대조 페이지(apple/parity/capture/chatref.py)와 같은 자리(왼쪽 40, 위 30)에 그려 쓰고 끝낸다.
        // `-chatfixture scenario|tools`(예시 대화, 도구 기록 시안의 한 턴), `-chatlevel 1|2|3`, `-chatwidth <너비>`, `-full <카드 순번,...>`.
        // `-chatdump <경로>`: 같은 조건에서 줄마다의 위치를 JSON으로 쓴다(시안 쪽 식과 같은 꼴).
        // `-livefilm <폴더> -livetimes <초,초,...>`: 새 턴 재생(시안 작업대의 「다시 보내기」)을 그 시각들에 멈춰 찍고 끝낸다. 파일 이름은 l<밀리초>.png.
        if let folder = defaults.string(forKey: "livefilm") {
            let model = ZoomModel()
            let base = 1000.0
            model.frozenTime = Date(timeIntervalSinceReferenceDate: base)
            model.startLive(at: base)
            // `-liveanswer <초>,<고른 것>`: 재생 중 그 시각에 받침에서 답한 것으로 둔다(0 같이 바꾸기, 1 이 화면만)
            if let a = defaults.string(forKey: "liveanswer")?.split(separator: ",").compactMap({ Double($0) }), a.count == 2 {
                let choice = Int(a[1])
                model.liveAnswer = (a[0], choice, Scenario.askPick.options[choice].0)
            }
            for tau in (defaults.string(forKey: "livetimes") ?? "1").split(separator: ",").compactMap({ Double($0) }) {
                model.frozenTime = Date(timeIntervalSinceReferenceDate: base + tau)
                Self.write(model, size: size, scale: 2, to: "\(folder)/l\(Int(tau * 1000)).png")
            }
            exit(0)
        }

        // `-docksheet <경로> -dockstate rest|work|more|pick|perm -chatwidth <너비>`: 받침 하나를 시안의 대조 페이지(dockref.py)와 같은 자리에 그린다
        if let path = defaults.string(forKey: "docksheet") {
            let width = defaults.object(forKey: "chatwidth") == nil ? 738.0 : defaults.double(forKey: "chatwidth")
            let state = DockState.sample(defaults.string(forKey: "dockstate") ?? "rest")
            let h = DockView<EmptyView, DockFieldStill>.height(state, width: width)
            let sheet = DockView(state: state, width: width, mark: { EmptyView() }, field: { DockFieldStill(state: state) })
                .offset(x: 40, y: 30)
                .frame(width: width + 160, height: h + 70, alignment: .topLeading)
                .background(Tok.panel)
                .environment(\.colorScheme, Self.scheme ?? .light)
            let renderer = ImageRenderer(content: sheet)
            renderer.scale = 2
            if let image = renderer.nsImage, let tiff = image.tiffRepresentation,
               let bitmap = NSBitmapImageRep(data: tiff), let png = bitmap.representation(using: .png, properties: [:]) {
                try? png.write(to: URL(fileURLWithPath: path))
            }
            exit(0)
        }

        // `-docktest <폴더>`: 받침의 동작을 실제 시간으로 차례로 돌리며 단계마다 찍는다(사람이 누르는 길을 대신 밟는다).
        // 묻기 → 쓰기 → 전달 → 일하는 중 → 마크 누르기 → 두 개 쌓기 → 지금 끼워 넣기 → 끝나면 남은 하나가 다음 턴 → 멈춤
        // → 실행 허가 예시 → 허락 → 결정 예시 둘 → 일하는 중에 ⌘R
        // `-benchcheck 1`: 작업대를 손으로 다루는 일을 함수로 차례로 밟고, 그때마다 놓인 것과 다음 요청에 전해질 줄을 찍는다.
        // 마우스를 쓰지 않고 도구(댓글, 글, 네모, 화살표), 옮기기, 고정, 지우기와 되돌리기, 바닥 밀기를 확인한다.
        if defaults.string(forKey: "benchcheck") != nil {
            let model = ZoomModel()
            let pane = CGSize(width: 680, height: 856)
            func report(_ what: String) {
                let s = model.bench.state(run: nil, now: model.now, size: pane)
                let cam = Bench.camera(s, at: model.now)
                let user = s.order.compactMap { s.items[$0] }.filter { $0.made == "user" && $0.sent == nil }
                print("— \(what): 놓인 것 \(s.order.count), 사람이 더한 것 \(user.map { "\($0.kind.rawValue)(\($0.text))" }), 화살표 \(s.conns.count), 카메라 \(Int(cam.x)),\(Int(cam.y)) \(Int(cam.s * 100))%")
                for p in Bench.pending(s) { print("   전해질 줄: [\(p.line.icon)] \(p.line.text) \(p.line.addr) \(p.line.none)") }
            }
            let s0 = model.bench.state(run: nil, now: model.now, size: pane)
            let cam = Bench.camera(s0, at: model.now)
            func screen(_ x: Double, _ y: Double) -> CGPoint { CGPoint(x: cam.x + x * cam.s, y: cam.y + y * cam.s) }
            report("처음(셋째 턴까지 끝난 상태)")
            let web = s0.order.first { s0.items[$0]?.kind == .web }!, w = s0.items[web]!
            // 댓글 도구로 웹 화면의 단추를 누른다 → 단추를 가리키는 댓글
            model.bench.tool = "comment"
            let b = w.spot("btn")!
            model.benchDown(screen(w.x + b.midX, w.y + b.midY), size: pane); model.benchUp(screen(w.x + b.midX, w.y + b.midY), size: pane)
            if let id = model.bench.editing { model.benchCommit(id, "단추 색도 바꿀까?") }
            report("댓글 도구로 단추를 누르고 글을 씀")
            // 글 도구
            model.bench.tool = "text"
            model.benchDown(screen(w.x + 40, w.y + 520), size: pane); model.benchUp(screen(w.x + 40, w.y + 520), size: pane)
            if let id = model.bench.editing { model.benchCommit(id, "내일 확인") }
            report("글 도구")
            // 네모 도구로 웹 화면을 감싼다
            model.bench.tool = "shape"
            model.benchDown(screen(w.x - 20, w.y - 40), size: pane); model.benchMoved(screen(w.x + 440, w.y + 260), size: pane); model.benchUp(screen(w.x + 440, w.y + 260), size: pane)
            report("네모 도구로 웹 화면을 감쌈")
            // 화살표 도구: 글 → 코드 종이의 둘째 줄
            let code = s0.order.first { s0.items[$0]?.name == "hero.tsx" }!, c = s0.items[code]!
            let s1 = model.bench.state(run: nil, now: model.now, size: pane)
            let note = s1.order.first { s1.items[$0]?.text == "내일 확인" }!, n = s1.items[note]!
            model.bench.tool = "link"
            model.benchDown(screen(n.x + 10, n.y + 10), size: pane); model.benchMoved(screen(c.x + 100, c.y + 9 + 22 + 11), size: pane); model.benchUp(screen(c.x + 100, c.y + 9 + 22 + 11), size: pane)
            report("화살표 도구로 글에서 코드 둘째 줄을 가리킴")
            // 옮기기
            model.bench.tool = "select"
            model.benchDown(screen(n.x + 10, n.y + 10), size: pane); model.benchMoved(screen(n.x + 60, n.y + 40), size: pane); model.benchUp(screen(n.x + 60, n.y + 40), size: pane)
            let moved = model.bench.state(run: nil, now: model.now, size: pane).items[note]!
            print("— 글을 끌어 옮김: \(Int(n.x)),\(Int(n.y)) → \(Int(moved.x)),\(Int(moved.y))")
            // 고정과 풀기
            model.benchTogglePin(web, size: pane); report("웹 화면 고정"); model.benchTogglePin(web, size: pane)
            // 지우기와 되돌리기
            model.bench.selected = note
            model.benchRemove(note); report("글을 지움"); model.bench.undo(); report("되돌리기")
            // 바닥 밀기
            model.benchDown(CGPoint(x: 600, y: 800), size: pane); model.benchMoved(CGPoint(x: 500, y: 700), size: pane); model.benchUp(CGPoint(x: 500, y: 700), size: pane)
            report("빈 곳을 끌어 바닥을 밈")
            model.benchZoom(1.25, size: pane); report("확대")
            exit(0)
        }

        // `-boardtest <폴더>`: 칸반 보기 예시를 실제 시간으로 돌리며 찍는다(상태 바뀜 → 카드가 미끄러짐, 시키기 → 빛이 새 카드로, 레포를 찾아 줄을 옮김),
        // 이어서 끝내기와 들어가기·나오기 전환의 가운데를 찍는다.
        if let folder = defaults.string(forKey: "boardtest") {
            let m = ZoomModel()
            m.boardSize = CGSize(width: size.width - WindowView.sideWidth(m, size, board: true), height: size.height)
            var shot = 0
            func wait(_ s: Double) { RunLoop.main.run(until: Date().addingTimeInterval(s)) }
            func snap(_ name: String) {
                shot += 1
                Self.write(m, size: size, scale: 1, to: "\(folder)/\(String(format: "%02d", shot))-\(name).png")
                print(shot, name, m.boardTickets.map { "\($0.name)/\($0.state.rawValue)/\($0.project)" }.joined(separator: ", "))
            }
            m.boardDemo(); wait(0.3); snap("rest")
            wait(0.85); snap("ask-sliding")
            wait(3.0); snap("new-sliding")
            wait(3.4); snap("typing")
            wait(1.8); snap("spark")
            wait(0.5); snap("born")
            wait(2.4); snap("moved-to-project")
            m.boardFinish("응답 캐시 추가"); wait(0.25); snap("finish-sliding")
            m.snap(to: 1); wait(0.12); snap("enter-mid"); wait(1.0); snap("entered")
            m.snap(to: 0); wait(0.12); snap("leave-mid"); wait(1.0); snap("left")
            m.open(ticketNamed: "검색 결과 정렬 옵션"); wait(1.0); snap("spawned-entered")
            print("새 티켓:", m.currentName, m.ticket.turns.first?.request ?? "-", "받침 일하는 중", m.dockState(at: Date()).working)
            exit(0)
        }

        if let folder = defaults.string(forKey: "docktest") {
            let m = ZoomModel()
            m.zoom = 1; m.snap(to: 1)
            var shot = 0
            func wait(_ s: Double) { RunLoop.main.run(until: Date().addingTimeInterval(s)) }
            func snap(_ name: String) {
                shot += 1
                Self.write(m, size: size, scale: 1, to: "\(folder)/\(String(format: "%02d", shot))-\(name).png")
                print(shot, name, "working:", m.dock.working, "tray:", m.dock.trayShown, "queue:", m.dock.queue.count, "asking:", m.dock.asking?.question ?? "-", "sent:", m.sent[m.ticketID]?.map { "\($0.request)|\($0.steps.count)|\($0.done)|\($0.stopped)" } ?? [], "mood:", m.railMood.rawValue)
            }
            wait(0.3); snap("rest")
            m.typed("README의 설치 안내도 지금 절차로 고쳐 줘."); wait(0.2); snap("typed")
            m.give(); wait(0.8); snap("working")
            m.tapMark(); wait(1.2); snap("more")
            m.typed("설치 명령은 brew 기준으로 적어 줘."); m.give(); m.typed("바뀐 절차를 CHANGELOG에도 적어 줘."); m.give(); wait(0.5); snap("queued")
            if let first = m.dock.queue.first { m.steer(first.id) }; wait(0.8); snap("steered")
            wait(2.4); snap("next-turn")
            m.halt(); wait(1.3); snap("halted")
            m.dock.text = ""; m.demoAsk([ZoomModel.permAsk]); wait(2.6); snap("perm")
            m.answerAsk("허락"); wait(1.0); snap("allowed")
            wait(2.0); snap("after-perm")
            m.demoAsk(ZoomModel.pickAsks); wait(2.6); snap("pick1")
            m.pick(0); wait(1.5); snap("pick2")
            m.pick(0); m.pick(2); wait(0.2); snap("pick2-chosen")
            m.give(); wait(1.2); snap("answered")
            m.dock.text = "새 일"; m.give(); wait(0.8); m.startLive(); wait(1.0); snap("live-after-send")
            wait(4.0); print("dockRun ok, working:", m.dock.working)
            exit(0)
        }

        if defaults.string(forKey: "chatsheet") != nil || defaults.string(forKey: "chatdump") != nil || defaults.bool(forKey: "chatcheck") {
            Self.chatSheet(defaults)
            exit(0)
        }

        guard let path = defaults.string(forKey: "snapshot") else { return }
        let shot = ZoomModel()
        // `-overlay <면>`: 마크를 눌러 커진 모습(그 면을 고른 채: model, effort, speed, perm, cmd, provider)
        if let key = defaults.string(forKey: "overlay") { shot.overlayKey = key; shot.overlayOpen = true }
        // `-liveago <초>`: 그 초 전에 새 턴 재생을 시작해 이미 끝난 상태(⌘R 뒤 재생이 끝난 앱과 같은 길)
        if defaults.object(forKey: "liveago") != nil {
            shot.startLive(at: Date().timeIntervalSinceReferenceDate - defaults.double(forKey: "liveago"))
            shot.livePlaying = false
        }
        Self.write(shot, size: size, scale: 2, to: path)
        exit(0)
    }

    private static func chatSheet(_ defaults: UserDefaults) {
        // 부품 단위 대조(chatref.py의 채팅 부품 페이지)에는 요청과 함께 전해진 줄이 없으므로 빼고 그린다. 그 줄은 화면 구성 캡처(t-none 맨 위)로 따로 견준다
        var turns = defaults.string(forKey: "chatfixture") == "tools" ? [Scenario.toolsTurn] : Scenario.turns.map { t in var t = t; t.att = []; return t }
        // `live`: 셋째 턴이 여섯째 걸음까지 와서 일하는 중인 모습(시안의 `turnOf(turn, { upto: 6 })`).
        if defaults.string(forKey: "chatfixture") == "live", var last = turns.popLast() {
            last.steps = Array(last.steps.prefix(6))
            last.done = false
            turns.append(last)
        }
        let level = defaults.object(forKey: "chatlevel") == nil ? 3 : defaults.integer(forKey: "chatlevel")
        let width = defaults.object(forKey: "chatwidth") == nil ? 738.0 : defaults.double(forKey: "chatwidth")
        // 시안의 단계: 1 요청과 답(과정 접힘, 카드 쪽이 켜짐), 2 사이에 한 말과 묶은 줄, 3 전부. 마지막 턴은 늘 전부.
        let base: Fold = level >= 3 ? .full : level == 2 ? .packed : .folded
        let folds = turns.indices.map { $0 == turns.count - 1 ? Fold.full : base }
        // 펼친 카드는 시안 쪽처럼 내용 블록이 있는 카드의 순번으로 받는다.
        let cards = turns.flatMap { $0.steps.compactMap(\.tool) }.filter { $0.out != nil || $0.diff != nil || $0.hits != nil || $0.note != nil }
        let picks = (defaults.string(forKey: "full") ?? "").split(separator: ",").compactMap { Int($0) }
        let full = Set(picks.compactMap { $0 < cards.count ? cards[$0].id : nil })
        let layout = ChatLayout.make(turns: turns, folds: folds, width: width, full: full, expanded: turns.map { level >= 3 || $0.id == turns.last?.id })
        let height = layout.height - ChatMetrics.endHeight

        // `-chatcheck`: 잰 줄 수와 SwiftUI가 실제로 그린 줄 수를 글마다 견주고, 「더 보기」의 가운데를 누르면 그 카드가 잡히는지 본다.
        if defaults.bool(forKey: "chatcheck") {
            var bad = 0
            func drawn(_ text: Text, width: Double, box: Double) -> Int {
                let r = ImageRenderer(content: text.lineHeight(.exact(points: box)).frame(width: width, alignment: .leading).fixedSize(horizontal: false, vertical: true))
                return Int(((r.nsImage?.size.height ?? 0) / box).rounded())
            }
            func check(_ what: String, _ measured: Int, _ text: Text, _ width: Double, _ box: Double) {
                let n = drawn(text, width: width, box: box)
                if n != measured { bad += 1; print("줄 수 다름 \(what): 잼 \(measured), 그림 \(n)") }
            }
            let prose = { (s: String) in Text(s).font(.system(size: ChatMetrics.textSize)) }
            let messageWidth = min(ChatMetrics.messageMax, width - ChatMetrics.rail)
            for box in layout.turns {
                check("\(box.id) 요청", box.bubbleLines, prose(box.turn.request), box.bubble.width - 34, ChatMetrics.lineBox)
                if let a = box.turn.answer { check("\(box.id) 답", box.answerLines, prose(a), messageWidth, ChatMetrics.lineBox) }
                for row in box.rows {
                    switch row.content {
                    case .say(let t, let n): check(row.id, n, prose(t), messageWidth, ChatMetrics.lineBox)
                    case .user(let t, let b, let n): check(row.id, n, prose(t), b.width - 34, ChatMetrics.lineBox)
                    case .run(let run):
                        for card in run.cards {
                            let w = width - ChatMetrics.rail - 2 - 24
                            for line in card.lines {
                                let s = card.step
                                let t = s.hits.map { ToolCard.hitText($0[line.index]) } ?? (s.out ?? s.diff)?[line.index].text ?? ""
                                guard s.note == nil || s.out != nil || s.diff != nil || s.hits != nil else { continue }
                                check("\(card.id) 줄 \(line.index)", line.rows,
                                      Text(t.isEmpty ? " " : t).font(.system(size: ChatMetrics.codeSize, design: .monospaced)).tracking(TextMeasure.monoTracking(ChatMetrics.codeSize)),
                                      w, ChatMetrics.codeBox)
                            }
                            if card.more != nil {
                                let listTop = box.processTop + row.top + ChatMetrics.packHeight * (1 - box.fold.spread)
                                let f = ChatLayout.moreFrame(card, listTop: listTop)
                                let hit = layout.target(at: CGPoint(x: f.midX, y: box.top + f.midY))
                                if hit != .more(card.id) { bad += 1; print("더 보기 자리 어긋남 \(card.id): \(String(describing: hit))") }
                            }
                        }
                    }
                }
            }
            print(bad == 0 ? "맞음 \(Int(width))" : "다름 \(bad)")
        }

        if let path = defaults.string(forKey: "chatdump") {
            var rows: [[String: Any]] = []
            func put(_ c: String, _ y: Double, _ h: Double) { rows.append(["c": c, "y": (y * 100).rounded() / 100, "h": (h * 100).rounded() / 100]) }
            for box in layout.turns {
                put("req", box.top, box.workTop)
                put("work", box.top + box.workTop, box.workHeight)
                if box.open > 0.5 {
                    for row in box.rows {
                        let y = box.top + box.processTop + row.top
                        switch row.content {
                        case .say: put("say", y, row.height)
                        case .user: put("req reply", y, row.height)
                        case .run(let run):
                            if box.fold.spread < 0.5 { put("pack", y, row.height) }
                            else { for card in run.cards { put(card.step.ok ? "tool" : "tool fail", y + card.top, card.height) } }
                        }
                    }
                }
                if box.turn.answer != nil { put("say answer", box.top + box.answerTop, box.answerHeight) }
            }
            put("END", 0, height)
            if let data = try? JSONSerialization.data(withJSONObject: rows) { try? data.write(to: URL(fileURLWithPath: path)) }
        }
        if let path = defaults.string(forKey: "chatsheet") {
            let sheet = ChatColumn(layout: layout, viewport: height, expanded: { turn in level >= 3 || turn.id == turns.last?.id }, fades: false, endMark: false)
                .frame(width: width, height: height, alignment: .topLeading)
                .offset(x: 40, y: 30)
                .frame(width: width + 160, height: height + 60, alignment: .topLeading)
                .background(Tok.panel)
                .environment(\.colorScheme, scheme ?? .light)
            let renderer = ImageRenderer(content: sheet)
            renderer.scale = 2
            if let image = renderer.nsImage, let tiff = image.tiffRepresentation,
               let bitmap = NSBitmapImageRep(data: tiff), let png = bitmap.representation(using: .png, properties: [:]) {
                try? png.write(to: URL(fileURLWithPath: path))
            }
        }
    }

    private static func write(_ model: ZoomModel, size: CGSize, scale: Double, to path: String) {
        let renderer = ImageRenderer(
            content: ZoomScreen(model: model)
                .frame(width: size.width, height: size.height)
                .environment(\.colorScheme, scheme ?? .dark)
        )
        renderer.scale = scale
        if let image = renderer.nsImage, let tiff = image.tiffRepresentation,
           let bitmap = NSBitmapImageRep(data: tiff), let png = bitmap.representation(using: .png, properties: [:]) {
            try? png.write(to: URL(fileURLWithPath: path))
        }
    }

    var body: some Scene {
        WindowGroup("Apis") {
            ZoomScreen(model: model)
                .preferredColorScheme(Self.scheme)
                .background(WindowTuner())
                .onAppear { WheelInput.shared.attach(model); WindowShot.schedule(model); LiveCheck.run(model); LiveBenchCheck.run(model); SideChatCheck.run(model); SeekCheck.run(model); DogfoodCheck.run(model) }
        }
        .defaultSize(width: 1240, height: 800)
        Window("iPhone·iPad 연결", id: "pair") {
            PairWindow(model: model)
                .preferredColorScheme(Self.scheme)
        }
        .windowResizability(.contentSize)
        .windowStyle(.hiddenTitleBar)
        .commands {
            CommandGroup(replacing: .newItem) {
                Button("새 티켓") { model.newTicket() }
                    .keyboardShortcut("n", modifiers: .command)
                    .disabled(!model.isLive)
                Button("찾기…") { model.finderOpen ? (model.finderOpen = false) : model.openFinder() }
                    .keyboardShortcut("k", modifiers: .command)
                    .disabled(!model.isLive)
                Button("프로젝트 추가…") { model.addProject() }
                    .keyboardShortcut("o", modifiers: .command)
                    .disabled(!model.isLive)
                Divider()
                Button("원격 데몬에 연결…") {
                    if let host = AppTools.ask("원격 데몬에 연결", "SSH로 들어갈 수 있는 호스트의 이름을 적는다(키로 들어가는 호스트). 그 호스트의 데몬(기본 포트 6767)에 붙는다. 다른 포트면 호스트:포트로 적는다.", placeholder: "devbox 또는 devbox:6767") {
                        AppTools.relaunch(remote: host)
                    }
                }
                .disabled(Self.sampleMode)
                Button("이 Mac의 데몬으로") { AppTools.relaunch(remote: nil) }
                    .disabled(AppTools.remoteHost == nil)
                Button("명령줄 도구 설치") { AppTools.tell(AppTools.installCLI()) }
                    .disabled(Self.sampleMode)
                PairMenuButton()
                    .disabled(Self.sampleMode || AppTools.remoteHost != nil)
            }
            CommandGroup(after: .pasteboard) {
                Divider()
                Button("마지막 답 복사") { model.copyLastAnswer() }
                    .keyboardShortcut("c", modifiers: [.command, .shift])
                    .disabled(!model.isLive)
                Button("이 티켓의 대화 복사") { model.copyTranscript() }
                    .disabled(!model.isLive)
            }
            CommandMenu("확대 단계") {
                Button("확대") { model.step(1) }
                    .keyboardShortcut("=", modifiers: .command)
                Button("축소") { model.step(-1) }
                    .keyboardShortcut("-", modifiers: .command)
                Divider()
                Button("칸반") { model.snap(to: 0) }
                    .keyboardShortcut("0", modifiers: .command)
                Button("대화") { model.snap(to: 1) }
                    .keyboardShortcut("1", modifiers: .command)
                Button("사이에 한 말") { model.snap(to: 2) }
                    .keyboardShortcut("2", modifiers: .command)
                Button("과정 전부") { model.snap(to: 3) }
                    .keyboardShortcut("3", modifiers: .command)
                Divider()
                Button(model.railMini ? "대화 줄 펴기" : "대화 줄 접기(작업대 넓게)") { model.railMini.toggle() }
                    .keyboardShortcut("\\", modifiers: .command)
                Button("칸반 보기 예시") { model.boardDemo() }.disabled(model.isLive)
                Button("새 턴 다시 보기") { model.startLive() }.disabled(model.isLive)
                    .keyboardShortcut("r", modifiers: .command)
                // 입력 영역 시안의 「허가 보기」, 「결정 보기」: 전달한 뒤 일하다 받침에서 묻는다
                Button("실행 허가 묻기 예시") { model.demoAsk([ZoomModel.permAsk]) }.disabled(model.isLive)
                Button("결정 묻기 예시") { model.demoAsk(ZoomModel.pickAsks) }.disabled(model.isLive)
            }
        }
    }
}
