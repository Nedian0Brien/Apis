import Foundation

#if APIS_DEMO

/// 데모 모드: 데몬 없이 시안의 예시 대화와 시각표로 움직인다(`-sample`과 화면을 찍는 확인용 실행).
/// 실제 데몬에 붙은 모드(`live`)는 이 파일의 함수를 부르지 않는다.
extension ZoomModel {
    static let sample = "README의 설치 안내도 지금 절차로 고쳐 줘."
    static let workSeconds = 3.2


    /// 데모로 열 때: 예시 티켓과 작업대, 확인용 실행 인자(`-ticket`, `-zoom`, `-bench` 등)
    func demoInit(_ defaults: UserDefaults) {
        tickets = SampleData.tickets
        benches = Dictionary(uniqueKeysWithValues: SampleData.tickets.map { t in
            let b = BenchModel()
            if t.id != "summary-api" { b.labels = t.turns.map(\.request) }
            return (t.id, b)
        })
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
                demoStart = 0; demoTicket = ticketID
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
                if !self.asleep, !self.dock.working, !self.overlayOpen, !self.demoPlaying, self.frozenTime == nil,
                   self.now - self.stirredAt > 9 { self.asleep = true }
            }
        }
    }

    // MARK: 새 턴 재생

    var demoScript: DemoScript? {
        guard demoStart != nil, demoTicket == ticketID, let three = ticket.turns.last else { return nil }
        guard let a = demoAnswer else { return DemoScript(base: three) }
        return DemoScript(base: three, answerAt: a.at, choice: a.choice, label: a.label)
    }

    /// 셋째 턴(요약 API의 500 오류 티켓)을 새 턴처럼 다시 재생한다(시안 작업대의 「다시 보내기」).
    func startDemo(at start: Double? = nil) {
        guard ticket.turns.count == Scenario.turns.count else { return }
        demoStart = start ?? clock.timeIntervalSinceReferenceDate
        demoTicket = ticketID
        demoAnswer = nil
        demoAnswerFromCanvas = false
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
        playDemo()
    }

    func playDemo() {
        guard let script = demoScript, let start = demoStart else { return }
        demoPlaying = true
        demoTimer?.cancel()
        let left = max(0, start + script.duration - clock.timeIntervalSinceReferenceDate)
        demoTimer = Task { [weak self] in
            try? await Task.sleep(for: .seconds(left))
            guard !Task.isCancelled else { return }
            self?.demoPlaying = false
        }
    }

    /// 재생 중 받침에서 물음에 답한다: 받침이 싣고 감기고, 고른 갈래로 이어진다.
    func answerDemo(choice: Int, label: String, fromCanvas: Bool = false) {
        guard let start = demoStart else { return }
        let tau = clock.timeIntervalSinceReferenceDate - start
        guard tau >= DemoScript.askAt, tau < DemoScript.autoAnswerAt, demoAnswer == nil else { return }
        demoAnswer = (tau, choice, label)
        demoAnswerFromCanvas = fromCanvas
        playDemo()
    }

    func tau(_ now: Date) -> Double? { demoStart.map { now.timeIntervalSinceReferenceDate - $0 } }


    // MARK: 받침

    /// 데모: 보낸 말이 예시 턴이 되고, 시안의 시간 값대로 일하고 답한다.
    func demoTurn(_ text: String, plan: [AskSpec]?) {
        gulps += 1
        sentCount += 1
        let id = "s\(sentCount)"
        // 앞의 마지막 턴은 단계의 모습으로 돌아간다(마지막 턴만 펼친다)
        if let prev = turns(at: clock).last?.id { pins[prev] = nil }
        sent[ticketID, default: []].append(Turn(id: id, request: text, time: "41초", tokens: "6.1k 토큰", done: false, []))
        sentBorn[id] = now
        anchor = .bottom
        pins[id] = .settled(.full)
        dock.working = true
        // 일하는 동안 선 위의 물음은 덧붙일 말을 물을 때만 선다(시안 dock.working: 물음은 more 아니면 빈칸)
        if dock.trayShown { dock.question = DockState.more; dock.soft = true } else { dock.question = ""; dock.soft = false }
        busy(0.4)
        if let plan { later(1.3) { m in m.askFor(plan) { _ in m.later(1.6) { $0.demoFinish(id, text) } } } }
        else { later(Self.workSeconds) { $0.demoFinish(id, text) } }
    }

    func demoFinish(_ id: String, _ text: String) {
        guard var list = sent[ticketID], let k = list.firstIndex(where: { $0.id == id }) else { return }
        var turn = list[k]
        let answer = text == Self.sample ? "README의 설치 안내를 지금 절차로 고쳤습니다. 명령 세 줄이 바뀌었습니다." : "끝냈습니다. 과정은 위의 작업 줄을 펼쳐 볼 수 있습니다."
        turn.steps.append(.say(id: "\(id)-\(turn.steps.count)", text: answer))
        turn.done = true
        list[k] = turn
        sent[ticketID] = list
        sentBorn[id + "-answer"] = now
        landings += 1
        dock.working = false
        busy(2.2)
        // 받침 위에 쌓인 것이 있으면 위에서부터 하나가 마크에게 가서 다음 턴이 된다
        if let next = dock.queue.first(where: { $0.goneAt == nil }) {
            later(0.32) { m in m.hand(next.id) { $0.start(next.text) } }
            return
        }
        doneUntil = now + 1.5
        if !dock.trayShown { later(0.26) { $0.dockAsk(DockState.ask) } }
        else { dock.question = DockState.ask; dock.soft = false }
    }

    /// 데모: 끼워 넣은 말이 하던 예시 턴 안에 사람의 말로 들어간다.
    func demoSteer(_ text: String) {
        guard var list = sent[ticketID], let k = list.lastIndex(where: { !$0.done && !$0.stopped }) else { return }
        let stepID = "\(list[k].id)-\(list[k].steps.count)"
        list[k].steps.append(.user(id: stepID, text: text))
        sent[ticketID] = list
        sentBorn[stepID] = now
        landings += 1
        busy(0.8)
    }

    /// 데모: 하던 예시 턴을 멈춘 것으로 둔다.
    func demoHalt() {
        if var list = sent[ticketID], let k = list.lastIndex(where: { !$0.done }) {
            list[k].stopped = true
            sent[ticketID] = list
        }
    }

    /// 데모: 재생 중의 물음에 받침에서 고르면 재생이 그 갈래로 이어진다. 받았으면 참.
    func demoPick(_ i: Int) -> Bool {
        guard demoScript != nil, demoPlaying, let spec = dockState(at: clock).asking else { return false }
        answerDemo(choice: i, label: spec.options[i].0)
        return true
    }

    /// 데모: 물음과 사람의 답이 하던 예시 턴에 남고, 다음 물음이나 일로 이어진다.
    func demoAnswerAsk(_ spec: AskSpec, _ text: String) {
        withdraw { m in
            m.gulps += 1
            m.dock.asking = nil
            m.dock.chosen = []
            m.dock.note = ""
            m.dock.text = ""
            if var list = m.sent[m.ticketID], let k = list.lastIndex(where: { !$0.done && !$0.stopped }) {
                let base = list[k].steps.count, id = list[k].id
                list[k].steps.append(.say(id: "\(id)-\(base)", text: spec.question))
                list[k].steps.append(.user(id: "\(id)-\(base + 1)", text: text))
                m.sent[m.ticketID] = list
                m.sentBorn["\(id)-\(base)"] = m.now
                m.sentBorn["\(id)-\(base + 1)"] = m.now
                m.landings += 1
                m.busy(1.5)
            }
            if !m.asks.isEmpty { m.later(0.38) { $0.nextAsk() } }
            else { m.askedOne = 0; m.askedAll = 0; let then = m.askThen; m.askThen = nil; then?(text) }
        }
    }

    /// 예시 물음(시안의 「허가 보기」, 「결정 보기」): 전달한 뒤 일하다 묻는다.
    func demoAsk(_ plan: [AskSpec]) {
        guard !dock.working, !demoHoldsDock else { return }
        if !dock.trayShown { dockAsk(DockState.ask) }
        dock.text = Self.sample
        withdraw { m in m.dock.text = ""; m.start(Self.sample, plan: plan) }
    }
    static let permAsk = AskSpec(kind: "perm", question: "이 명령을 실행해도 될까요?", place: "~/project/summary-api", code: "./scripts/publish-docs.sh --prod")
    static let pickAsks = [
        AskSpec(kind: "pick", question: "설치 명령은 어느 방식으로 쓸까요?", options: [("Homebrew", "brew install summary-cli 한 줄"), ("직접 내려받기", "릴리스 페이지에서 받아 PATH에 넣는 세 단계")], recommend: true),
        AskSpec(kind: "pick", question: "함께 고칠 문서를 고르세요.", options: [("README.md", "설치 절"), ("docs/install.md", "자세한 설치 안내"), ("CHANGELOG.md", "이번 변경 기록")], multi: true),
    ]

}

#endif
