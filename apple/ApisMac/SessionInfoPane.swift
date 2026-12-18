import SwiftUI
import ApisProtocol

/// 세션 정보: 오른쪽 칸의 첫 탭. 지금 티켓의 상태, 에이전트, 작업 폴더, 사용량, 시각, 바뀐 파일을 데몬의 실제 값으로 보인다.
/// 값이 없는 줄은 숨긴다(intent_right-panes).
struct SessionInfoPane: View {
    let model: ZoomModel

    var body: some View {
        if let agent = model.live.store.agents[model.ticketID]?.snapshot {
            ScrollView(.vertical) {
                VStack(alignment: .leading, spacing: 22) {
                    head(agent)
                    section("에이전트", rows: agentRows(agent))
                    section("작업 폴더", rows: folderRows(agent))
                    usage(agent)
                    section("시각", rows: timeRows(agent))
                    changes
                    if let metrics = agent.sessionMetrics, !metrics.isEmpty {
                        section("세션", rows: metrics.map { InfoRow(label: $0.label, value: $0.value) })
                    }
                    if let sid = agent.runtimeInfo?.sessionId, !sid.isEmpty {
                        section("세션 ID", rows: [InfoRow(label: "", value: sid, mono: true)])
                    }
                }
                .padding(.horizontal, 18).padding(.top, 18).padding(.bottom, 28)
                .frame(maxWidth: 560, alignment: .leading)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .scrollIndicators(.automatic)
        } else {
            VStack(spacing: 10) {
                SVGIcon(d: WinIcon.d("info")).frame(width: 22, height: 22).foregroundStyle(Tok.dim)
                Text("티켓을 열면 여기에 세션 정보가 보인다").font(.system(size: 13)).foregroundStyle(Tok.muted)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }

    // MARK: 머리

    private func head(_ a: AgentSnapshot) -> some View {
        let row = model.ticketRows.first { $0.name == model.currentName }
        return VStack(alignment: .leading, spacing: 6) {
            Text(model.currentName).font(.system(size: 16, weight: .semibold)).foregroundStyle(Tok.fg)
                .lineLimit(2).fixedSize(horizontal: false, vertical: true)
            HStack(spacing: 7) {
                if let row {
                    Circle().fill(row.state.tint).frame(width: 7, height: 7)
                    Text(Tickets.columns.first { $0.0 == row.state }?.1 ?? "").font(.system(size: 12.5)).foregroundStyle(Tok.sub)
                }
                if a.status == "error", let err = a.lastError, !err.isEmpty {
                    Text(err).font(.system(size: 12.5)).foregroundStyle(Tok.minus).lineLimit(2)
                }
            }
        }
    }

    // MARK: 줄

    private func agentRows(_ a: AgentSnapshot) -> [InfoRow] {
        var rows = [InfoRow(label: "제공자", value: ZoomModel.providerLabel(a.provider), logo: a.provider)]
        if let m = a.model ?? a.runtimeInfo?.model, !m.isEmpty { rows.append(InfoRow(label: "모델", value: ZoomModel.modelLabel(m))) }
        if let mode = a.currentModeId, !mode.isEmpty {
            rows.append(InfoRow(label: "권한", value: a.availableModes.first { $0.id == mode }.map { ZoomModel.modeNames[$0.id] ?? $0.label } ?? ZoomModel.modeLabel(mode)))
        }
        return rows
    }

    private func folderRows(_ a: AgentSnapshot) -> [InfoRow] {
        var rows = [InfoRow(label: "폴더", value: Self.home(a.cwd), mono: true)]
        if let b = model.branchName { rows.append(InfoRow(label: "브랜치", value: b, mono: true)) }
        if let root = model.live.store.agents[model.ticketID]?.project?.checkout["mainRepoRoot"]?.stringValue, !root.isEmpty, root != a.cwd {
            rows.append(InfoRow(label: "원래 레포", value: Self.home(root), mono: true))
        }
        return rows
    }

    private func timeRows(_ a: AgentSnapshot) -> [InfoRow] {
        var rows: [InfoRow] = []
        if let d = TimelineMapper.parseDate(a.createdAt) { rows.append(InfoRow(label: "시작", value: Self.stamp(d) + " · " + TimelineMapper.when(a.createdAt))) }
        let last = a.lastUserMessageAt ?? a.updatedAt
        if !last.isEmpty, TimelineMapper.parseDate(last) != nil { rows.append(InfoRow(label: "마지막 활동", value: TimelineMapper.when(last))) }
        return rows
    }

    // MARK: 사용량

    @ViewBuilder private func usage(_ a: AgentSnapshot) -> some View {
        let u = a.lastUsage
        let rows = [
            u?.inputTokens.map { InfoRow(label: "입력 토큰", value: Self.count($0) + ((u?.cachedInputTokens).map { $0 > 0 ? " (캐시 " + Self.count($0) + ")" : "" } ?? "")) },
            u?.outputTokens.map { InfoRow(label: "출력 토큰", value: Self.count($0)) },
            u?.totalCostUsd.map { InfoRow(label: "비용", value: String(format: "$%.2f", $0)) },
        ].compactMap { $0 }
        let ctx: (Double, Double)? = (u?.contextWindowUsedTokens).flatMap { used in (u?.contextWindowMaxTokens).flatMap { $0 > 0 ? (used, $0) : nil } }
        if ctx != nil || !rows.isEmpty {
            VStack(alignment: .leading, spacing: 8) {
                label("사용량")
                if let (used, max) = ctx {
                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Text("컨텍스트").font(.system(size: 12.5)).foregroundStyle(Tok.muted)
                            Spacer(minLength: 8)
                            Text("\(Self.count(used)) / \(Self.count(max)) · \(Int((used / max * 100).rounded()))%")
                                .font(.system(size: 12.5).monospacedDigit()).foregroundStyle(Tok.fg)
                        }
                        GeometryReader { g in
                            ZStack(alignment: .leading) {
                                Capsule().fill(Tok.glassChip)
                                Capsule().fill(used / max > 0.85 ? Tok.sand : Tok.accent).frame(width: g.size.width * min(1, used / max))
                            }
                        }
                        .frame(height: 5)
                    }
                    .padding(.horizontal, 12).padding(.vertical, 10)
                    .background(Tok.glassChip, in: RoundedRectangle(cornerRadius: 10))
                }
                if !rows.isEmpty { box(rows) }
            }
        }
    }

    // MARK: 변경

    @ViewBuilder private var changes: some View {
        let files = model.live.panes.files
        if !files.isEmpty {
            VStack(alignment: .leading, spacing: 8) {
                label("커밋하지 않은 변경")
                Button { model.openPane("changes") } label: {
                    HStack(spacing: 8) {
                        SVGIcon(d: WinIcon.d("diff")).frame(width: 14, height: 14).foregroundStyle(Tok.muted)
                        Text("파일 \(files.count)개").font(.system(size: 13)).foregroundStyle(Tok.fg)
                        Text("+\(files.reduce(0) { $0 + $1.added })").font(.system(size: 12.5).monospacedDigit()).foregroundStyle(Tok.plus)
                        Text("−\(files.reduce(0) { $0 + $1.removed })").font(.system(size: 12.5).monospacedDigit()).foregroundStyle(Tok.minus)
                        Spacer(minLength: 0)
                        Text("열기").font(.system(size: 12.5)).foregroundStyle(Tok.muted)
                        SVGIcon(d: WinIcon.d("right")).frame(width: 11, height: 11).foregroundStyle(Tok.dim)
                    }
                    .padding(.horizontal, 12).frame(height: 38)
                    .background(Tok.glassChip, in: RoundedRectangle(cornerRadius: 10))
                    .contentShape(Rectangle())
                }
                .buttonStyle(PressStyle())
            }
        }
    }

    // MARK: 조각

    struct InfoRow: Identifiable {
        var id: String { label + value }
        let label: String
        let value: String
        var mono = false
        var logo: String?
    }

    private func label(_ text: String) -> some View {
        Text(text).font(.system(size: 11.5, weight: .semibold)).foregroundStyle(Tok.muted).padding(.leading, 2)
    }

    @ViewBuilder private func section(_ title: String, rows: [InfoRow]) -> some View {
        if !rows.isEmpty {
            VStack(alignment: .leading, spacing: 8) {
                label(title)
                box(rows)
            }
        }
    }

    private func box(_ rows: [InfoRow]) -> some View {
        VStack(spacing: 0) {
            ForEach(Array(rows.enumerated()), id: \.offset) { i, r in
                HStack(alignment: .firstTextBaseline, spacing: 12) {
                    if !r.label.isEmpty {
                        Text(r.label).font(.system(size: 12.5)).foregroundStyle(Tok.muted).frame(width: 74, alignment: .leading)
                    }
                    HStack(spacing: 6) {
                        if let logo = r.logo, ProviderLogo.has(logo) { ProviderLogo(name: logo, size: 13).alignmentGuide(.firstTextBaseline) { $0[.bottom] - 2 } }
                        Text(r.value)
                            .font(r.mono ? .system(size: 12, design: .monospaced) : .system(size: 13))
                            .foregroundStyle(Tok.fg)
                            .lineLimit(r.mono ? 2 : 1).truncationMode(.middle)
                            .textSelection(.enabled)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding(.horizontal, 12).padding(.vertical, 9)
                .overlay(alignment: .top) { if i > 0 { Rectangle().fill(Tok.glassLine).frame(height: 1).padding(.leading, 12) } }
            }
        }
        .background(Tok.glassChip, in: RoundedRectangle(cornerRadius: 10))
    }

    static func home(_ path: String) -> String {
        let h = NSHomeDirectory()
        return path.hasPrefix(h) ? "~" + path.dropFirst(h.count) : path
    }

    static func stamp(_ d: Date) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "ko_KR")
        f.dateFormat = Calendar.current.isDateInToday(d) ? "a h:mm" : "M월 d일 a h:mm"
        return f.string(from: d)
    }

    static func count(_ v: Double) -> String {
        if v >= 1_000_000 { return String(format: "%.1fM", v / 1_000_000) }
        if v >= 1_000 { return String(format: "%.1fk", v / 1_000) }
        return String(Int(v))
    }
}
