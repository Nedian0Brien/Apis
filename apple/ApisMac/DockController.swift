import Foundation

/// 받침의 동작. 기준: design `chat-input.html`의 ask, withdraw, give, start, finish, enqueue, hand, steer, halt, askFor, nextAsk, answerAsk.
/// 시간 값(그리기 1.1초, 감기 0.54초, 일하기 3.2초, 쌓인 것이 마크에게 가기 0.26초)도 시안 그대로다.
extension ZoomModel {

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

    /// 대화 줄에 새로 놓인 줄이 움직이는 동안 대화 줄만 프레임마다 다시 그리게 한다(창 전체는 그대로 둔다).
    func chatBusy(_ seconds: Double) {
        chatBusyUntil = max(chatBusyUntil, now + seconds)
        chatMoving = true
        chatBusyTask?.cancel()
        let left = chatBusyUntil - now
        chatBusyTask = Task { [weak self] in
            try? await Task.sleep(for: .seconds(left + 0.05))
            guard let self, !Task.isCancelled else { return }
            self.chatMoving = false
        }
    }

    static func markAway(_ d: DockState) -> Bool { d.working && d.asking == nil }

    /// 마크가 받침과 대화 줄 사이를 오간다: 0.75초 동안 미끄러진다
    func markSwitched() {
        markAway = Self.markAway(dock)
        markSwitchAt = now
        busy(MarkSpot.glide + 0.05)
        chatBusy(MarkSpot.glide + 0.05)
    }

    /// 받침이 마크를 품고 있는지(대화 줄에 가 있거나 오가는 중이면 아니다)
    func markHome(at t: Double) -> Bool { !markAway && t - markSwitchAt >= MarkSpot.glide }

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
    func withdraw(_ then: @escaping @MainActor (ZoomModel) -> Void) {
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
        // 글이 없어도 붙인 것이 있으면 보낸다(일하는 동안 쌓아 두는 것은 글만)
        guard !text.isEmpty || (hasAttachments && !dock.working) else { return }
        // 데몬에 붙어 있지 않으면 글을 그대로 두고 알린다
        if !live.connected { liveError("데몬에 연결되어 있지 않다. 다시 붙으면 보낸다"); return }
        // 일하는 동안 전달한 것은 받침 위에 쌓인다. 받침은 그대로 있다
        if dock.working { enqueue(text); dock.text = ""; return }
        withdraw { m in
            m.dock.text = ""
            m.start(text)
        }
    }

    /// 한 턴: 채운 것이 요청으로 올라가 데몬으로 간다. 받침은 일하는 동안 덧붙일 말을 묻는다.
    func start(_ text: String) {
            gulps += 1
            dock.working = true
            if dock.trayShown { dock.question = DockState.more; dock.soft = true } else { dock.question = ""; dock.soft = false }
            busy(0.4)
            // 작업대에서 짚은 것이 있으면 요청에 함께 보내고, 보낸 것으로 표시한다(새 턴의 번호)
            var message = text
            let s = bench.state(now: now, size: CGSize(width: 800, height: 600))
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
            let files = dock.files
            dock.files = []
            live.send(attached.text, to: ticketID, restore: text, images: attached.images, files: files)
    }

    // MARK: 받침 위에 쌓인 것

    private func enqueue(_ text: String) {
        dock.queue.append(.init(id: nextItem, text: text, born: now))
        nextItem += 1
        busy(0.4)
        saveDrafts()
    }

    func dropItem(_ id: Int) { dock.queue.removeAll { $0.id == id }; saveDrafts() }

    /// 쌓인 것이 마크에게 간다: 왼쪽으로 미끄러지며 사라지고, 마크가 삼킨다.
    func hand(_ id: Int, _ then: @escaping @MainActor (ZoomModel) -> Void) {
        guard let k = dock.queue.firstIndex(where: { $0.id == id }) else { return }
        dock.queue[k].goneAt = now
        busy(0.4)
        later(0.26) { m in
            m.dock.queue.removeAll { $0.id == id }
            m.gulps += 1
            m.saveDrafts()
            then(m)
        }
    }

    /// 지금 끼워 넣기: 하던 턴 안에 사람이 한 말로 들어간다.
    func steer(_ id: Int) {
        guard dock.working, let item = dock.queue.first(where: { $0.id == id }) else { return }
        let ticket = ticketID
        hand(id) { m in m.landings += 1; m.busy(0.8); m.live.send(item.text, to: ticket, steer: true) }
    }

    /// 멈춤: 하던 일을 그치고 다시 묻는다. 쌓여 있던 글은 버리지 않고 채우는 자리로 내려온다.
    func halt() {
        live.cancel(ticketID)
        dockRun += 1
        unask()
        dock.working = false
        let texts = dock.queue.map(\.text)
        dock.queue = []
        if !texts.isEmpty { dock.text = texts.joined(separator: "\n") + (dock.text.isEmpty ? "" : "\n" + dock.text) }
        saveDrafts()
        if !dock.trayShown { dockAsk(DockState.ask) } else { dock.question = DockState.ask; dock.soft = false }
    }

    // MARK: 답 받기

    /// 마크가 일하다 묻는다: 하던 턴은 답을 기다리며 멈추고, 받침이 고를 것을 싣고 나온다. 물음이 여럿이면 차례로.
    func askFor(_ list: [AskSpec]) {
        asks += list
        askedAll += list.count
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
        guard let spec = dock.asking else { return }
        if spec.multi { if dock.chosen.contains(i) { dock.chosen.remove(i) } else { dock.chosen.insert(i) }; return }
        dock.chosen = [i]
        answerAsk(spec.options[i].0)
    }

    /// 답: 고른 것(과 적은 글)을 받침이 싣고 감긴다. 대화 줄에는 물음과 사람의 답이 남는다.
    /// 거절할 때 적은 글은 「거절 · 글」로 남는다.
    func answerAsk(_ label: String) {
        guard let spec = dock.asking else { return }
        if spec.kind == "merge" { answerMerge(label); return }
        let typed = dock.text.trimmingCharacters(in: .whitespacesAndNewlines)
        let text = label == "거절" && !typed.isEmpty ? "거절 · " + typed : label.isEmpty ? typed : label
        guard !text.isEmpty else { return }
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
    }

    func unask() {
        asks = []; askedOne = 0; askedAll = 0
        dock.asking = nil; dock.chosen = []; dock.note = ""
    }

    // MARK: 마크

    /// 마크를 눌렀다: 받침이 들어가 있으면 꺼내고(일하는 중이면 덧붙일 말을 묻는다), 나와 있으면 마크가 커진다.
    func tapMark() {
        stir()
        if !dockState(at: clock).trayShown {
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
        // 글자가 바뀔 때마다 마크가 한 번 반응한다(타이핑하지 않을 때는 움직이지 않는다)
        if text != dock.text { keystrokes += 1 }
        dock.text = text
        stir()
        updateMention()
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

    // MARK: 커진 마크에서 고른 값

    func setting(_ key: String) -> String { settings[key] ?? "" }

    /// 하나를 골라 둔다. 프로바이더를 바꾸면 그 프로바이더의 첫 모델이 된다. 받침 위의 꼬리표가 따라 바뀐다.
    func choose(_ key: String, _ value: String) {
        if let t = pickTicket {
            // 연 티켓: 그 티켓에 바로 적용한다(다음 턴부터). 프로바이더는 티켓을 만든 뒤 바꿀 수 없다
            if key == "provider" {
                if Self.providerIds[value] != t.snapshot.provider {
                    settings["provider"] = value
                    conformSettings(to: Self.providerIds[value] ?? "claude")
                    liveError("이 티켓은 \(Self.providerLabel(t.snapshot.provider))로 일한다. \(value)는 새 티켓부터 쓴다")
                }
                return
            }
            guard let id = optionId(key, value, provider: t.snapshot.provider) ?? (key == "speed" ? (value == "빠름" ? "on" : "off") : nil) else { return }
            ticketPicks[t.id, default: [:]][key] = value
            live.apply(key, id: id, to: t.id)
            if key == "model" {
                // 모델을 바꾸면 그 모델에 없는 생각 깊이는 기본값으로 돌아간다
                ticketPicks[t.id]?["effort"] = nil
            }
            return
        }
        settings[key] = value
        if key == "provider" { conformSettings(to: Self.providerIds[value] ?? "claude") }
        if key == "model" { conformSettings(to: Self.providerIds[setting("provider")] ?? "claude") }
        dock.model = setting("model")
        dock.captionRest = " · " + setting("provider") + (setting("perm").isEmpty ? "" : " · " + setting("perm")) + (setting("speed") == "빠름" ? " · 빠름" : "")
    }

    /// 명령을 고르면 채우는 자리의 맨 앞에 들어간다(이미 있던 명령은 바뀐다).
    func useCommand(_ cmd: String) {
        var rest = dock.text
        if rest.hasPrefix("/") { rest = String(rest.drop { $0 != " " }).trimmingCharacters(in: .whitespaces) }
        dock.text = cmd + " " + rest
    }
}
