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

    // 테마는 `AppTheme`이 앱 전체에 건다(`-theme light|dark` 실행 인자, 설정의 테마).

    /// 앱이 띄운 데몬(또는 `-daemon ws://…`, `-ssh 호스트`로 정한 데몬)에 붙는다.
    init() {
        let defaults = UserDefaults.standard
        // `-installcli YES`: 명령줄 도구를 설치하고 결과를 찍은 뒤 끝낸다
        if defaults.bool(forKey: "installcli") {
            print(MainActor.assumeIsolated { AppTools.installCLI() })
            exit(0)
        }
        let external = defaults.string(forKey: "daemon").flatMap(URL.init(string:))
            ?? defaults.string(forKey: "ssh").map { AppTools.startTunnel($0) }
        let store = AgentStore(url: external ?? DaemonHost.shared.url)
        model = ZoomModel(live: LiveLink(store: store))
        if external == nil { Task { @MainActor in await DaemonHost.shared.ensureRunning() } }
        Updater.shared.running = { store.agents.values.filter { $0.snapshot.status == "running" }.count }
        Updater.shared.start()
    }

    var body: some Scene {
        WindowGroup("Apis") {
            ZoomScreen(model: model)
                .background(WindowTuner())
                .onAppear { AppTheme.apply(); WheelInput.shared.attach(model); WindowShot.schedule(model); LiveCheck.run(model); LiveBenchCheck.run(model); SideChatCheck.run(model); SeekCheck.run(model); DogfoodCheck.run(model); ParityCheck.run(model); PerfCheck.run(model); PerfReplay.run(model); TypeCheck.run(model) }
        }
        .defaultSize(width: 1240, height: 800)
        // 제목 줄은 앱이 그린다(WindowTuner가 신호등을 그 자리로 옮긴다). 시스템 제목 막대의 바탕이 위를 흐리게 덮지 않게 숨긴다
        .windowStyle(.hiddenTitleBar)
        Window("iPhone·iPad 연결", id: "pair") {
            PairWindow(model: model)
        }
        .windowResizability(.contentSize)
        .windowStyle(.hiddenTitleBar)
        .commands {
            CommandGroup(after: .appInfo) {
                Button("업데이트 확인…") { Task { await Updater.shared.check(manual: true) } }
            }
            CommandGroup(replacing: .appSettings) {
                Button("설정…") { model.settingsOpen = true }
                    .keyboardShortcut(",", modifiers: .command)
            }
            CommandGroup(replacing: .newItem) {
                Button("새 티켓") { model.newTicket() }
                    .keyboardShortcut("n", modifiers: .command)
                Button("찾기…") { model.finderOpen ? (model.finderOpen = false) : model.openFinder() }
                    .keyboardShortcut("k", modifiers: .command)
                Button("프로젝트 추가…") { model.addProject() }
                    .keyboardShortcut("o", modifiers: .command)
                Divider()
                Button("원격 데몬에 연결…") {
                    if let host = AppTools.ask("원격 데몬에 연결", "SSH로 들어갈 수 있는 호스트의 이름을 적는다(키로 들어가는 호스트). 그 호스트의 데몬(기본 포트 6767)에 붙는다. 다른 포트면 호스트:포트로 적는다.", placeholder: "devbox 또는 devbox:6767") {
                        AppTools.relaunch(remote: host)
                    }
                }
                Button("이 Mac의 데몬으로") { AppTools.relaunch(remote: nil) }
                    .disabled(AppTools.remoteHost == nil)
                Button("데몬 다시 시작") {
                    if AppTools.choose("데몬을 다시 시작할까요?", "일하던 티켓은 멈추고, 데몬이 다시 뜬 뒤 이어서 시킬 수 있다.", buttons: ["다시 시작", "취소"]) == "다시 시작" {
                        Task { await DaemonHost.shared.restart() }
                    }
                }
                .disabled(AppTools.remoteHost != nil || UserDefaults.standard.string(forKey: "daemon") != nil)
                Button("데몬 로그 보기") { DaemonHost.shared.openLog() }
                Button("명령줄 도구 설치") { AppTools.tell(AppTools.installCLI()) }
                PairMenuButton()
                    .disabled(AppTools.remoteHost != nil)
            }
            CommandGroup(after: .pasteboard) {
                Divider()
                Button("마지막 답 복사") { model.copyLastAnswer() }
                    .keyboardShortcut("c", modifiers: [.command, .shift])
                Button("이 티켓의 대화 복사") { model.copyTranscript() }
                Divider()
                Button("파일 붙이기…") { model.chooseAttachments() }
                    .keyboardShortcut("a", modifiers: [.command, .shift])
                Button("하던 일 멈추기") { model.halt() }
                    .keyboardShortcut(".", modifiers: .command)
                    .disabled(model.zoom < 0.5 || !model.dock.working)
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
            }
        }
    }
}
