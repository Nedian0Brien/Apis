import Foundation

/// 일하는 동안 마크가 대화 줄에서 설 자리. 기준: design 채팅 모션 시안(`chat-motion.html`)의 moveTo.
/// 마크는 지금 쓰는 줄로 내려가 낱말이 차는 줄을 따라 내려가고, 도구를 쓰는 동안은 그 도구의 자리에서 도구 그림을 펼친다.
/// 자리를 옮길 때는 0.75초 --glide로 미끄러진다. 놓인 시각이 없는 줄(처음 받은 타임라인)은 이미 지나간 자리다.
struct MarkSpot: Equatable {
    /// 대화 줄 좌표(스크롤 전)의 마크 가운데 높이
    var y: Double
    /// 펼칠 도구 그림(실행 중인 도구의 종류)
    var tool: String?
    /// 말을 쓰는 중
    var writing = false

    static let glide = 0.75

    @MainActor
    static func live(_ layout: ChatLayout, motion: ChatMotion?, now t: Double) -> MarkSpot? {
        guard let box = layout.turns.last, box.live else { return nil }
        typealias M = ChatMetrics
        let processTop = box.top + box.processTop - M.foldRise * (1 - box.open)
        // 자리와 그 자리에 간 시각(없으면 이미 지나간 자리)
        var path: [(at: Double, y: Double, tool: String?, writing: Bool)] = []
        func born(_ id: String) -> Double { motion?.born[id] ?? -.infinity }
        for row in box.rows {
            let top = processTop + row.top
            switch row.content {
            case .say(let text, let lines):
                // 첫 줄의 가운데로 가서, 낱말이 다음 줄로 넘어갈 때마다 그 줄로 내려간다
                let b = born(row.id), n = max(1, text.split(separator: " ").count)
                let done = b + ChatMotion.wordLead + ChatMotion.wordDelay(n) + 0.55
                for k in 0..<max(1, lines) {
                    let word = Int((Double(k) / Double(max(1, lines)) * Double(n)).rounded())
                    let at = k == 0 ? b : b + ChatMotion.wordLead + ChatMotion.wordDelay(word)
                    path.append((at, top + M.sayTop + (Double(k) + 0.5) * M.lineBox, nil, t < done))
                }
            case .user:
                continue
            case .run(let run):
                let packShown = M.packHeight * (1 - box.fold.spread)
                for card in run.cards {
                    let y = box.fold.spread >= 0.5
                        ? top + packShown + card.top + M.hexTop + 16.5
                        : top + M.packHeight / 2
                    path.append((born(card.id), y, card.running ? card.step.kind.rawValue : nil, false))
                }
            }
        }
        // 아직 걸음이 없으면 작업 줄 아래 첫 줄의 자리
        guard !path.isEmpty else { return MarkSpot(y: processTop + M.sayTop + M.lineBox / 2) }
        let shown = path.filter { $0.at <= t }
        guard let cur = shown.last ?? path.first else { return nil }
        // 미끄러지는 중에 새 자리가 오면 그때 보이던 자리에서 다시 출발한다(시안은 CSS 전환이라 그렇다)
        var y = shown.first?.y ?? cur.y
        for k in shown.indices.dropFirst() {
            // 이미 지나간 자리(놓인 시각이 없는 줄)는 그 자리에 있었던 것으로 둔다
            guard shown[k].at.isFinite else { y = shown[k].y; continue }
            let next = k + 1 < shown.count ? shown[k + 1].at : t
            y = y + (shown[k].y - y) * ChatMotion.glide(clamp01((min(t, next) - shown[k].at) / glide))
        }
        return MarkSpot(y: y, tool: cur.tool, writing: cur.writing)
    }
}
