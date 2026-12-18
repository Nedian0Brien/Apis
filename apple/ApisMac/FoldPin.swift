import Foundation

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
