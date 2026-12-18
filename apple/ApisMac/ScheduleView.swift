import ApisProtocol
import ApisSync
import SwiftUI

/// 예약 작업: 정한 때마다 에이전트에게 같은 일을 시킨다. 데몬의 schedule 서비스(schedule/create·list·pause·resume·delete·run-once)를 쓴다.
/// 앱이 꺼져 있어도 데몬이 돌리면 그 시각에 새 티켓(또는 고른 티켓)이 일한다.
@MainActor
@Observable
final class ScheduleData {
    typealias Item = ScheduleCreateResponsePayloadSchedule
    var items: [Item] = []
    var loading = false
    var error: String?
    var busy: String?

    @ObservationIgnored let store: AgentStore
    init(store: AgentStore) { self.store = store }

    func load() async {
        loading = true
        defer { loading = false }
        do {
            let r = try await store.conn.request({ id in ScheduleListRequest(requestId: id) }, as: ScheduleListResponse.self)
            error = r.payload.error
            items = r.payload.schedules.sorted { ($0.nextRunAt ?? "~") < ($1.nextRunAt ?? "~") }
        } catch {
            self.error = error.localizedDescription
        }
    }

    func create(_ q: ScheduleCreateRequest) async -> Bool {
        busy = "create"
        defer { busy = nil }
        do {
            let r = try await store.conn.request({ id in var x = q; x.requestId = id; return x }, as: ScheduleCreateResponse.self)
            if let e = r.payload.error { error = e; return false }
            error = nil
            await load()
            return true
        } catch {
            self.error = error.localizedDescription
            return false
        }
    }

    /// 멈춤·다시·지우기·지금 한 번: 응답의 error만 본다
    func act(_ id: String, _ kind: String) async {
        busy = id
        defer { busy = nil }
        do {
            let r: JSONValue = try await store.conn.request { rid in
                switch kind {
                case "pause": (try? JSONValue.from(SchedulePauseRequest(requestId: rid, scheduleId: id))) ?? .null
                case "resume": (try? JSONValue.from(ScheduleResumeRequest(requestId: rid, scheduleId: id))) ?? .null
                case "delete": (try? JSONValue.from(ScheduleDeleteRequest(requestId: rid, scheduleId: id))) ?? .null
                default: (try? JSONValue.from(ScheduleRunOnceRequest(requestId: rid, scheduleId: id))) ?? .null
                }
            }
            if let e = r["payload"]?["error"]?.stringValue { error = e } else { error = nil }
        } catch {
            self.error = error.localizedDescription
        }
        await load()
    }

    // MARK: 말로

    static let presets: [(String, ScheduleCreateRequestCadence)] = [
        // 매시간도 cron으로: 데몬의 every는 옛 저장 형식 호환용이고 만들자마자 한 번 돈다
        ("매시간", .cron(.init(expression: "0 * * * *", timezone: TimeZone.current.identifier))),
        ("매일 오전 9시", .cron(.init(expression: "0 9 * * *", timezone: TimeZone.current.identifier))),
        ("평일 오전 9시", .cron(.init(expression: "0 9 * * 1-5", timezone: TimeZone.current.identifier))),
        ("매주 월요일 오전 9시", .cron(.init(expression: "0 9 * * 1", timezone: TimeZone.current.identifier))),
    ]

    static func cadenceText(_ c: ScheduleCreateRequestCadence) -> String {
        switch c {
        case .every(let e):
            let m = e.everyMs / 60_000
            return m % 1440 == 0 ? "\(m / 1440)일마다" : m % 60 == 0 ? "\(m / 60)시간마다" : "\(m)분마다"
        case .cron(let c):
            if let p = presets.first(where: { if case .cron(let x) = $0.1 { return x.expression == c.expression }; return false }) { return p.0 }
            return "cron " + c.expression
        case .unrecognized: return "알 수 없는 주기"
        }
    }

    static func whenText(_ iso: String?) -> String? {
        guard let iso, let d = TimelineMapper.parseDate(iso) else { return nil }
        let f = DateFormatter()
        f.locale = Locale(identifier: "ko_KR")
        f.dateFormat = Calendar.current.isDateInToday(d) ? "오늘 a h:mm" : Calendar.current.isDateInTomorrow(d) ? "내일 a h:mm" : "M월 d일 a h:mm"
        return f.string(from: d)
    }
}

struct ScheduleView: View {
    let model: ZoomModel
    @Bindable var data: ScheduleData
    @State private var prompt = ""
    @State private var cadence = 1
    @State private var cron = ""
    @State private var target = "new"
    @State private var project = ""
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text("예약 작업").font(.system(size: 14.5, weight: .semibold)).foregroundStyle(Tok.fg)
                Spacer()
            }
            .padding(.leading, SettingsView.edge).padding(.top, PaperShape.inset).frame(height: WindowMetrics.top)
            .overlay(alignment: .bottom) { Rectangle().fill(Tok.line).frame(height: 1) }
            ScrollView {
                VStack(alignment: .leading, spacing: 36) {
                    composer
                    list
                }
                .frame(maxWidth: 640, alignment: .leading)
                .padding(.leading, SettingsView.edge).padding(.trailing, 40).padding(.top, 32).padding(.bottom, 80)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .background(alignment: .top) {
            VStack(spacing: 0) { LinearGradient(colors: [Tok.panelTop.color(scheme), Tok.panel.color(scheme)], startPoint: .top, endPoint: .bottom).frame(height: 200); Rectangle().fill(Tok.panel) }
        }
        .onExitCommand { model.schedulesOpen = false }
        .task {
            if project.isEmpty { project = model.live.targetProject ?? model.live.knownProjects.first ?? NSHomeDirectory() }
            await data.load()
        }
    }

    // MARK: 새 예약

    private var composer: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("새 예약").font(.system(size: 15.5, weight: .semibold)).foregroundStyle(Tok.fg).frame(height: 28)
            ZStack(alignment: .topLeading) {
                if prompt.isEmpty {
                    Text("정한 때마다 시킬 일").font(.system(size: 14.5)).foregroundStyle(Tok.dim).padding(.top, 9).padding(.leading, 13).allowsHitTesting(false)
                }
                TextEditor(text: $prompt)
                    .font(.system(size: 14.5)).scrollContentBackground(.hidden).foregroundStyle(Tok.fg)
                    .padding(.horizontal, 8).padding(.vertical, 8)
            }
            .frame(height: 84)
            .background(Tok.card, in: RoundedRectangle(cornerRadius: 10))
            .overlay(RoundedRectangle(cornerRadius: 10).strokeBorder(Tok.chipLine, lineWidth: 1))

            HStack(spacing: 8) {
                Menu {
                    ForEach(ScheduleData.presets.indices, id: \.self) { i in Button(ScheduleData.presets[i].0) { cadence = i } }
                    Divider()
                    Button("cron으로 적기") { cadence = -1 }
                } label: { ChipButton(text: cadence >= 0 ? ScheduleData.presets[cadence].0 : "cron", icon: "clock") }
                    .menuStyle(.button).buttonStyle(.plain).menuIndicator(.hidden).fixedSize()
                if cadence < 0 {
                    TextField("분 시 일 월 요일", text: $cron)
                        .textFieldStyle(.plain).font(.system(size: 13, design: .monospaced)).foregroundStyle(Tok.fg)
                        .padding(.horizontal, 10).frame(width: 150, height: 28)
                        .overlay(RoundedRectangle(cornerRadius: 9).strokeBorder(Tok.chipLine, lineWidth: 1))
                }
                Menu {
                    Button("새 티켓") { target = "new" }
                    if let t = model.live.store.agents[model.ticketID] {
                        Button("「" + TimelineMapper.title(of: t, timeline: nil) + "」에 보내기") { target = t.id }
                    }
                } label: {
                    ChipButton(text: target == "new" ? "새 티켓" : model.live.store.agents[target].map { TimelineMapper.title(of: $0, timeline: nil) } ?? "새 티켓", icon: "board")
                }
                .menuStyle(.button).buttonStyle(.plain).menuIndicator(.hidden).fixedSize()
                if target == "new" {
                    Menu {
                        ForEach(model.live.knownProjects, id: \.self) { p in Button(URL(fileURLWithPath: p).lastPathComponent) { project = p } }
                    } label: { ChipButton(text: URL(fileURLWithPath: project).lastPathComponent + "에서", icon: "folder") }
                        .menuStyle(.button).buttonStyle(.plain).menuIndicator(.hidden).fixedSize()
                }
                Spacer(minLength: 8)
                Button { Task { await create() } } label: {
                    ChipButton(text: data.busy == "create" ? "만드는 중" : "예약하기", pri: true)
                }
                .buttonStyle(.plain)
                .disabled(prompt.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || data.busy != nil || (cadence < 0 && cron.split(separator: " ").count != 5))
                .opacity(prompt.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? 0.5 : 1)
            }
            if let e = data.error {
                Text(e).font(.system(size: 12.5)).foregroundStyle(Tok.minus).textSelection(.enabled)
            }
        }
    }

    private func create() async {
        let text = prompt.trimmingCharacters(in: .whitespacesAndNewlines)
        let c: ScheduleCreateRequestCadence = cadence >= 0 ? ScheduleData.presets[cadence].1 : .cron(.init(expression: cron.trimmingCharacters(in: .whitespaces), timezone: TimeZone.current.identifier))
        let t: ScheduleCreateRequestTarget
        if target != "new" {
            t = .agent(.init(agentId: target))
        } else {
            // 새 티켓의 값: 설정의 새 티켓 값(프로바이더·모델·권한·생각 깊이)
            let s = model.settings
            let provider = ZoomModel.providerIds[s["provider"] ?? ""] ?? "claude"
            let modelId = model.optionId("model", s["model"] ?? "", provider: provider)
            t = .newAgent(.init(config: .init(
                provider: provider, cwd: project, modeId: model.optionId("perm", s["perm"] ?? "", provider: provider), model: modelId,
                thinkingOptionId: model.options("effort", provider: provider, model: modelId).first { $0.label == s["effort"] }?.id,
                title: ZoomModel.titleOf(text)
            )))
        }
        let name = ZoomModel.titleOf(text)
        if await data.create(ScheduleCreateRequest(requestId: "", prompt: text, name: name, cadence: c, target: t)) {
            prompt = ""
        }
    }

    // MARK: 목록

    @ViewBuilder private var list: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 10) {
                Text("예약한 일").font(.system(size: 15.5, weight: .semibold)).foregroundStyle(Tok.fg)
                if data.loading { ProgressView().controlSize(.small) }
            }
            .frame(height: 28).padding(.bottom, 4)
            if data.items.isEmpty, !data.loading {
                Text("아직 없다. 위에서 시킬 일과 때를 정한다").font(.system(size: 13.5)).foregroundStyle(Tok.muted).padding(.vertical, 14)
            }
            ForEach(data.items, id: \.id) { s in row(s) }
        }
    }

    private func row(_ s: ScheduleData.Item) -> some View {
        let paused = s.status == "paused"
        let done = s.status == "completed" || s.status == "expired"
        let where_: String = {
            switch s.target {
            case .agent(let a): return model.live.store.agents[a.agentId].map { "「" + TimelineMapper.title(of: $0, timeline: nil) + "」에" } ?? "티켓에"
            case .newAgent(let n): return URL(fileURLWithPath: n.config.cwd).lastPathComponent + "에서 새 티켓"
            case .unrecognized: return ""
            }
        }()
        let next = ScheduleData.whenText(s.nextRunAt).map { "다음 " + $0 }
        let last = ScheduleData.whenText(s.lastRunAt).map { "지난 " + $0 }
        return HStack(alignment: .top, spacing: 16) {
            VStack(alignment: .leading, spacing: 3) {
                Text(s.name ?? TimelineMapper.firstLine(s.prompt, limit: 60)).font(.system(size: 14.5)).foregroundStyle(paused || done ? Tok.muted : Tok.fg).lineLimit(1)
                Text([ScheduleData.cadenceText(s.cadence), where_, paused ? "멈춤" : done ? "끝남" : next, last].compactMap { $0 }.filter { !$0.isEmpty }.joined(separator: " · "))
                    .font(.system(size: 12.5)).foregroundStyle(Tok.muted).lineLimit(1)
            }
            Spacer(minLength: 12)
            if data.busy == s.id { ProgressView().controlSize(.small).frame(height: 28) }
            HStack(spacing: 6) {
                Button { Task { await data.act(s.id, "run") } } label: { ChipButton(text: "지금 한 번") }.buttonStyle(.plain).disabled(done)
                Button { Task { await data.act(s.id, paused ? "resume" : "pause") } } label: { ChipButton(text: paused ? "다시" : "멈춤") }.buttonStyle(.plain).disabled(done)
                Button {
                    if AppTools.choose("이 예약을 지울까요?", "이미 만든 티켓은 남는다.", buttons: ["지우기", "취소"]) == "지우기" { Task { await data.act(s.id, "delete") } }
                } label: { ChipButton(text: "지우기") }.buttonStyle(.plain)
            }
            .disabled(data.busy != nil)
        }
        .padding(.vertical, 10)
        .overlay(alignment: .bottom) { Rectangle().fill(Tok.line).frame(height: 1) }
    }
}
