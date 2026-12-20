import SwiftUI

// 칸반: 확대 0단계. 기준: design `src/board.css`, `src/board.js`, `src/build_layout.py`(drawBoard, enter, leave).
// 판은 사이드바를 넓힌 것이다. 열은 상태, 줄은 프로젝트(사이드바의 두 묶음이 판의 두 축). 카드는 대화 줄의 끝을 멀리서 본 모습이다:
// 요청의 고리에서 선이 내려와 마크에서 끝나고, 마크 옆에 마지막 한 줄이 붙는다. 상태는 에이전트가 정하므로 카드를 끌어 옮기지 않는다.
// 사람이 하는 일은 들어가기와 끝내기다. 새 티켓은 판 아래의 마크에게 시켜 만든다.

/// 칸반의 자리. 판(내용) 좌표: 왼쪽 위가 판의 안쪽 원점(위 여백 4, 옆 18).
struct KanbanLayout {
    struct Card { let ticket: TicketRow; let rect: CGRect; let titleLines: Int; let lineLines: Int }
    let size: CGSize
    let colX: [Double]
    let colW: [Double]
    let laneW: Double
    var lanes: [(name: String?, top: Double, height: Double)] = []
    var cards: [Card] = []
    var dones: [(TicketRow, CGRect)] = []
    var addTop = 0.0
    var height = 0.0
    static let top = WindowMetrics.top, header = 40.0, pad = 18.0, gap = 12.0
    /// 고른 프로젝트 폴더의 이름(설정의 프로젝트 목록, 첫 실행 안내에서 고른 폴더)
    static var saved: [String] { (UserDefaults.standard.stringArray(forKey: "projects") ?? []).map { URL(fileURLWithPath: $0).lastPathComponent } }

    @MainActor init(tickets: [TicketRow], saved: [String], size: CGSize) {
        self.size = size
        let w = size.width
        laneW = w < 1300 ? 96 : w > 1600 ? 120 : 104
        let doneW = w < 1300 ? 150.0 : w > 1600 ? 220 : 188
        let fr = (w - 2 * Self.pad - laneW - doneW - 5 * Self.gap) / 4
        var x = Self.pad + laneW + Self.gap
        var xs: [Double] = [], ws: [Double] = []
        for i in 0..<5 { xs.append(x); let cw = i < 4 ? fr : doneW; ws.append(cw); x += cw + Self.gap }
        colX = xs; colW = ws
        var y = 4 + Self.header
        let seeking = tickets.contains { $0.project.isEmpty }
        // 프로젝트 줄: 티켓이 놓인 순서대로
        var projects: [String] = []
        for t in tickets where !t.project.isEmpty && !projects.contains(t.project) { projects.append(t.project) }
        // 고른 프로젝트는 티켓이 없어도 줄을 둔다
        for p in saved where !projects.contains(p) { projects.append(p) }
        let names: [String?] = (seeking ? [nil] : []) + projects.map { Optional($0) }
        for name in names {
            var cellH: [Double] = []
            for (ci, col) in Tickets.columns.enumerated() {
                let mine = tickets.filter { $0.state == col.0 && ($0.project.isEmpty ? nil : $0.project) == name }
                var cy = y + 1 + 8
                for t in mine {
                    if col.0 == .done {
                        dones.append((t, CGRect(x: xs[ci], y: cy, width: ws[ci], height: 30))); cy += 30 + 8
                    } else {
                        let tw = ws[ci] - 60
                        let tl = min(2, TextMeasure.lines(t.name, size: 14, width: tw))
                        let ll = min(2, TextMeasure.lines(t.line, size: 13, width: tw))
                        let h = 10 + Double(tl) * 20 + 17 + 8 + max(30, Double(ll) * 18) + 9
                        cards.append(Card(ticket: t, rect: CGRect(x: xs[ci], y: cy, width: ws[ci], height: h), titleLines: tl, lineLines: ll))
                        cy += h + 8
                    }
                }
                cellH.append(mine.isEmpty ? 1 + 8 + 12 : cy - 8 - y + 12)
            }
            let h = max(cellH.max() ?? 0, 1 + 13 + 19.2)
            lanes.append((name, y, h))
            y += h
        }
        addTop = y
        height = y + 1 + 12 + 19.2 + 22
    }

    func card(_ name: String) -> Card? { cards.first { $0.ticket.name == name } }
}

/// 칸반 판 전체: 위의 제목 줄, 판(스크롤), 아래의 받침(판 아래의 마크).
struct KanbanLayer: View {
    let model: ZoomModel
    let size: CGSize
    let now: Date

    var body: some View {
        let t = now.timeIntervalSinceReferenceDate
        let tickets = model.ticketRows
        let layout = KanbanLayout(tickets: tickets, saved: model.savedProjects, size: size)
        let dockW = min(760, size.width) - 36
        let dockH = KanbanDock.height(model: model, width: dockW)
        VStack(spacing: 0) {
          VStack(spacing: 0) {
            KanbanTop(model: model)
            BoardScroll {
                ZStack(alignment: .topLeading) {
                    // 머리 줄: 상태 이름과 개수. 색 점은 사이드바의 상태 색과 같다
                    ForEach(Array(Tickets.columns.enumerated()), id: \.offset) { i, col in
                        HStack(spacing: 7) {
                            Circle().fill(col.0.tint).frame(width: 7, height: 7)
                            Text(col.1).foregroundStyle(Tok.sub)
                            Text("\(tickets.filter { $0.state == col.0 }.count)").foregroundStyle(Tok.muted)
                        }
                        .font(.system(size: 12.5)).padding(.horizontal, 4).frame(height: 40)
                        .offset(x: layout.colX[i], y: 4)
                    }
                    // 첫 실행 안내가 짚는 자리: 머리 줄부터 마지막 프로젝트 줄까지
                    Color.clear
                        .frame(width: max(1, (layout.colX.last ?? 0) + (layout.colW.last ?? 0) - 18), height: max(1, layout.addTop - 4))
                        .offset(x: 18, y: 4)
                        .guideSpot("lanes", model)
                        .allowsHitTesting(false)
                    ForEach(Array(layout.lanes.enumerated()), id: \.offset) { _, lane in
                        Rectangle().fill(Tok.line).frame(width: size.width - 36, height: 1).offset(x: 18, y: lane.top)
                        Text(lane.name ?? "기타").font(lane.name == nil ? .system(size: 12) : .mono(12))
                            .foregroundStyle(lane.name == nil ? Tok.sub : Tok.muted).lineLimit(1)
                            .frame(width: layout.laneW - 8, alignment: .leading)
                            .offset(x: 22, y: lane.top + 13)
                    }
                    ForEach(layout.cards, id: \.ticket.name) { c in
                        KanbanCard(model: model, card: c, now: t, enterable: c.ticket.name == model.currentName)
                            .offset(x: c.rect.minX, y: c.rect.minY)
                            .offset(model.boardMove(c.ticket.name, to: c.rect, at: t))
                    }
                    ForEach(layout.dones, id: \.0.name) { d in
                        // 끝남의 줄도 눌러 들어간다
                        Button { model.open(ticketNamed: d.0.name) } label: {
                            HStack(spacing: 8) {
                                SmallMark(tint: TicketRow.State.done.tint).frame(width: 16, height: 16).opacity(0.7)
                                Text(d.0.name).font(.system(size: 13)).foregroundStyle(Tok.muted).lineLimit(1)
                            }
                            .padding(.horizontal, 6).frame(width: d.1.width, height: 30, alignment: .leading).contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .offset(x: d.1.minX, y: d.1.minY)
                    }
                    // 마지막 줄: 프로젝트 추가
                    Rectangle().fill(Tok.line).frame(width: size.width - 36, height: 1).offset(x: 18, y: layout.addTop)
                    Button { model.addProject(openNewTicket: false) } label: {
                        HStack(spacing: 6) {
                            SVGIcon(d: WinIcon.d("plus")).frame(width: 13, height: 13)
                            Text("프로젝트 추가").font(.system(size: 12))
                        }
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .foregroundStyle(Tok.dim).offset(x: 22, y: layout.addTop + 12)
                }
                .frame(width: size.width, height: layout.height, alignment: .topLeading)
            }
            .mask(LinearGradient(stops: [.init(color: .black, location: 0), .init(color: .black, location: max(0, 1 - 22 / max(1, size.height - KanbanLayout.top - dockH))), .init(color: .clear, location: 1)], startPoint: .top, endPoint: .bottom))
          }
          .guideRegion(.board, model)
            // 판 아래: Apis 마크가 받침을 내밀어 묻는다. 새 티켓이 여기서 생긴다
            KanbanDock(model: model, now: t, width: dockW)
                .guideRegion(.dock, model)
                .padding(.top, 6).padding(.bottom, 12 + PaperShape.inset).padding(.horizontal, 18)
                .frame(width: min(760, size.width))
                .frame(maxWidth: .infinity)
        }
        .frame(width: size.width, height: size.height)
        .background(Tok.bg)
        .overlay(alignment: .topLeading) { Spark(model: model, layout: layout, now: t, size: size, dockH: dockH) }
    }
}

/// 칸반의 제목 줄: 사이드바에 있던 것들이 판에서는 여기로 온다(찾기, 예약 작업, 이 Mac, 설정). 확대 단추의 +는 들어갈 수 있는 티켓이 있을 때만 눌린다.
struct KanbanTop: View {
    let model: ZoomModel
    var body: some View {
        // 칸반은 사이드바 아래의 뷰다: 찾기·예약 작업·이 Mac·설정은 사이드바에 있으므로 제목 줄에는 사이드바 단추, 이름, 확대 단추만 둔다
        HStack(spacing: 10) {
            if !model.sidebarShown { Lights().padding(.trailing, 6) }
            BarButton(icon: "sidebar", on: model.sidebarShown) { model.sidebarShown.toggle() }
            Text("모든 티켓").font(.system(size: 14, weight: .semibold)).foregroundStyle(Tok.fg)
            Spacer(minLength: 0)
            HStack(spacing: 0) {
                SVGIcon(d: WinIcon.d("minus")).frame(width: 13, height: 13).foregroundStyle(Tok.chipLine).frame(width: 26, height: 26)
                Text("칸반").font(.system(size: 12.5, weight: .medium)).foregroundStyle(Tok.fg).padding(.horizontal, 4)
                ZoomStep(icon: "plus", on: true) { model.open(ticketNamed: model.currentName) }
            }
            .frame(height: 28)
            .background(Tok.panel, in: RoundedRectangle(cornerRadius: 9))
            .overlay(RoundedRectangle(cornerRadius: 9).strokeBorder(Tok.line, lineWidth: 1))
        }
        .padding(.leading, 14).padding(.trailing, 14)
        .padding(.top, PaperShape.inset)
        .frame(height: WindowMetrics.top)
        .background(Tok.panelTop)
        .overlay(alignment: .bottom) { Rectangle().fill(Tok.line).frame(height: 1) }
    }
}

/// 카드: 요청의 고리 → 선 → 마크(상태의 몸짓), 이름, 시각, 마지막 한 줄. 들어갈 수 있는 카드(지금 보는 티켓)는 포인트 색 테두리.
struct KanbanCard: View {
    let model: ZoomModel
    let card: KanbanLayout.Card
    let now: Double
    let enterable: Bool
    @State private var over = false

    static let mood: [TicketRow.State: Mood] = [.ask: .ask, .new: .done, .run: .work, .idle: .awake, .done: .awake]

    var body: some View {
        let t = card.ticket, r = card.rect
        let born = model.boardBorn[t.name]
        let bornE = born.map { Bench.glide.value(at: min(1, max(0, (now - $0) / 0.42))) } ?? 1
        let hidden = born.map { now < $0 } ?? false
        ZStack(alignment: .topLeading) {
            // 거터: 고리(10, 위 5), 선(1.5), 마크(30, 아래)
            Rectangle().fill(Tok.railLine).frame(width: 1.5, height: max(0, r.height - 9 - 15 - 20)).offset(x: 4 + 18 - 0.75, y: 10 + 10)
            Circle().fill(Tok.panel).overlay(Circle().strokeBorder(Tok.dim, lineWidth: 1.5)).frame(width: 10, height: 10).offset(x: 4 + 13, y: 10 + 5)
            CreatureView(mood: t.project.isEmpty ? .think : Self.mood[t.state] ?? .awake, seed: UInt64(t.name.unicodeScalars.reduce(7) { ($0 &* 31 &+ UInt64($1.value)) % 9973 }), desync: true,
                         hops: model.boardHops[t.name] ?? 0, pointer: over ? CGSize(width: 0, height: -15) : nil, quiet: !over)
                .frame(width: 30, height: 30)
                .offset(x: 4 + 3, y: r.height - 9 - 30)
            VStack(alignment: .leading, spacing: 0) {
                Text(t.name).font(.system(size: 14, weight: .semibold)).foregroundStyle(Tok.fg).lineLimit(2)
                    .frame(height: Double(card.titleLines) * 20, alignment: .leading)
                Text(t.when).font(.system(size: 12)).foregroundStyle(Tok.muted).frame(height: 17)
                Text(t.line).font(.system(size: 13)).foregroundStyle(Tok.sub).lineLimit(2)
                    .frame(height: max(30, Double(card.lineLines) * 18)).padding(.top, 8)
            }
            .frame(width: r.width - 60, alignment: .leading)
            .offset(x: 4 + 36 + 8, y: 10)

        }
        .frame(width: r.width, height: r.height, alignment: .topLeading)
        .background(Tok.panel, in: RoundedRectangle(cornerRadius: 12))
        // 지금 보는 티켓은 포인트 색 테두리, 다른 카드는 포인터를 올리면 옅은 포인트 색
        .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(enterable ? (over ? Tok.accentText : Tok.accent) : over ? Tok.accent : Tok.line, lineWidth: enterable ? 1.5 : 1))
        .opacity(hidden ? 0 : bornE)
        .scaleEffect(hidden ? 0.92 : 0.92 + 0.08 * bornE)
        .contentShape(RoundedRectangle(cornerRadius: 12))
        .onHover { over = $0 }
        // 들어가기: 들어갈 수 있는 카드만 눌린다
        .overlay(alignment: .topTrailing) {
            ZStack(alignment: .topTrailing) {
                // 어느 카드든 눌러 그 티켓의 대화로 들어간다(사용자 결정 2026-12-01)
                Button { model.open(ticketNamed: t.name) } label: { Color.clear.contentShape(RoundedRectangle(cornerRadius: 12)) }.buttonStyle(.plain).accessibilityLabel(t.name + "로 들어가기")
                    .contextMenu { TicketMenu(model: model, name: t.name) }
                // 끝내기: 결과를 봤거나 쉬는 티켓. 포인터를 올렸을 때만 보인다
                if over && (t.state == .new || t.state == .idle) {
                    Button { model.boardFinish(t.name) } label: {
                        Text("끝내기").font(.system(size: 12)).foregroundStyle(Tok.muted).padding(.horizontal, 7).padding(.vertical, 1)
                            .background(Tok.panel, in: RoundedRectangle(cornerRadius: 7))
                    }
                    .buttonStyle(HoverRowStyle())
                    .padding(.top, 8).padding(.trailing, 8)
                }
            }
        }
        .accessibilityElement(children: .contain)
    }
}

/// 판 아래의 받침: 입력 영역 시안의 것. 마크에게 시키면 받침이 선으로 풀려 빛이 마크에게 감기고, 그 빛이 새 카드로 간다.
struct KanbanDock: View {
    let model: ZoomModel
    let now: Double
    let width: Double
    /// 새 티켓 화면: 일할 곳은 받침 아래의 메뉴가 보이므로 받침 머리의 설명을 뺀다
    var caption = true

    @MainActor static func height(model: ZoomModel, width: Double) -> Double {
        DockView<EmptyView, EmptyView>.height(model.boardDockShown, width: width) + 22
    }

    var body: some View {
        DockView(
            state: caption ? model.boardDockShown : { var d = model.boardDockShown; d.model = ""; d.captionRest = ""; return d }(), width: width, now: now,
            mark: {
                CreatureView(mood: model.boardDock.text.isEmpty ? .awake : .listen, seed: 11, hops: model.boardAppHops, keys: model.keystrokes)
                    .frame(width: 54, height: 54)
                    .onGeometryChange(for: CGRect.self) { $0.frame(in: .named("apisWin")) } action: { model.markRects["board"] = $0 }
                    .guideSpot("dockMark", model)
                    // 첫 실행 안내에서 마크가 날아다니는 동안 받침의 마크 자리는 비어 있다
                    .opacity(model.guide?.flyShown == true ? 0 : 1)
            },
            field: {
                BoardField(model: model)
            },
            onSend: { model.boardGive() },
            onPick: { model.guide?.dockPick($0) },
                        onMic: { model.toggleDictation(board: true) },
            onUnattach: { model.unattach($0) },
            onAttach: { model.chooseAttachments() },
            listening: Dictation.shared.listening,
            topLine: false,
            picker: AnyView(ModelChip(model: model, mark: "board", compact: width < 520))
        )
        // 커진 마크가 열린 동안 받침은 뒤로 물러난다(흐림이 받침의 반만 덮어 경계가 어색하지 않게). 연 칩은 흐림 위에 따로 얹는다
        .opacity(model.overlayOpen ? 0.25 : 1).animation(.easeOut(duration: 0.2), value: model.overlayOpen)
    }
}

/// 판 아래 받침의 글 쓰는 자리: Enter로 시키고, 한글 조합 중의 Enter는 조합을 끝낸다.
struct BoardField: View {
    let model: ZoomModel
    @FocusState private var focused: Bool
    var body: some View {
        ZStack(alignment: .topLeading) {
            if model.boardDock.text.isEmpty {
                Text(model.boardDock.placeholder).font(.system(size: 15.5)).foregroundStyle(Tok.dim)
                    .padding(.top, DockMetrics.textTop(model.boardDockShown) + 2.2).padding(.leading, 14).allowsHitTesting(false)
            }
            TextEditor(text: Binding(get: { model.boardDock.text }, set: { if $0 != model.boardDock.text { model.keystrokes += 1 }; model.boardDock.text = $0 }))
                .font(.system(size: 15.5)).lineSpacing(15.5 * 0.55 - 3)
                .scrollContentBackground(.hidden).background(.clear).foregroundStyle(Tok.fg)
                .padding(.top, DockMetrics.textTop(model.boardDockShown) - 1).padding(.horizontal, 9).padding(.bottom, DockMetrics.textBottom)
                .background(InputDropTrim())
                .focused($focused)
                .onChange(of: model.focusTick) { _, _ in if model.zoom < 0.5 { focused = true } }
                .onKeyPress(keys: [.return], phases: .down) { press in
                    if press.modifiers.contains(.shift) { return .ignored }
                    if let view = NSApp.keyWindow?.firstResponder as? NSTextView, view.hasMarkedText() { return .ignored }
                    model.boardGive()
                    return .handled
                }
        }
    }
}

/// 받침에서 새 카드로 가는 빛(.kb-spark): 마크에서 카드의 마크 자리까지 .62초.
struct Spark: View {
    let model: ZoomModel
    let layout: KanbanLayout
    let now: Double
    let size: CGSize
    let dockH: Double

    var body: some View {
        if let s = model.boardSpark, now - s.at < 0.82, let c = layout.card(s.name) {
            let p = min(1, max(0, (now - s.at) / 0.62))
            let e = Bench.flyCurve.value(at: p)
            let dockW = min(760, size.width)
            let from = CGPoint(x: (size.width - dockW) / 2 + 18 + 27, y: size.height - dockH - 16 + 8 + 27)
            let to = CGPoint(x: c.rect.minX + 4 + 18, y: KanbanLayout.top + c.rect.maxY - 9 - 15)
            let x = from.x + (to.x - from.x) * e, y = from.y + (to.y - from.y) * e
            Circle().fill(Tok.beam).frame(width: 10, height: 10)
                .shadow(color: Tok.beam.color(.light), radius: 5)
                .opacity(p >= 1 ? max(0, 1 - (now - s.at - 0.62) / 0.2) : 1)
                .offset(x: x - 5, y: y - 5)
                .allowsHitTesting(false)
        }
    }
}

/// 판의 스크롤
struct BoardScroll<Content: View>: View {
    @ViewBuilder let content: Content
    var body: some View {
        ScrollView(.vertical) { content }.scrollIndicators(.never)
    }
}
