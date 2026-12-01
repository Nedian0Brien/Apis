import Foundation

/// 받침의 동작. 기준: design `chat-input.html`의 ask, withdraw, give, start, finish, enqueue, hand, steer, halt, askFor, nextAsk, answerAsk.
/// 시간 값(그리기 1.1초, 감기 0.54초, 일하기 3.2초, 쌓인 것이 마크에게 가기 0.26초)도 시안 그대로다.
/// 예시 프로토타입이라 전달한 글의 턴은 시안의 예시 문장으로 끝난다.
extension ZoomModel {
    static let sample = "README의 설치 안내도 지금 절차로 고쳐 줘."
    static let workSeconds = 3.2

    /// 하던 일의 차례. 멈추면 걸어 둔 일을 거둔다(시안의 run).
    func later(_ seconds: Double, _ fn: @escaping @MainActor (ZoomModel) -> Void) {
        let mine = dockRun
        Task { [weak self] in
            try? await Task.sleep(for: .seconds(seconds))
            guard let self, self.dockRun == mine else { return }
            fn(self)
        }
    }

    /// 움직임이 끝날 때까지 화면이 프레임마다 다시 그리게 한다.
    func busy(_ seconds: Double) {
        dockBusyUntil = max(dockBusyUntil, now + seconds)
        dockBusy = true
        dockBusyTask?.cancel()
        let left = dockBusyUntil - now
        dockBusyTask = Task { [weak self] in
            try? await Task.sleep(for: .seconds(left + 0.05))
            guard let self, !Task.isCancelled else { return }
            self.dockBusy = false
        }
    }

    /// 마크가 묻는다: 받침이 나온다(빛의 선이 그려지고, 받침이 차오르고, 물음이 낱말마다).
    func dockAsk(_ text: String, soft: Bool = false) {
        dock.question = text
        dock.soft = soft
        dock.trayShown = true
        dock.reelAt = nil
        dock.drawAt = now
        stir()
        busy(1.2)
    }

    /// 전달: 받침이 마크로 돌아간다. then은 다 돌아간 뒤에 부른다.
    private func withdraw(_ then: @escaping @MainActor (ZoomModel) -> Void) {
        dock.drawAt = nil
        dock.reelAt = now
        busy(0.6)
        later(0.54) { m in
            m.dock.trayShown = false
            m.dock.reelAt = nil
            m.dock.question = ""
            then(m)
        }
    }

    /// 전달 단추나 Enter.
    func give() {
        if dock.asking != nil {
            answerAsk(dock.asking?.multi == true ? dock.chosen.sorted().map { dock.asking!.options[$0].0 }.joined(separator: ", ") : "")
            return
        }
        let text = dock.text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty, liveScript == nil || !livePlaying else { return }
        // 데몬에 붙어 있지 않으면 글을 그대로 두고 알린다
        if let live, !live.connected { liveError("데몬에 연결되어 있지 않다. 다시 붙으면 보낸다"); return }
        // 일하는 동안 전달한 것은 받침 위에 쌓인다. 받침은 그대로 있다
        if dock.working { enqueue(text); dock.text = ""; return }
        withdraw { m in
            m.dock.text = ""
            m.start(text)
        }
    }

    /// 한 턴: 채운 것이 요청으로 올라가고, 마크가 일하고, 답한 뒤 다시 묻는다. plan이 있으면 일하다 그 물음들을 묻는다.
    func start(_ text: String, plan: [AskSpec]? = nil) {
        if let live {
            gulps += 1
            dock.working = true
            if dock.trayShown { dock.question = DockState.more; dock.soft = true } else { dock.question = ""; dock.soft = false }
            busy(0.4)
            // 작업대에서 짚은 것이 있으면 요청에 함께 보내고, 보낸 것으로 표시한다(새 턴의 번호)
            var message = text
            let s = bench.state(run: nil, now: now, size: CGSize(width: 800, height: 600))
            if let att = LiveBench.attachment(s) {
                message += att.text
                let turn = ticket.turns.count
                let items = att.items
                bench.edit { s in
                    for p in items {
                        if let c = p.conn, c < s.conns.count { s.conns[c].sent = turn } else if !p.line.fixed { s.items[p.id]?.sent = turn }
                    }
                }
            }
            let attached = attachPicks(to: message, turn: ticket.turns.count)
            live.send(attached.text, to: ticketID, restore: text, images: attached.images)
            return
        }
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
        if let plan { later(1.3) { m in m.askFor(plan) { _ in m.later(1.6) { $0.finish(id, text) } } } }
        else { later(Self.workSeconds) { $0.finish(id, text) } }
    }

    private func finish(_ id: String, _ text: String) {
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

    // MARK: 받침 위에 쌓인 것

    private func enqueue(_ text: String) {
        dock.queue.append(.init(id: nextItem, text: text, born: now))
        nextItem += 1
        busy(0.4)
    }

    func dropItem(_ id: Int) { dock.queue.removeAll { $0.id == id } }

    /// 쌓인 것이 마크에게 간다: 왼쪽으로 미끄러지며 사라지고, 마크가 삼킨다.
    private func hand(_ id: Int, _ then: @escaping @MainActor (ZoomModel) -> Void) {
        guard let k = dock.queue.firstIndex(where: { $0.id == id }) else { return }
        dock.queue[k].goneAt = now
        busy(0.4)
        later(0.26) { m in
            m.dock.queue.removeAll { $0.id == id }
            m.gulps += 1
            then(m)
        }
    }

    /// 지금 끼워 넣기: 하던 턴 안에 사람이 한 말로 들어간다.
    func steer(_ id: Int) {
        guard dock.working, let item = dock.queue.first(where: { $0.id == id }) else { return }
        if let live {
            let ticket = ticketID
            hand(id) { m in m.landings += 1; m.busy(0.8); live.send(item.text, to: ticket, steer: true) }
            return
        }
        hand(id) { m in
            guard var list = m.sent[m.ticketID], let k = list.lastIndex(where: { !$0.done && !$0.stopped }) else { return }
            let stepID = "\(list[k].id)-\(list[k].steps.count)"
            list[k].steps.append(.user(id: stepID, text: item.text))
            m.sent[m.ticketID] = list
            m.sentBorn[stepID] = m.now
            m.landings += 1
            m.busy(0.8)
        }
    }

    /// 멈춤: 하던 일을 그치고 다시 묻는다. 쌓여 있던 글은 버리지 않고 채우는 자리로 내려온다.
    func halt() {
        live?.cancel(ticketID)
        dockRun += 1
        unask()
        dock.working = false
        if var list = sent[ticketID], let k = list.lastIndex(where: { !$0.done }) {
            list[k].stopped = true
            sent[ticketID] = list
        }
        let texts = dock.queue.map(\.text)
        dock.queue = []
        if !texts.isEmpty { dock.text = texts.joined(separator: "\n") + (dock.text.isEmpty ? "" : "\n" + dock.text) }
        if !dock.trayShown { dockAsk(DockState.ask) } else { dock.question = DockState.ask; dock.soft = false }
    }

    // MARK: 답 받기

    /// 마크가 일하다 묻는다: 하던 턴은 답을 기다리며 멈추고, 받침이 고를 것을 싣고 나온다. 물음이 여럿이면 차례로.
    func askFor(_ list: [AskSpec], then: @escaping (String) -> Void) {
        asks += list
        askedAll += list.count
        askThen = then
        if dock.asking == nil { nextAsk() }
    }

    func nextAsk() {
        guard !asks.isEmpty else { return }
        let spec = asks.removeFirst()
        askedOne += 1
        dock.asking = spec
        dock.chosen = []
        dock.question = spec.question
        dock.soft = false
        dock.note = askedAll > 1 ? "\(askedOne)/\(askedAll)" : ""
        dock.text = ""
        dock.trayShown = true
        dock.reelAt = nil
        dock.drawAt = now
        busy(1.2)
    }

    /// 고를 것을 눌렀다. 하나를 고르는 물음은 고르면 바로 답이 되고, 여러 개를 고르는 물음은 고른 뒤 전달로 보낸다.
    func pick(_ i: Int) {
        if liveScript != nil, livePlaying, let spec = dockState(at: clock).asking {
            answerLive(choice: i, label: spec.options[i].0)
            return
        }
        guard let spec = dock.asking else { return }
        if spec.multi { if dock.chosen.contains(i) { dock.chosen.remove(i) } else { dock.chosen.insert(i) }; return }
        dock.chosen = [i]
        answerAsk(spec.options[i].0)
    }

    /// 답: 고른 것(과 적은 글)을 받침이 싣고 감긴다. 대화 줄에는 물음과 사람의 답이 남는다.
    /// 거절할 때 적은 글은 「거절 · 글」로 남는다.
    func answerAsk(_ label: String) {
        guard let spec = dock.asking else { return }
        let typed = dock.text.trimmingCharacters(in: .whitespacesAndNewlines)
        let text = label == "거절" && !typed.isEmpty ? "거절 · " + typed : label.isEmpty ? typed : label
        guard !text.isEmpty else { return }
        if let live {
            live.answer(label.isEmpty ? typed : label, typed: typed)
            withdraw { m in
                m.gulps += 1
                m.dock.asking = nil
                m.dock.chosen = []
                m.dock.note = ""
                m.dock.text = ""
                m.landings += 1
                m.busy(1.5)
                if !m.asks.isEmpty { m.later(0.38) { $0.nextAsk() } } else { m.askedOne = 0; m.askedAll = 0 }
            }
            return
        }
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

    private func unask() {
        asks = []; askedOne = 0; askedAll = 0; askThen = nil
        dock.asking = nil; dock.chosen = []; dock.note = ""
    }

    // MARK: 마크

    /// 마크를 눌렀다: 받침이 들어가 있으면 꺼내고(일하는 중이면 덧붙일 말을 묻는다), 나와 있으면 마크가 커진다.
    func tapMark() {
        stir()
        if !dockState(at: clock).trayShown {
            guard liveScript == nil || !livePlaying else { return }
            dockAsk(dock.working ? DockState.more : DockState.ask, soft: dock.working)
            return
        }
        overlayOpen = true
    }

    /// 무언가 움직였다: 자고 있었으면 깬다(폴짝).
    func stir() {
        stirredAt = now
        if asleep { asleep = false; hops += 1 }
    }

    /// 글을 쓴다.
    func typed(_ text: String) {
        dock.text = text
        stir()
    }

    /// 레일 마크의 몸짓(재생 중이 아닐 때): 묻는 중, 일하는 중, 끝냄, 듣는 중(채운 글이 있다), 자는 중, 깨어 있음.
    var railMood: Mood {
        if dock.asking != nil { return .ask }
        if dock.working { return .work }
        if now < doneUntil { return .done }
        if dock.filled { return .listen }
        if asleep { return .sleep }
        return .awake
    }

    /// 예시 물음(시안의 「허가 보기」, 「결정 보기」): 전달한 뒤 일하다 묻는다.
    func demoAsk(_ plan: [AskSpec]) {
        guard !dock.working, liveScript == nil || !livePlaying else { return }
        if !dock.trayShown { dockAsk(DockState.ask) }
        dock.text = Self.sample
        withdraw { m in m.dock.text = ""; m.start(Self.sample, plan: plan) }
    }
    static let permAsk = AskSpec(kind: "perm", question: "이 명령을 실행해도 될까요?", place: "~/project/summary-api", code: "./scripts/publish-docs.sh --prod")
    static let pickAsks = [
        AskSpec(kind: "pick", question: "설치 명령은 어느 방식으로 쓸까요?", options: [("Homebrew", "brew install summary-cli 한 줄"), ("직접 내려받기", "릴리스 페이지에서 받아 PATH에 넣는 세 단계")], recommend: true),
        AskSpec(kind: "pick", question: "함께 고칠 문서를 고르세요.", options: [("README.md", "설치 절"), ("docs/install.md", "자세한 설치 안내"), ("CHANGELOG.md", "이번 변경 기록")], multi: true),
    ]

    // MARK: 커진 마크에서 고른 값

    func setting(_ key: String) -> String { settings[key] ?? "" }

    /// 하나를 골라 둔다. 프로바이더를 바꾸면 그 프로바이더의 첫 모델이 된다. 받침 위의 꼬리표가 따라 바뀐다.
    func choose(_ key: String, _ value: String) {
        settings[key] = value
        if let live {
            if !ticketID.isEmpty { live.apply(key, value, to: ticketID) }
        }
        if key == "provider" { settings["model"] = modelChoices.first ?? "" }
        dock.model = setting("model")
        dock.captionRest = " · " + setting("provider") + " · " + setting("perm") + (setting("speed") == "표준" ? "" : " · " + setting("speed"))
    }

    /// 명령을 고르면 채우는 자리의 맨 앞에 들어간다(이미 있던 명령은 바뀐다).
    func useCommand(_ cmd: String) {
        var rest = dock.text
        if rest.hasPrefix("/") { rest = String(rest.drop { $0 != " " }).trimmingCharacters(in: .whitespaces) }
        dock.text = cmd + " " + rest
    }
}
