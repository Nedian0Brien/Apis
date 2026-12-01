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
        #if !APIS_DEMO
        return false
        #endif
        let d = UserDefaults.standard
        return d.bool(forKey: "sample") || ["snapshot", "film", "livefilm", "marksheet", "chatsheet", "chatdump", "docksheet", "docktest",
                                            "boardtest", "benchcheck", "eventcheck", "bench", "ticket"].contains { d.string(forKey: $0) != nil }
    }()

    /// 실행 인자 `-theme light`나 `-theme dark`로 테마를 고정한다. 없으면 시스템을 따른다.
    static let scheme: ColorScheme? = {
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
        #if APIS_DEMO
        Self.runDesignChecks(model: model, defaults: defaults)
        #endif
    }

    static func write(_ model: ZoomModel, size: CGSize, scale: Double, to path: String) {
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
                #if APIS_DEMO
                Button("칸반 보기 예시") { model.boardDemo() }.disabled(model.isLive)
                Button("새 턴 다시 보기") { model.startDemo() }.disabled(model.isLive)
                    .keyboardShortcut("r", modifiers: .command)
                // 입력 영역 시안의 「허가 보기」, 「결정 보기」: 전달한 뒤 일하다 받침에서 묻는다
                Button("실행 허가 묻기 예시") { model.demoAsk([ZoomModel.permAsk]) }.disabled(model.isLive)
                Button("결정 묻기 예시") { model.demoAsk(ZoomModel.pickAsks) }.disabled(model.isLive)
                #endif
            }
        }
    }
}
