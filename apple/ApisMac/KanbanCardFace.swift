import SwiftUI

/// 칸반 카드의 모습: 요청의 고리 → 선 → 마크(상태의 몸짓), 이름, 시각, 마지막 한 줄.
/// 값만 받아 그린다. Mac 칸반(`KanbanCard`)과 iPhone·iPad 판이 함께 쓴다.
struct KanbanCardFace: View {
    let ticket: TicketRow
    let titleLines: Int
    let lineLines: Int
    let size: CGSize
    /// 이름 아래 작은 글. 기본은 시각, 폰은 프로젝트 · 시각
    var meta: String?
    var hops = 0
    /// 포인터가 올라 있다(Mac). 마크가 포인터 쪽을 보고 카드 테두리가 옅은 포인트 색이 된다
    var over = false
    /// 지금 보는 티켓: 포인트 색 테두리
    var enterable = false
    /// 새로 생긴 카드가 나타난 정도(0~1)
    var born = 1.0
    var hidden = false

    static let mood: [TicketRow.State: Mood] = [.ask: .ask, .new: .done, .run: .work, .idle: .awake, .done: .awake]

    /// 카드의 높이와 이름·마지막 줄의 줄 수(각각 두 줄까지)
    @MainActor static func measure(_ t: TicketRow, width: Double) -> (height: Double, titleLines: Int, lineLines: Int) {
        let tw = width - 60
        let tl = min(2, TextMeasure.lines(t.name, size: 14, width: tw))
        let ll = min(2, TextMeasure.lines(t.line, size: 13, width: tw))
        return (10 + Double(tl) * 20 + 17 + 8 + max(30, Double(ll) * 18) + 9, tl, ll)
    }

    var body: some View {
        let t = ticket, r = size
        ZStack(alignment: .topLeading) {
            // 거터: 고리(10, 위 5), 선(1.5), 마크(30, 아래)
            Rectangle().fill(Tok.railLine).frame(width: 1.5, height: max(0, r.height - 9 - 15 - 20)).offset(x: 4 + 18 - 0.75, y: 10 + 10)
            Circle().fill(Tok.panel).overlay(Circle().strokeBorder(Tok.dim, lineWidth: 1.5)).frame(width: 10, height: 10).offset(x: 4 + 13, y: 10 + 5)
            CreatureView(mood: t.project.isEmpty ? .think : Self.mood[t.state] ?? .awake, seed: UInt64(t.name.unicodeScalars.reduce(7) { ($0 &* 31 &+ UInt64($1.value)) % 9973 }), desync: true,
                         hops: hops, pointer: over ? CGSize(width: 0, height: -15) : nil, quiet: !over)
                .frame(width: 30, height: 30)
                .offset(x: 4 + 3, y: r.height - 9 - 30)
            VStack(alignment: .leading, spacing: 0) {
                Text(t.name).font(.system(size: 14, weight: .semibold)).foregroundStyle(Tok.fg).lineLimit(2)
                    .frame(height: Double(titleLines) * 20, alignment: .leading)
                Text(meta ?? t.when).font(.system(size: 12)).foregroundStyle(Tok.muted).lineLimit(1).frame(height: 17)
                Text(t.line).font(.system(size: 13)).foregroundStyle(Tok.sub).lineLimit(2)
                    .frame(height: max(30, Double(lineLines) * 18)).padding(.top, 8)
            }
            .frame(width: r.width - 60, alignment: .leading)
            .offset(x: 4 + 36 + 8, y: 10)
        }
        .frame(width: r.width, height: r.height, alignment: .topLeading)
        .background(Tok.panel, in: RoundedRectangle(cornerRadius: 12))
        // 지금 보는 티켓은 포인트 색 테두리, 다른 카드는 포인터를 올리면 옅은 포인트 색
        .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(enterable ? (over ? Tok.accentText : Tok.accent) : over ? Tok.accent : Tok.line, lineWidth: enterable ? 1.5 : 1))
        .opacity(hidden ? 0 : born)
        .scaleEffect(hidden ? 0.92 : 0.92 + 0.08 * born)
    }
}

/// 작은 마크(.sm): 16 상자에 테두리 육각형(선 2.2, 노드 선 색)과 가운데 육각형(상태 색).
struct SmallMark: View {
    let tint: ThemeColor
    var body: some View {
        Canvas { ctx, size in
            let k = size.width / 16
            func hex(_ pts: [(Double, Double)]) -> Path { var p = Path(); p.addLines(pts.map { CGPoint(x: $0.0 * k, y: $0.1 * k) }); p.closeSubpath(); return p }
            let ring = hex([(8, 1.2), (13.9, 4.6), (13.9, 11.4), (8, 14.8), (2.1, 11.4), (2.1, 4.6)])
            let eye = hex([(8, 5.4), (10.25, 6.7), (10.25, 9.3), (8, 10.6), (5.75, 9.3), (5.75, 6.7)])
            ctx.stroke(ring, with: .style(Tok.nodeLine), style: StrokeStyle(lineWidth: 2.2 * k, lineJoin: .round))
            ctx.fill(eye, with: .style(tint))
        }
    }
}

