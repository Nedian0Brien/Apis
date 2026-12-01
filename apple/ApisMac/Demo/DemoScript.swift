import Foundation

#if APIS_DEMO

/// 새 턴 재생. 시안 작업대 장면(design `src/canvas.js`의 run)의 시각표를 그대로 따른다.
/// 예시 대화의 셋째 턴을 걸음마다 그 시각에 대화 줄에 놓는다. 12.66초에 마크가 묻고(받침에서도), 답에 따라 두 갈래로 끝난다:
/// 「이 화면만」(시안 주소 `#answer1`, 답이 없으면 13.86초에 캔버스 쪽에서 이렇게 답한 것으로 둔다)과 「같이 바꾸기」(기록 화면도 고친다).
struct DemoScript {
    /// 물음 전까지의 걸음 시각: 캔버스 읽기, 말, 브라우저, 읽기, 수정, 브라우저.
    static let lead: [Double] = [0.5, 2.95, 3.4, 7.0, 8.8, 10.85]
    /// 마크가 묻는 시각(방금의 도구를 끝낸다)과, 답이 없을 때 캔버스 쪽에서 답하는 시각.
    static let askAt = 12.66, autoAnswerAt = 13.86

    /// 답한 시각, 고른 것(0 같이 바꾸기, 1 이 화면만), 대화 줄에 남는 답의 글.
    var answerAt = DemoScript.autoAnswerAt
    var choice = 1
    var label = "이 화면만"

    let base: Turn
    let stepTimes: [Double]
    let endAt: Double

    init?(base three: Turn, answerAt: Double = DemoScript.autoAnswerAt, choice: Int = 1, label: String = "이 화면만") {
        // 예시 대화의 셋째 턴(캔버스 표시 걸음이 있는 턴)만 재생한다
        guard let check = Scenario.step(three, "check") else { return nil }
        self.answerAt = answerAt; self.choice = choice; self.label = label
        let a = answerAt
        var drafts: [Draft] = three.steps.prefix(Self.lead.count).map { step in
            switch step {
            case .say(_, let text): .say(text)
            case .user(_, let text): .user(text)
            case .tool(let t): .tool(t)
            }
        }
        var times = Self.lead
        if choice == 0 {
            drafts += [.say(Scenario.ask), .user(label), .tool(Scenario.both.step), .tool(check), .say(Scenario.both.answer)]
            times += [a, a, a + 0.5, a + 3.8, a + 3.8]
        } else {
            drafts += [.say(Scenario.ask), .user(label), .tool(check), .say(three.answer ?? "")]
            times += [a, a, a + 1.3, a + 1.3]
        }
        var b = Turn(id: three.id, request: three.request, time: three.time, tokens: three.tokens, drafts)
        b.att = three.att
        base = b
        stepTimes = times
        endAt = times.last ?? 0
    }

    var mergeAt: Double { endAt + 0.2 }
    /// 다 끝나고 화면이 멎는 시각.
    var duration: Double { endAt + 4.4 }
    /// 레일 마크의 몸짓(시각, 몸짓).
    var moods: [(Double, Mood)] {
        [(0, .prep), (0.5, .think), (3.4, .work), (Self.askAt, .ask), (answerAt, .work), (endAt, .speak), (endAt + 1.3, .done), (endAt + 3.1, .awake)]
    }

    /// 시각 τ(재생을 시작한 뒤의 초)의 셋째 턴.
    func turn(at tau: Double) -> Turn {
        var t = base
        let n = stepTimes.filter { $0 <= tau }.count
        t.steps = Array(base.steps.prefix(n))
        t.done = tau >= endAt
        return t
    }

    func mood(at tau: Double) -> Mood { moods.last { $0.0 <= tau }?.1 ?? .awake }

    /// 도구 i가 끝나는 시각: 다음 걸음이 놓일 때. 물을 때는 그 전에 끝난다.
    private func landed(_ i: Int) -> Double {
        var l = i + 1 < stepTimes.count ? stepTimes[i + 1] : endAt
        if stepTimes[i] < Self.askAt, l > Self.askAt { l = Self.askAt }
        return l
    }

    /// 줄이 나타나는 움직임에 쓰는 시각들. start는 재생을 시작한 시각(절대 초)이다.
    func motion(start: Double, now: Double) -> ChatMotion {
        var m = ChatMotion(now: now)
        m.born[base.id] = start
        for (i, step) in base.steps.enumerated() where i < stepTimes.count {
            m.born[step.id] = start + stepTimes[i]
            if step.tool != nil { m.landed[step.id] = start + landed(i) }
        }
        m.born[base.id + "-answer"] = start + endAt
        return m
    }

    /// 레일 마크가 시각표대로 그 시각까지 지나온 일을 밟는다: 몸짓, 움츠림, 도구를 쓰는 동안의 벌어짐.
    /// 시각만으로 모습이 정해지므로 실제 재생과 멈춰 찍은 그림이 같다.
    @MainActor
    func drive(_ c: CreatureModel, start: Double, now: Double) {
        var events: [(Double, (CreatureModel, Double) -> Void)] = []
        for (t, m) in moods { events.append((t, { $0.feel(m, at: $1) })) }
        var squeezes = Set(stepTimes); squeezes.insert(0); squeezes.insert(mergeAt)
        for t in squeezes { events.append((t, { $0.settle(at: $1) })) }
        for (i, step) in base.steps.enumerated() where i < stepTimes.count {
            guard let tool = step.tool else { continue }
            events.append((stepTimes[i], { $0.unfurl(tool.kind.rawValue, at: $1) }))
            events.append((landed(i), { $0.furl(at: $1) }))
        }
        // 같은 시각의 일은 넣은 차례대로(도구가 시작하자마자 끝나면 벌어졌다 닫힌다)
        let ordered = events.enumerated().sorted { ($0.element.0, $0.offset) < ($1.element.0, $1.offset) }.map(\.element)
        for (t, apply) in ordered where start + t <= now {
            c.advance(to: start + t)
            apply(c, start + t)
        }
    }

    /// 재생 중의 받침: 일하는 동안 들어가 있고, 물을 때 결정 요청을 싣고 나온다. 캔버스 쪽에서 답하면 거둬지고,
    /// 받침에서 답하면 싣고 감긴다. 턴이 끝나면 쉬는 모습으로 돌아온다(시안 `dockNode`의 working, ask, unask, reel).
    func dock(start: Double, tau: Double, answeredInDock: Bool) -> DockState {
        var s = DockState()
        guard tau < endAt else { return s }
        s.working = true
        s.trayShown = false
        // 받침이 들어가 있는 동안 선 위에는 멈춤만 있다
        s.question = ""
        if tau >= Self.askAt && tau < answerAt {
            s.asking = Scenario.askPick
            s.question = Scenario.askPick.question
            s.trayShown = true
            s.drawAt = start + Self.askAt
        } else if answeredInDock && tau >= answerAt && tau < answerAt + 0.54 {
            s.asking = Scenario.askPick
            s.question = Scenario.askPick.question
            s.trayShown = true
            s.reelAt = start + answerAt
        }
        return s
    }
}

#endif
