import AppKit
import ApisSync
import SwiftUI

/// 클릭으로 정한 턴 하나의 접힘 상태. 0.18초 동안 `from`에서 `to`로 간다.
/// 값을 프레임마다 고쳐 쓰지 않고 시각의 함수로 둔다. 화면이 그려지는 때의 시각으로 계산하면 화면 주사와 어긋나지 않는다.
struct FoldPin: Equatable {
    var from: Fold
    var to: Fold
    var start: Date

    static func settled(_ value: Fold) -> FoldPin { FoldPin(from: value, to: value, start: .distantPast) }

    /// 지금 보이는 모습에서 목표의 모습으로 가는 움직임.
    /// 접혀 있는 동안에는 도구가 묶였는지 풀렸는지 보이지 않으므로, 펼칠 모습에 미리 맞춰 두어 펼치는 동안 줄이 움직이지 않게 한다.
    /// 접을 때도 도구를 그대로 둔 채 접는다.
    static func move(from shown: Fold, to goal: Fold, at now: Date) -> FoldPin {
        var from = shown, to = goal
        if from.open < 0.001 { from.spread = to.spread }
        if to.open < 0.001 { to.spread = from.spread }
        return FoldPin(from: from, to: to, start: now)
    }

    func done(at now: Date) -> Bool { now.timeIntervalSince(start) >= ChatMetrics.foldDuration }

    func value(at now: Date) -> Fold {
        let t = ChatMetrics.foldCurve.value(at: clamp01(now.timeIntervalSince(start) / ChatMetrics.foldDuration))
        return Fold(open: lerp(from.open, to.open, t), spread: lerp(from.spread, to.spread, t))
    }
}

/// 확대 값 하나가 화면 전체의 기준을 정한다. 0은 칸반, 1은 대화, 2는 사이에 한 말, 3은 과정 전부다.
/// 대화에서는 과정이 접혀 있고, 사이에 한 말에서는 말과 묶은 도구가, 과정 전부에서는 도구가 한 줄씩 보인다.
/// 턴마다 클릭으로 접고 펼친 상태가 그 기준 위에 얹힌다.
@MainActor
@Observable
final class ZoomModel {
    /// 목록에서 어느 턴을 화면의 어느 높이에 붙들어 둘지. 접고 펼치거나 확대하는 동안 그 턴이 제자리에 머문다.
    enum ScrollAnchor {
        /// 목록의 끝이 보이게 둔다. 티켓에 처음 들어왔을 때의 상태다.
        case bottom
        /// 그 턴의 위쪽 끝을 목록 창의 위에서 y만큼 떨어진 곳에 둔다.
        case turn(id: String, y: Double)
    }

    var zoom: Double = 0
    var ticketID = ""
    /// 클릭으로 접거나 펼친 턴. 여기 없는 턴은 확대 단계의 기준을 따른다.
    var pins: [String: FoldPin] = [:]
    /// 접고 펼치는 움직임이 진행 중인지. 참인 동안 화면이 프레임마다 다시 그린다.
    var folding = false
    /// 포인터가 올라가 있는 자리(작업 줄, 꺾쇠, 카드의 「더 보기」).
    var hovered: ChatTarget?
    /// 내용을 다 펼친 도구 카드(시안의 `data-full`). 「더 보기」로 켜고 「줄이기」로 끈다.
    var fullCards: Set<String> = []
    var anchor: ScrollAnchor = .bottom
    /// 실행 인자 `-zoom`으로 값을 고정했는지. 고정하면 핀치나 휠을 놓아도 정수 단계로 붙지 않는다.
    var pinned = false
    /// 창 틀: 사이드바와 오른쪽 칸을 열었는지, 오른쪽 칸에서 고른 탭, 사이드바를 상태별로 묶는지.
    var sidebarShown = true
    var rightShown = true
    /// 오른쪽 칸의 배치(`PaneLayout.swift`). 처음에는 세션 정보 하나
    var panes: PaneNode = ZoomModel.loadPanes()
    var focusedGroup = UUID()
    /// 작업대 칸이 그려진 자리(창 좌표). 작업대가 보이지 않으면 nil
    var benchFrame: CGRect?
    /// 끌고 있는 탭과 놓일 자리(intent_panes-drag)
    var paneDrag: PaneDragState?
    /// 커진 마크가 나오는 자리(창 좌표의 마크 상자). nil이면 대화 받침의 레일 마크에서 나온다
    var overlayFrom: CGRect?
    /// 커진 마크를 연 모델 칩(열린 동안 눌린 칩을 그 자리 흐림 위에 얹는다)
    var overlayChip: ChipSpot?
    /// 커진 마크를 닫아 달라는 요청(눌린 칩을 다시 눌렀다). 커진 마크가 닫는 움직임을 맡는다
    var overlayCloseTick = 0
    /// 오른쪽 칸에서 떼어 내 따로 띄운 창의 종류
    var detachedPanes: [String] = []
    /// 끌어서 정한 오른쪽 칸의 폭(nil이면 담긴 것에 맞춘다)
    var rightWidthPref: Double? = UserDefaults.standard.object(forKey: "rightWidth") as? Double
    /// 대화 창 내용의 크기(탭을 창 밖으로 끌었는지 가린다)
    @ObservationIgnored var winSize: CGSize = .zero
    /// 칸반 받침과 새 티켓 화면의 마크 자리(모델 칩을 누르면 그 마크가 커진다)
    @ObservationIgnored var markRects: [String: CGRect] = [:]
    /// 칸 몸통·머리줄·탭의 자리(창 좌표). 끄는 동안 놓일 자리를 찾는 데만 쓴다
    @ObservationIgnored var paneBodyRects: [UUID: CGRect] = [:]
    @ObservationIgnored var paneBarRects: [UUID: CGRect] = [:]
    @ObservationIgnored var paneTabRects: [String: CGRect] = [:]
    var groupByState = false
    /// 대화 줄을 접어 작업대를 넓게 쓴다
    var railMini = false
    /// 확대 0단계에서 칸반을 보는지. 아니면 새 티켓 화면(앱의 첫 화면)을 본다(사용자 결정 2026-12-06: 칸반은 고를 수 있는 뷰 하나)
    var boardView = false
    /// 첫 실행 안내는 판의 자리들을 짚으므로 그동안은 칸반을 보인다
    var boardShown: Bool { boardView || guide != nil }
    /// 새 티켓 화면에서 시켰고 티켓이 만들어지기를 기다리는 중(가운데 마크가 일할 채비를 한다). 만들어지면 그 대화로 들어간다
    var homeSending = false
    /// 새 티켓 화면에서 대화로 들어가는 중: 가운데 마크가 대화의 마크 자리로 날아간다(WindowView의 HomeFlight)
    var homeFlight = false
    var homeFlying: Bool { homeFlight && zoom < 0.999 }
    // 칸반(KanbanModel.swift)
    var boardTickets: [TicketRow] = []
    var boardDock: DockState = { var d = DockState(); d.question = "무엇을 할까요?"; return d }()
    var boardBorn: [String: Double] = [:]
    var boardHops: [String: Int] = [:]
    var boardAppHops = 0
    var boardSpark: (name: String, at: Double)?
    var boardMoves: [String: (from: CGRect, at: Double)] = [:]
    var boardSize = CGSize(width: 1240, height: 800)
    var boardBusyUntil = 0.0
    @ObservationIgnored var boardRun = 0
    /// 작업대(무한 캔버스)
    /// 티켓마다의 작업대
    @ObservationIgnored var benches: [String: BenchModel] = [:]
    var bench: BenchModel {
        if let b = benches[ticketID] { return b }
        let b = BenchModel()
        benches[ticketID] = b
        return b
    }
    /// 데몬에 붙은 다리
    @ObservationIgnored let live: LiveLink
    /// 데몬이 돌려준 오류(잠시 보인다)
    var liveMessage: String?
    /// 오른쪽 칸의 탭에서 짚은 것(티켓마다)과 요청과 함께 보낸 것(티켓, 턴마다)
    var livePicks: [String: [LivePick]] = [:]
    /// 판 아래 받침에 붙인 그림(새 티켓과 함께 간다)
    var boardImages: [BoardImage] = []
    /// 찾기 창(⌘K)
    var finderOpen = false
    var finderQuery = ""
    var finderSessions: [FinderItem] = []
    /// 다른 도구의 세션을 불러오는 중이거나 불러오지 못한 이유
    var finderSessionsLoading = false
    var finderSessionsError: String?
    /// 대화 내용에 찾는 말이 든 티켓(티켓 id → 자리 수)
    var finderMatches: [String: Int] = [:]
    var finderSearching = false
    /// 닫은 티켓 오류(같은 오류는 다시 띄우지 않는다)
    var dismissedProblem: String?
    /// 입력칸의 `@` 뒤 글로 찾은 레포 파일(받침 위 작은 목록). nil이면 목록이 없다
    var mention: MentionState?
    /// 「이 대화를 이어받는 새 티켓」: 판 아래에서 다음에 시키는 새 티켓이 이 티켓의 대화를 함께 받는다
    var pendingFork: String?
    @ObservationIgnored var mentionTask: Task<Void, Never>?
    /// 연 티켓에서 고른 값(데몬이 새 값을 알려 오기 전까지 보인다)
    var ticketPicks: [String: [String: String]] = [:]
    @ObservationIgnored var finderSearchTask: Task<Void, Never>?
    var sentPicks: [String: [Int: [CtxLine]]] = [:]
    /// 티켓마다 에이전트가 쓸 수 있는 명령(이름, 설명)
    var liveCommands: [String: [(String, String)]] = [:]
    /// 티켓마다 쓰던 글과 쌓인 말
    @ObservationIgnored var liveDrafts: [String: (text: String, queue: [DockState.Item])] = [:]
    @ObservationIgnored var previousTicket: String?
    @ObservationIgnored var draftsLoaded = false

    /// 티켓 목록(데몬의 에이전트)
    var tickets: [Ticket] = []
    @ObservationIgnored private var pinchBase: Double?
    @ObservationIgnored private var animation: Task<Void, Never>?
    @ObservationIgnored var goal = 0.0
    @ObservationIgnored private var velocity = 0.0
    /// 마지막으로 향한 확대 단계. 단계가 바뀌면 턴마다 접고 펼친 것을 기본으로 되돌린다.
    @ObservationIgnored var level = 0.0
    @ObservationIgnored private var foldTimer: Task<Void, Never>?
    @ObservationIgnored private var wheelStart: Double?
    @ObservationIgnored private var wheelTarget = 0.0
    @ObservationIgnored private var wheelEased = false
    @ObservationIgnored private var wheelIdle: Task<Void, Never>?

    init(live: LiveLink) {
        let defaults = UserDefaults.standard
        self.live = live
        boardDock.model = "새 티켓"
        settings["model"] = "Opus 5.5"
        settings["effort"] = "보통"
        // 설정의 「새 티켓」 기본값
        if let saved = defaults.dictionary(forKey: "ticketDefaults") as? [String: String] { for (k, v) in saved { settings[k] = v } }
        boardDock.captionRest = ""
        goal = zoom
        level = zoom.rounded()
        // 예전 저장값(`right`)은 숨김 여부만 이어받는다. 고른 탭은 이제 칸 배치(`rightLayout`)가 맡는다
        if defaults.string(forKey: "right") == "none" { rightShown = false }
        // `-shotlayout <배치>`: 확인용 배치(저장하지 않는다)
        if let spec = defaults.string(forKey: "shotlayout") { Self.panesPinned = true; panes = Self.panes(spec: spec) }
        focusedGroup = panes.groups[0].id
        Task { @MainActor [weak self] in self.map { live.attach($0) } }
    }

    var ticket: Ticket { tickets.first { $0.id == ticketID } ?? tickets.first ?? .empty }


    /// 티켓이 놓인 열과 줄.

    // MARK: 채팅의 자리

    /// 이벤트를 처리할 때의 시각.
    var clock: Date { .now }

    /// 화면을 그릴 시각. 움직이지 않을 때는 먼 미래를 주어 모든 값이 끝난 자리에 있게 한다.
    /// 멈춘 `TimelineView`가 건네는 시각은 움직임이 끝나기 직전의 것일 수 있다.
    func frame(_ date: Date) -> Date { folding || dockBusy || benchBusy || boardBusy ? date : .distantFuture }
    /// 작업대에 움직임(카메라가 미끄러짐, 끌기)이 남아 있는지
    var benchBusy: Bool { bench.busyUntil > 0 }

    /// 지금 티켓의 턴들
    func turns(at now: Date) -> [Turn] { ticket.turns }

    /// 줄이 나타나는 움직임: 데몬에서 막 온 턴·걸음·답이 놓인 시각.
    func motion(at now: Date) -> ChatMotion? {
        var m = ChatMotion(now: now.timeIntervalSinceReferenceDate)
        m.born = bornAt
        m.landed = landedAt
        return m.born.isEmpty ? nil : m
    }

    /// 그 시각의 받침: 재생 중이면 시각표의 받침, 아니면 사람이 다루는 받침.
    func dockState(at now: Date) -> DockState {
        var d = dock
        d.attached = hasAttachments
        d.atts = picks.compactMap { p in p.image == nil ? nil : DockAtt(id: "img:" + p.id.uuidString, image: true, name: p.line.text) }
            + d.files.map(DockAtt.file)
        return d
    }

    /// 판 아래 받침: 붙인 그림과 파일이 글 위 꼬리표로 선다
    var boardDockShown: DockState {
        var d = boardDock
        d.atts = boardImages.map { DockAtt(id: "img:" + $0.id.uuidString, image: true, name: $0.name) } + d.files.map(DockAtt.file)
        // 새 티켓 화면: 판 위 경계에 걸친 마크 아래로 글이 들어가지 않게 첫 줄을 내린다
        if !boardShown { d.headroom = NewTicketLayer.overlap - 4 }
        return d
    }

    /// 티켓 받침에 글 없이도 보낼 것(그림, 파일, 짚은 것)이 붙어 있는지
    var hasAttachments: Bool { !dock.files.isEmpty || !picks.isEmpty }

    // MARK: 받침(입력 영역)

    var dock = DockState() {
        // 일하는 동안 마크는 받침을 떠나 대화 줄의 지금 쓰는 자리로 간다(허가나 결정을 물을 때는 받침으로 돌아온다)
        didSet {
            if Self.markAway(dock) != Self.markAway(oldValue) { markSwitched() }
            if dock.trayShown != oldValue.trayShown || dock.working != oldValue.working { dockShifted() }
        }
    }
    /// 받침 자리의 높이가 옮겨 가는 중이면 출발한 높이와 시각, 마지막으로 그린 높이
    /// 레일 마크의 몸짓 상태: 받침과 대화 줄을 오가도 한 마크로 이어진다
    @ObservationIgnored let railHolder = CreatureView.Holder()
    @ObservationIgnored var dockShiftFrom: Double?
    @ObservationIgnored var dockShiftAt = -100.0
    @ObservationIgnored var dockHeightShown: Double?
    /// 마크가 받침을 떠나 대화 줄에 있는지와 마지막으로 오간 시각
    var markAway = false
    @ObservationIgnored var markSwitchAt = -100.0
    /// 대화 줄에서 마지막으로 그린 마크의 자리(대화 칸 좌표). 돌아올 때 여기서 출발한다
    @ObservationIgnored var markLastY: Double?
    var bornAt: [String: Double] = [:]
    /// 놓인 도구가 끝난 시각(육각형이 닫히고 결과가 나타난다)
    var landedAt: [String: Double] = [:]
    /// 설정이 본문 자리에 펼쳐져 있는지(사이드바의 다른 것을 누르면 닫힌다)
    var settingsOpen = false { didSet { if settingsOpen { schedulesOpen = false } } }
    /// 예약 작업 화면(사이드바 「예약 작업」): 설정과 같은 자리에 펼쳐진다
    var schedulesOpen = false { didSet { if schedulesOpen { settingsOpen = false } } }
    /// 고른 프로젝트 폴더의 이름(앱 설정의 `projects`). 바꾼 곳이 `reloadProjects()`로 알린다
    var savedProjects = KanbanLayout.saved
    /// 새 티켓이 일할 폴더 경로(`LiveLink.targetProject`를 화면 갱신용으로 비춘다)
    var targetProject: String?
    func reloadProjects() { savedProjects = KanbanLayout.saved }
    /// 첫 실행 안내(처음 여는 사람에게만). 마치면 nil
    var guide: Guide?
    /// 안내가 짚는 자리의 창 좌표(사이드바, 판, 받침, 프로젝트, 설정)
    @ObservationIgnored var guideRects: [String: CGRect] = [:]
    /// 설정에서 펼쳐 둔 고르는 줄
    var settingsPick: String?
    /// 받침에서 묻고 있는 워크트리 끝맺기(티켓, 상태)
    @ObservationIgnored var pendingMerge: (String, AgentStore.WorktreeStatus)?
    /// 받침이 움직이는 동안(그리기, 감기, 쌓인 것) 화면이 프레임마다 다시 그린다
    var dockBusy = false
    /// 레일 마크: 끝낸 뒤 「마침」을 보이는 때, 삼킨 횟수, 놓인 줄의 수, 포인터의 자리(마크 가운데에서), 잠
    var doneUntil = 0.0
    var gulps = 0
    var landings = 0
    var railPointer: CGSize?
    var asleep = false
    var hops = 0
    /// 받침에 글자가 들어온 횟수(레일 마크가 글자마다 끄덕인다)
    var keystrokes = 0
    /// 커진 마크에서 고른 값: 모델 프로바이더, 모델, 생각 깊이, 속도, 권한
    var settings: [String: String] = ["provider": "Claude Code", "model": "Fable 5.2", "effort": "높음", "speed": "표준", "perm": "고칠 때 묻지 않음"]
    /// 마크를 눌러 커진 마크(여섯 면)가 열려 있는지와 처음 고를 면
    var overlayOpen = false
    var overlayKey: String?
    /// 채우는 자리로 가라는 신호(마이크, 받침이 나올 때)
    var focusTick = 0
    @ObservationIgnored var dockRun = 0
    @ObservationIgnored var dockBusyUntil = 0.0
    @ObservationIgnored var dockBusyTask: Task<Void, Never>?
    /// 대화 줄에 새로 놓인 줄이 움직이는 중(대화 줄만 프레임마다 다시 그린다)
    var chatMoving = false
    @ObservationIgnored var chatBusyUntil = 0.0
    @ObservationIgnored var chatBusyTask: Task<Void, Never>?
    @ObservationIgnored var stirredAt = Date.now.timeIntervalSinceReferenceDate
    @ObservationIgnored var asks: [AskSpec] = []
    @ObservationIgnored var askedOne = 0
    @ObservationIgnored var askedAll = 0
    @ObservationIgnored var nextItem = 1

    var now: Double { clock.timeIntervalSinceReferenceDate }

    /// 다음 요청에 함께 전해질 것: 오른쪽 칸의 탭에서 짚은 것(작업대는 고정한 판, 6단계).
    func pendingLines(_ size: CGSize, at now: Date) -> [CtxLine] {
        // 탭에서 짚은 것과(어느 탭이든) 작업대에서 짚은 것(작업대 탭일 때)
        // 붙인 그림은 받침 안의 꼬리표로 서므로 여기에는 짚은 글만
        picks.filter { $0.image == nil }.map(\.line) + (paneVisible("bench") ? benchPending(size, at: now) : [])
    }

    /// 창의 자리(사이드바, 대화 칸, 오른쪽 칸).
    func metrics(_ size: CGSize) -> WindowMetrics { WindowMetrics(size: size, sidebar: sidebarShown, right: rightShown, mini: railMini, rightW: rightWidthWant) }

    /// 오른쪽 칸의 폭: 끌어서 정한 폭이 있으면 그 폭, 없으면 담긴 것에 맞춘다.
    /// 세션 정보·사이드 채팅처럼 좁은 것만 있으면 400, 작업대·브라우저·변경·파일·터미널이 있거나 좌우로 나눴으면 대화 칸 뒤의 남는 자리 전부(nil)
    var rightWidthWant: Double? {
        if let rightWidthPref { return rightWidthPref }
        let wide: Set<String> = ["bench", "browser", "changes", "files", "term"]
        if panes.kinds.contains(where: wide.contains) { return nil }
        if case .split(_, .h, _, _, _) = panes { return nil }
        return 400
    }

    func saveRightWidth() {
        if let rightWidthPref { UserDefaults.standard.set(rightWidthPref, forKey: "rightWidth") } else { UserDefaults.standard.removeObject(forKey: "rightWidth") }
    }

    /// 사이드바의 티켓: 지금 보는 티켓은 받침의 상태(묻는 중, 일하는 중, 쉬는 중)와 그 장면의 한 줄을 따른다.
    var ticketRows: [TicketRow] {
        boardTickets
    }

    /// 받침의 높이와 목록 창의 높이: 기둥 위쪽 끝(제목 줄 44 + 18)부터 받침 위까지. 받침 아래에는 여백 18이 있다.
    /// 일하는 동안(받침이 들어가 있을 때)은 쉬는 받침의 높이에 `workLift`를 더한 자리를 비워 둔다: 대화 줄이 받침 자리보다 살짝 위에서 끝나고,
    /// 일을 마쳐 받침이 나오면 그만큼 내려온다. 받침이 들고 날 때는 높이가 0.75초 --glide로 옮겨 간다(마크가 오가는 시간과 같다).
    func dockHeight(_ size: CGSize) -> Double {
        let w = metrics(size).columnWidth
        let s = dockState(at: clock)
        let target: Double
        if !s.trayShown {
            // 받침이 들어가 있는 동안(일하는 중, 마친 뒤 받침이 나오기 전)도 받침 자리는 비워 둔다
            var idle = DockState(); idle.atts = s.atts
            target = DockView<EmptyView, EmptyView>.height(idle, width: w) + (s.working ? Self.workLift : 0)
        } else {
            target = DockView<EmptyView, EmptyView>.height(s, width: w)
        }
        var h = target
        if let from = dockShiftFrom {
            let k = clamp01((now - dockShiftAt) / MarkSpot.glide)
            if k < 1 { h = from + (target - from) * ChatMotion.glide(k) } else { dockShiftFrom = nil }
        }
        dockHeightShown = h
        return h
    }
    /// 일하는 동안 대화 줄의 끝을 받침 자리보다 띄우는 높이
    static let workLift = 22.0

    /// 받침이 들거나 났다: 지금 보이는 높이에서 새 높이로 옮겨 가기 시작한다
    func dockShifted() {
        dockShiftFrom = dockHeightShown
        dockShiftAt = now
        busy(MarkSpot.glide + 0.05)
        chatBusy(MarkSpot.glide + 0.05)
    }
    func viewport(_ size: CGSize) -> Double {
        max(0, size.height - metrics(size).columnTop - dockHeight(size) - WindowMetrics.dockBottom)
    }

    /// 확대 값이 정하는 기준의 모습. 1에서 접힘, 2에서 사이에 한 말, 3에서 과정 전부이고 그 사이를 잇는다.
    private var base: Fold { Fold(open: smooth(zoom - 1), spread: smooth(zoom - 2)) }

    /// 확대 단계가 멎었을 때의 기준.
    private static func base(at level: Double) -> Fold {
        level >= 3 ? .full : level >= 2 ? .packed : Fold(open: 0, spread: 0)
    }

    /// 턴의 과정이 펼쳐진 정도. 클릭으로 정한 턴은 그 값을, 아니면 확대 단계의 기준을 따른다.
    func fold(of turn: Turn, at now: Date) -> Fold {
        if let pin = pins[turn.id] { return pin.value(at: now) }
        return base
    }

    /// 턴이 전부 펼쳐진 쪽으로 향하고 있는지. 작업 줄의 "접기"와 "펼치기"를 정한다.
    func expanded(_ turn: Turn) -> Bool {
        if let pin = pins[turn.id] { return pin.to.near(.full) }
        return zoom > 2.5
    }

    func layout(in size: CGSize, at now: Date) -> ChatLayout {
        Perf.measure({ Perf.layouts += 1; Perf.layoutSeconds += $0 }) { layoutNow(in: size, at: now) }
    }

    private func layoutNow(in size: CGSize, at now: Date) -> ChatLayout {
        let turns = turns(at: now)
        return ChatLayout.make(
            turns: turns, folds: turns.map { fold(of: $0, at: now) },
            width: metrics(size).columnWidth, full: fullCards, expanded: turns.map { expanded($0) },
            motion: motion(at: now), tight: metrics(size).tight, pending: pendingLines(size, at: now)
        )
    }

    /// 붙들어 둔 턴이 제자리에 오도록 하는 스크롤 값.
    /// 턴을 붙든 동안에는 목록의 끝을 넘어도 그대로 둔다. 아래쪽 턴을 접어 목록이 짧아져도 누른 작업 줄이 포인터 아래에 머문다.
    /// 끝을 넘은 만큼은 로고 아래의 빈 자리로 보이고, 목록을 위로 올리면 줄어든다.
    func scroll(for layout: ChatLayout, viewport: Double) -> Double {
        switch anchor {
        case .bottom:
            // 목록이 창보다 짧으면 받침 쪽(아래)에 붙는다(시안 .scroll{justify-content:flex-end})
            return layout.height - viewport
        case .turn(let id, let y):
            let top = layout.turns.first { $0.id == id }?.top ?? 0
            return max(0, top - y)
        }
    }

    /// 창 안의 한 점(왼쪽 위가 원점)을 목록 안의 점으로 바꾼다. 목록 창 밖이면 nil이다.
    private func listPoint(_ point: CGPoint, in size: CGSize, layout: ChatLayout) -> CGPoint? {
        let viewport = viewport(size)
        let m = metrics(size)
        let local = CGPoint(x: point.x - m.columnX, y: point.y - m.columnTop)
        guard local.y >= 0, local.y <= viewport else { return nil }
        return CGPoint(x: local.x, y: local.y + scroll(for: layout, viewport: viewport))
    }

    /// 창 안의 한 점 아래에 있는 턴과, 그 턴의 위쪽 끝이 목록 창에서 놓인 높이.
    private func turn(at point: CGPoint, in size: CGSize) -> (id: String, y: Double)? {
        let layout = layout(in: size, at: clock)
        guard let local = listPoint(point, in: size, layout: layout),
              let box = layout.turn(at: local) else { return nil }
        return (box.id, box.top - scroll(for: layout, viewport: viewport(size)))
    }

    /// 창 안의 한 점 아래에서 누를 수 있는 것.
    private func target(at point: CGPoint, in size: CGSize) -> ChatTarget? {
        let layout = layout(in: size, at: clock)
        guard let local = listPoint(point, in: size, layout: layout) else { return nil }
        return layout.target(at: local)
    }

    // MARK: 고르기

    func open(_ id: String) {
        select(ticket: id)
        snap(to: 1)
    }

    /// 칸반에서 티켓으로 들어갈 때 부른다. 같은 티켓에 다시 들어가도 접고 펼친 상태와 스크롤이 처음으로 돌아간다.
    func select(ticket id: String) {
        guard tickets.contains(where: { $0.id == id }) else { return }
        settingsOpen = false
        schedulesOpen = false
        ticketID = id
        resetFolding()
        // 쓰던 글과 쌓인 말은 티켓마다 남긴다
        loadDrafts()
        if let prev = previousTicket, prev != id { liveDrafts[prev] = (dock.text, dock.queue.filter { $0.goneAt == nil }) }
        previousTicket = id
        dockRun += 1
        dock = DockState()
        if let d = liveDrafts.removeValue(forKey: id) { dock.text = d.text; dock.queue = d.queue }
        saveDrafts()
        // 다른 티켓의 자리에서 미끄러져 오지 않게 한다
        markSwitchAt = -100; markLastY = nil
        live.open(id)
    }

    /// 지금 보는 티켓의 이름
    var currentName: String { ticket.title }

    /// 칸반 카드나 사이드바 줄을 눌렀다: 그 티켓으로 가고, 칸반이면 들어간다.
    func open(ticketNamed name: String) {
        guard let t = tickets.first(where: { $0.title == name }) else { return }
        settingsOpen = false
        schedulesOpen = false
        if t.id != ticketID { select(ticket: t.id) }
        if zoom < 0.5 { snap(to: 1) }
    }

    /// 티켓에 들어왔을 때의 상태: 마지막 턴만 펼치고 그 위는 접는다. 목록의 끝이 보이게 둔다.
    func resetFolding() {
        foldTimer?.cancel()
        foldTimer = nil
        folding = false
        pins = ticket.turns.last.map { [$0.id: .settled(.full)] } ?? [:]
        if case .turn = anchor, UserDefaults.standard.string(forKey: "scroll") == "top" { return }
        anchor = .bottom
    }

    /// 채팅에서 누른 자리를 받는다. 작업 줄을 눌렀으면 그 턴의 과정을 접거나 펼친다.
    func clicked(at point: CGPoint, in size: CGSize) {
        // 티켓을 눌러 들어오는 중의 클릭은 턴에 쓰지 않는다. 대화 줄을 접은 동안(작업대 넓게)에는 보이는 턴이 없다.
        guard zoom > 0.98, animation == nil, !metrics(size).mini else { return }
        // 대화 칸 밖(오른쪽 칸, 사이드바)의 누르기는 대화 줄에 쓰지 않는다
        let m = metrics(size)
        guard point.x >= m.sideW, point.x < m.sideW + m.talkW, point.y > WindowMetrics.top else { return }
        switch target(at: point, in: size) {
        case .work(let id), .bracket(let id): toggle(turn: id, in: size)
        case .more(let id): toggleCard(id, at: point, in: size)
        case .jump:
            // 마크가 사람의 글에 체크한 흔적을 누르면 작업대의 그 글로 간다
            if let pane = benchRect(size) {
                let s = bench.state(now: now, size: pane.size)
                if let note = s.checkNote, let it = s.items[note] { benchShow(it.turn, size: pane.size); bench.selected = note }
            }
        case nil:
            // 대화 줄 끝의 전해질 줄(작업대에서 짚은 것)
            let layout = layout(in: size, at: clock)
            if !layout.pending.isEmpty, let lp = listPoint(point, in: size, layout: layout), true {
                let top = layout.pendingTop + 4 + 4 + 18.4 + 3
                let i = Int(floor((lp.y - top) / 27))
                if lp.y >= top, i < layout.pending.count, lp.x >= ChatMetrics.rail, lp.x <= layout.width {
                    // 실제 데몬: 앞쪽은 탭에서 짚은 것(누르면 내려놓는다), 뒤쪽은 작업대에서 짚은 것
                    // 그림은 받침 안의 꼬리표라 여기 줄에는 짚은 글만 있다
                    let texts = picks.filter { $0.image == nil }
                    let tabCount = texts.count
                    if i < tabCount { unattach("img:" + texts[i].id.uuidString) } else if paneVisible("bench") { benchPendingTap(i - tabCount, onIcon: lp.x < ChatMetrics.rail + 22, size: size) }
                    return
                }
            }
            // 턴을 누르면 작업대가 그 턴의 자리로 옮겨 간다(작업대 시안의 show)
            if let pane = benchRect(size), let t = turn(at: point, in: size), let i = turns(at: clock).firstIndex(where: { $0.id == t.id }) {
                benchShow(i, size: pane.size)
            }
        }
    }

    /// 턴을 전부 펼치거나 되돌린다. 전부 펼쳐져 있으면 확대 단계의 모습으로 돌아가고, 단계의 모습이 이미 전부이면 접는다.
    /// 어느 쪽으로 갈지는 지금 보이는 모습이 아니라 향하고 있는 모습으로 정한다.
    /// 누른 턴의 위쪽 끝을 붙들어 두어, 누른 작업 줄이 화면의 같은 높이에 머문다.
    func toggle(turn id: String, in size: CGSize) {
        let now = clock
        let layout = layout(in: size, at: now)
        guard let box = layout.turns.first(where: { $0.id == id }), box.foldable else { return }
        anchor = .turn(id: id, y: box.top - scroll(for: layout, viewport: viewport(size)))
        let home = Self.base(at: level)
        let goal: Fold = expanded(box.turn) ? (home.near(.full) ? .folded : home) : .full
        pins[id] = .move(from: box.fold, to: goal, at: now)
        startFolding()
    }

    /// 카드의 내용을 다 펼치거나 줄인다(「더 보기」, 「줄이기」). 누른 카드가 든 턴을 제자리에 붙들어 둔다.
    func toggleCard(_ id: String, at point: CGPoint, in size: CGSize) {
        if let hit = turn(at: point, in: size) { anchor = .turn(id: hit.id, y: hit.y) }
        if fullCards.contains(id) { fullCards.remove(id) } else { fullCards.insert(id) }
    }

    /// 움직임이 끝날 때까지 화면이 프레임마다 다시 그리게 한다.
    private func startFolding() {
        foldTimer?.cancel()
        folding = true
        foldTimer = Task { [weak self] in
            try? await Task.sleep(for: .seconds(ChatMetrics.foldDuration + 0.05))
            guard !Task.isCancelled else { return }
            self?.folding = false
        }
    }

    /// 포인터가 올라간 자리를 받는다. 채팅 밖이면 nil을 준다.
    func hover(at point: CGPoint?, in size: CGSize) {
        var next: ChatTarget?
        if let point, zoom > 0.98, !metrics(size).mini,
           point.x >= metrics(size).sideW, point.x < metrics(size).sideW + metrics(size).talkW {
            next = target(at: point, in: size)
            // 표시 도구 줄의 밑줄은 작업대가 열려 있을 때만(누르면 작업대로 간다)
            if case .jump = next, benchRect(size) == nil { next = nil }
        }
        if next != hovered { hovered = next }
    }

    /// 확대를 시작할 때 포인터가 가리키는 티켓이나 턴을 기준으로 삼는다. 좌표는 창의 왼쪽 위가 원점이다.
    func anchor(at point: CGPoint, in size: CGSize) {
        if zoom < 0.02 {
            // 칸반에서는 들어갈 수 있는 티켓이 지금 보는 티켓 하나다
        } else if zoom > 0.98, let hit = turn(at: point, in: size) {
            anchor = .turn(id: hit.id, y: hit.y)
        }
    }

    /// ⌘ 없이 굴린 휠: 목록을 올리고 내린다. 받았으면 참을 돌려준다.
    func scrolled(by delta: Double, in size: CGSize) -> Bool {
        guard zoom > 0.98 else { return false }
        let viewport = viewport(size)
        let layout = layout(in: size, at: clock)
        let limit = max(0, layout.height - viewport)
        let current = max(0, scroll(for: layout, viewport: viewport))
        // 턴을 접어 끝을 넘어 있으면 더 내려가지는 않고, 올리는 만큼만 줄어든다. 휠을 굴리는 순간 목록이 튀지 않는다.
        let next = max(0, delta > 0 ? min(current + delta, max(limit, current)) : current + delta)
        if abs(next - limit) < 0.5 {
            anchor = .bottom
        } else if let first = layout.turns.first {
            anchor = .turn(id: first.id, y: -next)
        }
        // 맨 위에서 더 올리면 앞부분을 받아 온다(지금 보던 턴은 제자리에 둔다)
        if next <= 0, delta < 0 { live.loadOlder(ticketID) }
        return true
    }

    // MARK: 핀치

    func pinchChanged(_ magnification: Double, at point: CGPoint, in size: CGSize) {
        if pinchBase == nil {
            if zoom >= 1 { boardView = true }
            stopAnimation()
            anchor(at: point, in: size)
            pinchBase = zoom
        }
        zoom = min(3, max(0, (pinchBase ?? 0) + log2(max(0.05, magnification)) * 1.3))
    }

    func pinchEnded() {
        pinchBase = nil
        if !pinned { snap(to: zoom.rounded()) }
    }

    // MARK: ⌘ + 휠

    /// delta는 확대 단계 단위다. 눈금이 있는 휠은 `eased`로 받아 눈금 사이를 스프링으로 잇는다.
    func wheelChanged(by delta: Double, eased: Bool, at point: CGPoint, in size: CGSize) {
        if wheelStart == nil {
            anchor(at: point, in: size)
            if zoom >= 1 { boardView = true }
            wheelStart = zoom
            wheelTarget = zoom
        }
        wheelTarget = min(3, max(0, wheelTarget + delta))
        wheelEased = eased
        if eased {
            // 붙을 단계가 굴린 쪽으로 더 멀리 있으면 그 단계로 바로 간다. 한 눈금 굴린 뒤 중간에서 머뭇거리지 않는다.
            let level = wheelLevel()
            let moved = wheelTarget - (wheelStart ?? wheelTarget)
            chase(moved > 0 ? max(wheelTarget, level) : moved < 0 ? min(wheelTarget, level) : wheelTarget)
        } else {
            stopAnimation()
            zoom = wheelTarget
        }
        // 눈금이 있는 휠은 끝났다는 신호를 주지 않는다. 잠시 멈추면 끝난 것으로 본다.
        wheelIdle?.cancel()
        wheelIdle = Task { [weak self] in
            try? await Task.sleep(for: .milliseconds(240))
            guard !Task.isCancelled else { return }
            self?.wheelEnded()
        }
    }

    /// 가까운 단계로 붙는다.
    func wheelEnded() {
        wheelIdle?.cancel()
        wheelIdle = nil
        guard wheelStart != nil else { return }
        let level = wheelLevel()
        wheelStart = nil
        if !pinned { snap(to: level) }
    }

    /// 휠을 놓으면 붙을 단계. 눈금이 있는 휠은 한 눈금만 굴려도 굴린 쪽의 다음 단계로 간다.
    private func wheelLevel() -> Double {
        let start = wheelStart ?? wheelTarget
        let level = wheelTarget.rounded()
        let moved = wheelTarget - start
        if wheelEased, level == start.rounded(), abs(moved) > 0.18 {
            return min(3, max(0, start.rounded() + (moved > 0 ? 1 : -1)))
        }
        return level
    }

    // MARK: 단계로 가기

    func step(_ delta: Double) { snap(to: ((animation == nil ? zoom : goal) + delta).rounded()) }

    /// 목표 단계로 스프링처럼 다가간다. 넘치지 않고 멎는 감쇠를 쓴다.
    /// 단계가 바뀌면 클릭으로 따로 접고 펼친 턴을 기본으로 되돌린다. 확대는 모든 턴의 기준을 다시 정하는 조작이다.
    func snap(to target: Double) {
        settingsOpen = false
        schedulesOpen = false
        let next = min(3, max(0, target))
        // 대화에서 축소하면 칸반으로 간다(새 티켓 화면은 newTicket()으로)
        if next < 1 {
            boardView = true
            homeFlight = false
            // 새 티켓 화면에서 넣어 둔 받침을 칸반에서는 다시 내민다
            if !boardDock.trayShown { boardDock.trayShown = true; boardDock.drawAt = now }
        }
        if next != level {
            if level < 1 { anchor = .bottom }
            level = next
            if next >= 1 { restoreFolding(to: next) }
        }
        chase(next)
    }

    /// 새 단계의 기본(마지막 턴은 전부 펼침, 나머지는 단계의 기준)으로 돌아간다.
    /// 기준과 같은 모습인 턴은 놓아 주어 확대 값을 따라 움직이게 하고, 이미 기본의 모습인 턴은 그대로 둔다.
    /// 그 밖의 턴만 0.18초 동안 기본의 모습으로 옮긴다.
    private func restoreFolding(to next: Double) {
        let now = clock
        let base = self.base
        let nextBase = Self.base(at: next)
        let last = ticket.turns.last?.id
        var moving = false
        for turn in ticket.turns {
            let goal = turn.id == last ? Fold.full : nextBase
            let shown = fold(of: turn, at: now)
            if let pin = pins[turn.id] {
                if goal.near(nextBase), shown.near(base) {
                    pins[turn.id] = nil
                } else if !pin.to.near(goal) {
                    pins[turn.id] = .move(from: shown, to: goal, at: now)
                    moving = true
                }
            } else if !goal.near(nextBase) {
                pins[turn.id] = .move(from: shown, to: goal, at: now)
                moving = moving || !shown.near(goal)
            }
        }
        if moving { startFolding() }
    }

    /// 확대가 단계에 멎은 뒤, 겉모습이 바뀌지 않는 범위에서 턴별 상태를 정리한다.
    /// 기준과 같은 모습으로 멎은 턴은 놓아 주고, 마지막 턴은 펼친 채로 붙들어 다음 축소에서 접히지 않게 한다.
    private func settlePins() {
        let now = clock
        let base = self.base
        let last = ticket.turns.last?.id
        for turn in ticket.turns {
            if let pin = pins[turn.id] {
                if turn.id != last, pin.done(at: now), pin.to.near(base) { pins[turn.id] = nil }
            } else if turn.id == last, base.near(.full) {
                pins[turn.id] = .settled(.full)
            }
        }
    }

    /// 움직이는 중에 목표가 바뀌면 속도를 이어받아 새 목표로 간다.
    private func chase(_ target: Double) {
        goal = target
        guard animation == nil else { return }
        animation = Task { [weak self] in
            var last = ContinuousClock.now
            while !Task.isCancelled {
                try? await Task.sleep(for: .milliseconds(8))
                guard let self, !Task.isCancelled else { return }
                let now = ContinuousClock.now
                let dt = min(0.032, Self.seconds(now - last))
                last = now
                let acceleration = 170 * (self.goal - self.zoom) - 26 * self.velocity
                self.velocity += acceleration * dt
                self.zoom += self.velocity * dt
                if abs(self.goal - self.zoom) < 0.0008, abs(self.velocity) < 0.01 {
                    self.zoom = self.goal
                    self.velocity = 0
                    self.animation = nil
                    self.settlePins()
                    return
                }
            }
        }
    }

    private func stopAnimation() {
        animation?.cancel()
        animation = nil
        velocity = 0
    }

    private static func seconds(_ duration: Duration) -> Double {
        Double(duration.components.seconds) + Double(duration.components.attoseconds) / 1e18
    }
}
