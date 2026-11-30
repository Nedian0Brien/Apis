import Foundation

/// 새 턴 재생. 시안 작업대 장면(design `src/canvas.js`의 run, 주소 `#answer1`: 「이 화면만」으로 답함)의 시각표를 그대로 따른다.
/// 예시 대화의 셋째 턴을 걸음마다 그 시각에 대화 줄에 놓는다. 캔버스와 갈라져 나가는 작은 마크는 작업대 단계에서 붙는다.
enum LiveScript {
    /// 셋째 턴의 걸음이 놓이는 시각(초). 걸음 순서: 캔버스 읽기, 말, 브라우저, 읽기, 수정, 브라우저, 물음(말), 사람의 답, 표시, 답.
    static let stepTimes: [Double] = [0.5, 2.95, 3.4, 7.0, 8.8, 10.85, 13.86, 13.86, 15.16, 15.16]
    /// 물을 때(마크 곁에서 묻기 시작): 방금의 도구를 끝낸다.
    static let askAt = 12.66
    /// 턴이 끝나 답을 놓는 시각과 작은 마크가 돌아와 합쳐지는 시각.
    static var endAt: Double { stepTimes.last ?? 0 }
    static let mergeAt = 15.16 + 0.2
    /// 레일 마크의 몸짓(시각, 몸짓).
    static let moods: [(Double, Mood)] = [(0, .prep), (0.5, .think), (3.4, .work), (12.66, .ask), (13.86, .work), (15.16, .speak), (16.46, .done), (18.26, .awake)]
    /// 다 끝나고 화면이 멎는 시각.
    static let duration = 19.5

    /// 시각 τ(재생을 시작한 뒤의 초)의 셋째 턴.
    static func turn(_ base: Turn, at tau: Double) -> Turn {
        var t = base
        let n = stepTimes.filter { $0 <= tau }.count
        t.steps = Array(base.steps.prefix(n))
        t.done = tau >= endAt
        return t
    }

    static func mood(at tau: Double) -> Mood { moods.last { $0.0 <= tau }?.1 ?? .awake }

    /// 레일 마크가 움츠렸다 편 횟수: 갈라져 나올 때, 걸음이 놓일 때마다(같은 시각은 한 번), 합쳐질 때.
    static func settles(at tau: Double) -> Int {
        var times = Set(stepTimes.filter { $0 <= tau })
        if tau >= 0 { times.insert(0) }
        if tau >= mergeAt { times.insert(mergeAt) }
        return times.count
    }

    /// 줄이 나타나는 움직임에 쓰는 시각들. start는 재생을 시작한 시각(절대 초)이다.
    static func motion(_ base: Turn, start: Double, now: Double) -> ChatMotion {
        var m = ChatMotion(now: now)
        m.born[base.id] = start
        for (i, step) in base.steps.enumerated() where i < stepTimes.count {
            m.born[step.id] = start + stepTimes[i]
        }
        // 도구는 다음 걸음이 놓일 때 끝난다. 물을 때는 그 전에 끝난다.
        for (i, step) in base.steps.enumerated() where step.tool != nil {
            var landed = i + 1 < stepTimes.count ? stepTimes[i + 1] : endAt
            if stepTimes[i] < askAt, landed > askAt { landed = askAt }
            m.landed[step.id] = start + landed
        }
        m.born[base.id + "-answer"] = start + endAt
        return m
    }

    /// 레일 마크가 시각표대로 그 시각까지 지나온 일을 밟는다: 몸짓, 움츠림, 도구를 쓰는 동안의 벌어짐.
    /// 시각만으로 모습이 정해지므로 실제 재생과 멈춰 찍은 그림이 같다.
    @MainActor
    static func drive(_ c: CreatureModel, base: Turn, start: Double, now: Double) {
        var events: [(Double, (CreatureModel, Double) -> Void)] = []
        for (t, m) in moods { events.append((t, { $0.feel(m, at: $1) })) }
        var squeezes = Set(stepTimes); squeezes.insert(0); squeezes.insert(mergeAt)
        for t in squeezes { events.append((t, { $0.settle(at: $1) })) }
        for (i, step) in base.steps.enumerated() where i < stepTimes.count {
            guard let tool = step.tool else { continue }
            var landed = i + 1 < stepTimes.count ? stepTimes[i + 1] : endAt
            if stepTimes[i] < askAt, landed > askAt { landed = askAt }
            events.append((stepTimes[i], { $0.unfurl(tool.kind.rawValue, at: $1) }))
            events.append((landed, { $0.furl(at: $1) }))
        }
        // 같은 시각의 일은 넣은 차례대로(도구가 시작하자마자 끝나면 벌어졌다 닫힌다)
        let ordered = events.enumerated().sorted { ($0.element.0, $0.offset) < ($1.element.0, $1.offset) }.map(\.element)
        for (t, apply) in ordered where start + t <= now {
            c.advance(to: start + t)
            apply(c, start + t)
        }
    }

    /// 지금 쓰는 도구(레일 마크가 벌어져 그 그림을 그린다).
    static func tool(_ base: Turn, at tau: Double) -> String? {
        for (i, step) in base.steps.enumerated() where i < stepTimes.count {
            guard let tool = step.tool, stepTimes[i] <= tau else { continue }
            var landed = i + 1 < stepTimes.count ? stepTimes[i + 1] : endAt
            if stepTimes[i] < askAt, landed > askAt { landed = askAt }
            if tau < landed { return tool.kind.rawValue }
        }
        return nil
    }
}
