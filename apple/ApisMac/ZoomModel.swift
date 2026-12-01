import AppKit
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
    var ticketID: String
    /// 클릭으로 접거나 펼친 턴. 여기 없는 턴은 확대 단계의 기준을 따른다.
    var pins: [String: FoldPin] = [:]
    /// 접고 펼치는 움직임이 진행 중인지. 참인 동안 화면이 프레임마다 다시 그린다.
    var folding = false
    /// 값이 있으면 지금 시각 대신 이 시각으로 그린다. `-film`으로 움직임을 한 프레임씩 찍을 때 쓴다.
    var frozenTime: Date?
    /// 포인터가 올라가 있는 자리(작업 줄, 꺾쇠, 카드의 「더 보기」).
    var hovered: ChatTarget?
    /// 내용을 다 펼친 도구 카드(시안의 `data-full`). 「더 보기」로 켜고 「줄이기」로 끈다.
    var fullCards: Set<String> = []
    var anchor: ScrollAnchor = .bottom
    /// 실행 인자 `-zoom`으로 값을 고정했는지. 고정하면 핀치나 휠을 놓아도 정수 단계로 붙지 않는다.
    var pinned = false
    /// 실행 인자 `-depth`. 모든 턴을 이 깊이(0 접힘, 1 사이에 한 말, 2 과정 전부)로 그린다. 화면을 찍어 확인할 때 쓴다.
    var depthOverride: Double?
    /// 창 틀: 사이드바와 오른쪽 칸을 열었는지, 오른쪽 칸에서 고른 탭, 사이드바를 상태별로 묶는지.
    var sidebarShown = true
    var rightShown = true
    var rightTab = "bench"
    var groupByState = false
    /// 대화 줄을 접어 작업대를 넓게 쓴다
    var railMini = false
    // 칸반(KanbanModel.swift)
    var boardTickets: [TicketRow] = Tickets.list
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
    @ObservationIgnored var benches: [String: BenchModel] = Dictionary(uniqueKeysWithValues: SampleData.tickets.map { t in
        let b = BenchModel()
        if t.id != "summary-api" { b.labels = t.turns.map(\.request) }
        return (t.id, b)
    })
    var bench: BenchModel {
        if let b = benches[ticketID] { return b }
        let b = BenchModel()
        benches[ticketID] = b
        return b
    }
    /// 실제 데몬에 붙은 다리. 없으면 예시 데이터로 움직인다.
    @ObservationIgnored var live: LiveLink?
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
    var sentPicks: [String: [Int: [CtxLine]]] = [:]
    /// 티켓마다 에이전트가 쓸 수 있는 명령(이름, 설명)
    var liveCommands: [String: [(String, String)]] = [:]
    /// 티켓마다 쓰던 글과 쌓인 말
    @ObservationIgnored var liveDrafts: [String: (text: String, queue: [DockState.Item])] = [:]
    @ObservationIgnored var previousTicket: String?
    /// 재생 중 물음에 캔버스 쪽에서 답했는지(받침의 물음은 거둔다)
    var liveAnswerFromCanvas = false
    /// 확인용으로 고정한 받침(`-bench work`)
    var dockPin: DockState?

    /// 티켓 목록: 예시 티켓에 판 아래의 마크에게 시켜 생긴 티켓이 붙는다
    var tickets = SampleData.tickets
    @ObservationIgnored private var pinchBase: Double?
    @ObservationIgnored private var animation: Task<Void, Never>?
    @ObservationIgnored private var goal = 0.0
    @ObservationIgnored private var velocity = 0.0
    /// 마지막으로 향한 확대 단계. 단계가 바뀌면 턴마다 접고 펼친 것을 기본으로 되돌린다.
    @ObservationIgnored private var level = 0.0
    @ObservationIgnored private var foldTimer: Task<Void, Never>?
    @ObservationIgnored private var wheelStart: Double?
    @ObservationIgnored private var wheelTarget = 0.0
    @ObservationIgnored private var wheelEased = false
    @ObservationIgnored private var wheelIdle: Task<Void, Never>?

    init(live: LiveLink? = nil) {
        let defaults = UserDefaults.standard
        if let live {
            self.live = live
            tickets = []
            boardTickets = []
            benches = [:]
            ticketID = ""
            boardDock.model = "새 티켓"
            settings["model"] = "Opus 5.5"
            settings["effort"] = "보통"
            boardDock.captionRest = ""
            goal = zoom
            level = zoom.rounded()
            if let right = defaults.string(forKey: "right") { if right == "none" { rightShown = false } else { rightTab = right } }
            Task { @MainActor [weak self] in self.map { live.attach($0) } }
            return
        }
        let first = defaults.string(forKey: "ticket").flatMap { id in SampleData.tickets.first { $0.id == id } }
            ?? SampleData.tickets.first { $0.id == "summary-api" }
            ?? SampleData.tickets[0]
        ticketID = first.id
        if defaults.object(forKey: "zoom") != nil {
            zoom = min(3, max(0, defaults.double(forKey: "zoom")))
            pinned = true
        }
        if defaults.object(forKey: "depth") != nil {
            depthOverride = min(2, max(0, defaults.double(forKey: "depth")))
        }
        if defaults.string(forKey: "scroll") == "top", let id = first.turns.first?.id {
            anchor = .turn(id: id, y: 0)
        }
        // 실행 인자 `-right <탭|none>`, `-group state`, `-sidebar off`: 창 틀을 그 모습으로 연다(시안 layout.html의 같은 상태와 견줄 때).
        if let right = defaults.string(forKey: "right") {
            if right == "none" { rightShown = false } else { rightTab = right }
        }
        if defaults.string(forKey: "group") == "state" { groupByState = true }
        if defaults.string(forKey: "rail") == "mini" { railMini = true }
        if defaults.string(forKey: "sidebar") == "off" { sidebarShown = false }
        // 실행 인자 `-bench work|ask|pin|back`: 작업대를 시안 화면 구성의 장면(일하는 중, 답을 기다림, 고정한 것, 이전 턴)으로 연다.
        // 일하는 중과 답을 기다림은 새 턴 재생을 그 시각(8.5초, 13초)에 멈춘 모습이다. 일하는 중에는 사람이 받침을 꺼내 덧붙일 말 하나를 쌓아 둔 모습이다.
        if let scene = defaults.string(forKey: "bench") {
            rightTab = "bench"
            switch scene {
            case "work", "ask":
                liveStart = 0; liveTicket = ticketID
                frozenTime = Date(timeIntervalSinceReferenceDate: scene == "work" ? 8.5 : 13.8)
                pins = first.turns.last.map { [$0.id: .settled(.full)] } ?? [:]
                if scene == "work" {
                    var d = DockState(); d.working = true; d.trayShown = true; d.question = "덧붙일 말이 있나요?"; d.soft = true
                    d.queue = [.init(id: 1, text: "단추 옆 안내 문구도 같은 말로 맞춰 줘.", born: -100)]
                    dockPin = d
                }
            case "pin":
                // 작업대 시안의 #pin: 둘째 턴까지 있을 때 보고 있던 턴(둘째)의 첫 종이(server/summary.py)를 고정했다
                bench.edit { s in if let id = s.order.first(where: { s.items[$0]?.turn == 1 && s.items[$0]?.made == "mark" }) { s.items[id]?.pinned = true } }
            case "back":
                bench.shownOverride = 0; bench.shownAt = 1e9
                bench.camMove = nil
            default: break
            }
        }
        goal = zoom
        level = zoom.rounded()
        resetFolding()
        // 실행 인자 `-hover <턴>`: 포인터가 그 턴의 작업 줄 위에 있는 모습으로 그린다. `-hoverat bracket`이면 꺾쇠 위다.
        // 화면을 찍어 확인할 때 쓴다.
        if let id = defaults.string(forKey: "hover") {
            hovered = defaults.string(forKey: "hoverat") == "bracket" ? .bracket(id) : .work(id)
        }
        // 실행 인자 `-full <걸음,...>`: 그 카드의 내용을 다 펼친 모습으로 그린다.
        if let ids = defaults.string(forKey: "full") { fullCards = Set(ids.split(separator: ",").map(String.init)) }
        // 실행 인자 `-ticket <id>`로 연 티켓의 받침(일하는 중, 묻는 중)
        if first.id != "summary-api" { select(ticket: first.id) }
        // 졸기: 아홉 초 동안 아무 일도 없으면 레일 마크가 잠든다(입력 영역 시안)
        Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(1))
                guard let self else { return }
                if !self.asleep, !self.dock.working, !self.overlayOpen, !self.livePlaying, self.frozenTime == nil,
                   self.now - self.stirredAt > 9 { self.asleep = true }
            }
        }
    }

    var ticket: Ticket { tickets.first { $0.id == ticketID } ?? tickets.first ?? .empty }


    /// 티켓이 놓인 열과 줄.

    // MARK: 채팅의 자리

    /// 이벤트를 처리할 때의 시각.
    var clock: Date { frozenTime ?? .now }

    /// 화면을 그릴 시각. 움직이지 않을 때는 먼 미래를 주어 모든 값이 끝난 자리에 있게 한다.
    /// 멈춘 `TimelineView`가 건네는 시각은 움직임이 끝나기 직전의 것일 수 있다.
    func frame(_ date: Date) -> Date { frozenTime ?? (folding || livePlaying || dockBusy || benchBusy || boardBusy ? date : .distantFuture) }
    /// 작업대에 움직임(카메라가 미끄러짐, 끌기)이 남아 있는지
    var benchBusy: Bool { bench.busyUntil > 0 }

    // MARK: 새 턴 재생

    /// 재생을 시작한 시각(절대 초). 없으면 예시 대화 그대로다.
    var liveStart: Double?
    /// 재생하는 동안 화면이 프레임마다 다시 그린다.
    var livePlaying = false
    /// 재생 중 물음에 받침에서 답한 것(재생 뒤의 초, 고른 것, 글). 없으면 캔버스 쪽에서 「이 화면만」으로 답한 것으로 둔다.
    var liveAnswer: (at: Double, choice: Int, label: String)?
    @ObservationIgnored private var liveTimer: Task<Void, Never>?

    /// 재생을 시작한 티켓. 다른 티켓으로 가면 재생은 그친다.
    var liveTicket: String?

    var liveScript: LiveScript? {
        guard liveStart != nil, liveTicket == ticketID, let three = ticket.turns.last else { return nil }
        guard let a = liveAnswer else { return LiveScript(base: three) }
        return LiveScript(base: three, answerAt: a.at, choice: a.choice, label: a.label)
    }

    /// 셋째 턴(요약 API의 500 오류 티켓)을 새 턴처럼 다시 재생한다(시안 작업대의 「다시 보내기」).
    func startLive(at start: Double? = nil) {
        guard ticket.turns.count == Scenario.turns.count else { return }
        liveStart = start ?? clock.timeIntervalSinceReferenceDate
        liveTicket = ticketID
        liveAnswer = nil
        liveAnswerFromCanvas = false
        bench.shownOverride = nil
        bench.camMove = nil
        bench.uncheck = false
        sent[ticketID] = nil
        // 받침에서 하던 일은 거둔다(재생은 받침을 시각표대로 쓴다)
        dockRun += 1
        dock = DockState()
        anchor = .bottom
        // 마지막 턴은 펼친 채로 둔다(시안의 levels(): 마지막 턴은 과정 전부)
        pins = ticket.turns.last.map { [$0.id: .settled(.full)] } ?? [:]
        playLive()
    }

    private func playLive() {
        guard let script = liveScript, let start = liveStart else { return }
        livePlaying = true
        liveTimer?.cancel()
        let left = max(0, start + script.duration - clock.timeIntervalSinceReferenceDate)
        liveTimer = Task { [weak self] in
            try? await Task.sleep(for: .seconds(left))
            guard !Task.isCancelled else { return }
            self?.livePlaying = false
        }
    }

    /// 재생 중 받침에서 물음에 답한다: 받침이 싣고 감기고, 고른 갈래로 이어진다.
    func answerLive(choice: Int, label: String, fromCanvas: Bool = false) {
        guard let start = liveStart else { return }
        let tau = clock.timeIntervalSinceReferenceDate - start
        guard tau >= LiveScript.askAt, tau < LiveScript.autoAnswerAt, liveAnswer == nil else { return }
        liveAnswer = (tau, choice, label)
        liveAnswerFromCanvas = fromCanvas
        playLive()
    }

    private func tau(_ now: Date) -> Double? { liveStart.map { now.timeIntervalSinceReferenceDate - $0 } }

    /// 그 시각의 턴들: 재생 중이면 마지막 턴이 그때까지의 걸음만 가진다. 받침에서 전달해 생긴 턴이 뒤에 붙는다.
    func turns(at now: Date) -> [Turn] {
        var list = ticket.turns
        if let script = liveScript, let tau = tau(now) { list = Array(list.dropLast()) + [script.turn(at: tau)] }
        return list + (sent[ticketID] ?? [])
    }

    /// 줄이 나타나는 움직임: 재생 중의 턴과 받침에서 전달한 턴.
    func motion(at now: Date) -> ChatMotion? {
        var m = ChatMotion(now: now.timeIntervalSinceReferenceDate)
        if let script = liveScript, let start = liveStart, tau(now) != nil {
            m = script.motion(start: start, now: now.timeIntervalSinceReferenceDate)
        }
        for (k, v) in sentBorn { m.born[k] = v }
        return m.born.isEmpty ? nil : m
    }

    /// 레일 마크를 시각표대로 그리는 일(재생 중일 때만).
    var railDrive: ((CreatureModel, Double) -> Void)? {
        guard livePlaying || frozenTime != nil, let script = liveScript, let start = liveStart else { return nil }
        return { c, now in script.drive(c, start: start, now: now) }
    }

    /// 그 시각의 받침: 재생 중이면 시각표의 받침, 아니면 사람이 다루는 받침.
    func dockState(at now: Date) -> DockState {
        if let dockPin { return dockPin }
        if let script = liveScript, let start = liveStart, let tau = tau(now), tau < script.endAt {
            return script.dock(start: start, tau: tau, answeredInDock: liveAnswer != nil && !liveAnswerFromCanvas)
        }
        return dock
    }

    // MARK: 받침(입력 영역)

    var dock = DockState()
    /// 받침에서 전달해 생긴 턴(티켓마다)과 그 줄이 놓인 시각
    var sent: [String: [Turn]] = [:]
    var sentBorn: [String: Double] = [:]
    /// 받침이 움직이는 동안(그리기, 감기, 쌓인 것) 화면이 프레임마다 다시 그린다
    var dockBusy = false
    /// 레일 마크: 끝낸 뒤 「마침」을 보이는 때, 삼킨 횟수, 놓인 줄의 수, 포인터의 자리(마크 가운데에서), 잠
    var doneUntil = 0.0
    var gulps = 0
    var landings = 0
    var railPointer: CGSize?
    var asleep = false
    var hops = 0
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
    @ObservationIgnored var stirredAt = Date.now.timeIntervalSinceReferenceDate
    @ObservationIgnored var asks: [AskSpec] = []
    @ObservationIgnored var askedOne = 0
    @ObservationIgnored var askedAll = 0
    @ObservationIgnored var askThen: ((String) -> Void)?
    @ObservationIgnored var nextItem = 1
    @ObservationIgnored var sentCount = 0

    var now: Double { clock.timeIntervalSinceReferenceDate }

    /// 다음 요청에 함께 전해질 것: 오른쪽 칸의 탭에서 짚은 것(작업대는 고정한 판, 6단계).
    func pendingLines(_ size: CGSize, at now: Date) -> [CtxLine] {
        // 실제 데몬: 탭에서 짚은 것과(어느 탭이든) 작업대에서 짚은 것(작업대 탭일 때)
        if live != nil {
            let tabs = picks.map(\.line)
            return tabs + (rightShown && rightTab == "bench" ? benchPending(size, at: now) : [])
        }
        guard rightShown else { return [] }
        // 탭에서 짚은 예시(PANE_PICKS)는 예시 대화의 티켓 것이다
        return rightTab == "bench" ? benchPending(size, at: now) : ticketID == "summary-api" ? PanePicks.lines[rightTab] ?? [] : []
    }

    /// 창의 자리(사이드바, 대화 칸, 오른쪽 칸).
    func metrics(_ size: CGSize) -> WindowMetrics { WindowMetrics(size: size, sidebar: sidebarShown, right: rightShown, mini: railMini) }

    /// 사이드바의 티켓: 지금 보는 티켓은 받침의 상태(묻는 중, 일하는 중, 쉬는 중)와 그 장면의 한 줄을 따른다.
    var ticketRows: [TicketRow] {
        let s = dockState(at: clock)
        let state: TicketRow.State = s.asking != nil ? .ask : s.working ? .run : .idle
        return boardTickets.map { row in
            // 시각표를 따르는 것은 예시 대화의 티켓을 보고 있을 때만이다
            guard row.name == Tickets.current, ticketID == "summary-api" else { return row }
            var r = row
            r.state = state
            r.line = Tickets.currentLine[state] ?? row.line
            return r
        }
    }

    /// 받침의 높이와 목록 창의 높이: 기둥 위쪽 끝(제목 줄 44 + 18)부터 받침 위까지. 받침 아래에는 여백 18이 있다.
    func dockHeight(_ size: CGSize) -> Double {
        DockView<EmptyView, EmptyView>.height(dockState(at: clock), width: metrics(size).columnWidth)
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
        if let depth = depthOverride { return Fold(open: clamp01(depth), spread: clamp01(depth - 1)) }
        if let pin = pins[turn.id] { return pin.value(at: now) }
        return base
    }

    /// 턴이 전부 펼쳐진 쪽으로 향하고 있는지. 작업 줄의 "접기"와 "펼치기"를 정한다.
    func expanded(_ turn: Turn) -> Bool {
        if let depth = depthOverride { return depth > 1.5 }
        if let pin = pins[turn.id] { return pin.to.near(.full) }
        return zoom > 2.5
    }

    func layout(in size: CGSize, at now: Date) -> ChatLayout {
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
        ticketID = id
        resetFolding()
        if let live {
            // 쓰던 글과 쌓인 말은 티켓마다 남긴다
            if let prev = previousTicket, prev != id { liveDrafts[prev] = (dock.text, dock.queue) }
            previousTicket = id
            dockRun += 1
            dock = DockState()
            if let d = liveDrafts.removeValue(forKey: id) { dock.text = d.text; dock.queue = d.queue }
            live.open(id)
            return
        }
        // 재생과 받침에서 하던 일은 그 티켓에만 있다
        if liveTicket != id { liveStart = nil; liveTicket = nil; livePlaying = false }
        dockRun += 1
        dock = DockState()
        // 끝나지 않은 턴이 있는 티켓: 일하는 중이면 받침이 들어가 있고, 묻는 중이면 받침에 그 물음이 있다
        if let last = ticket.turns.last, !last.done, id != "summary-api" {
            dock.working = true
            if let ask = TicketChats.chat(ticket.title)?.ask { dock.asking = ask; dock.question = ask.question; dock.trayShown = true }
            else { dock.trayShown = false; dock.question = "" }
        }
    }

    /// 지금 보는 티켓의 이름
    var currentName: String { ticket.title }

    /// 칸반 카드나 사이드바 줄을 눌렀다: 그 티켓으로 가고, 칸반이면 들어간다.
    func open(ticketNamed name: String) {
        guard let t = tickets.first(where: { $0.title == name }) else { return }
        if t.id != ticketID { select(ticket: t.id) }
        if zoom < 0.5 { snap(to: 1) }
    }

    /// 티켓에 들어왔을 때의 상태: 마지막 턴만 펼치고 그 위는 접는다. 목록의 끝이 보이게 둔다.
    private func resetFolding() {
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
        guard zoom > 0.98, animation == nil, depthOverride == nil, !metrics(size).mini else { return }
        // 대화 칸 밖(오른쪽 칸, 사이드바)의 누르기는 대화 줄에 쓰지 않는다
        let m = metrics(size)
        guard point.x >= m.sideW, point.x < m.sideW + m.talkW, point.y > WindowMetrics.top else { return }
        switch target(at: point, in: size) {
        case .work(let id), .bracket(let id): toggle(turn: id, in: size)
        case .more(let id): toggleCard(id, at: point, in: size)
        case .jump:
            // 마크가 사람의 글에 체크한 흔적을 누르면 작업대의 그 글로 간다
            if let pane = benchRect(size) {
                let s = bench.state(run: benchRun, now: now, size: pane.size)
                if let note = s.checkNote, let it = s.items[note] { benchShow(it.turn, size: pane.size); bench.selected = note }
            }
        case nil:
            // 대화 줄 끝의 전해질 줄(작업대에서 짚은 것)
            let layout = layout(in: size, at: clock)
            if !layout.pending.isEmpty, let lp = listPoint(point, in: size, layout: layout), rightTab == "bench" || isLive {
                let top = layout.pendingTop + 4 + 4 + 18.4 + 3
                let i = Int(floor((lp.y - top) / 27))
                if lp.y >= top, i < layout.pending.count, lp.x >= ChatMetrics.rail, lp.x <= layout.width {
                    // 실제 데몬: 앞쪽은 탭에서 짚은 것(누르면 내려놓는다), 뒤쪽은 작업대에서 짚은 것
                    let tabCount = isLive ? picks.count : 0
                    if i < tabCount { unpick(at: i) } else if rightTab == "bench" { benchPendingTap(i - tabCount, onIcon: lp.x < ChatMetrics.rail + 22, size: size) }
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
        if let point, zoom > 0.98, depthOverride == nil, !metrics(size).mini,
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
        if next <= 0, delta < 0, let live { live.loadOlder(ticketID) }
        return true
    }

    // MARK: 핀치

    func pinchChanged(_ magnification: Double, at point: CGPoint, in size: CGSize) {
        if pinchBase == nil {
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
        let next = min(3, max(0, target))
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
