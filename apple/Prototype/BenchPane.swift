import SwiftUI

/// 작업대 칸: 끝없는 캔버스(6단계에서 채운다).
struct BenchPane: View {
    let model: ZoomModel
    let metrics: WindowMetrics
    let now: Date

    var body: some View { Rectangle().fill(Tok.panel) }
}
