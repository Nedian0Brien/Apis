import SwiftUI

/// 창의 자리. 기준: design `src/build_layout.py`의 draw(사이드바 232·260·280, 대화 칸 420·500·580, 오른쪽 칸을 닫으면 기둥 738 가운데)와 몸통 스타일
/// (.scroll: 위 18, 왼쪽 14, 오른쪽 22 / .askw: 아래 18). 누른 자리 찾기와 받침, 커진 마크가 같은 값을 쓴다.
struct WindowMetrics {
    let size: CGSize
    let sideW: Double
    let talkW: Double
    let narrow: Bool
    let right: Bool
    /// 제목 줄 높이. 가운데 판이 6pt 들어가 있어 판 안에서 보이는 띠(6~50)의 가운데(28)에 제목 줄 내용과 신호등을 둔다
    static let top = 50.0

    /// 작업대 넓게(대화 줄 접음): 사이드바가 들어가고 대화 줄은 선과 노드만 남은 84pt 레일이 된다
    let mini: Bool

    init(size: CGSize, sidebar: Bool, right: Bool, mini: Bool = false) {
        self.size = size
        self.right = right
        self.mini = mini && right
        let w = size.width
        narrow = w < 1300
        sideW = sidebar && !self.mini ? (narrow ? 232 : w >= 1700 ? 280 : 260) : 0
        talkW = self.mini ? 84 : right ? (narrow ? 420 : w >= 1700 ? 580 : 500) : w - sideW
    }

    /// 대화 기둥의 너비와 왼쪽 끝(창 좌표). 오른쪽 칸이 없으면 738로 가운데.
    var columnWidth: Double { right ? talkW - 36 : min(738, talkW - 36) }
    var columnX: Double { right ? sideW + 14 : sideW + 14 + (talkW - 36 - columnWidth) / 2 }
    /// 기둥의 위쪽 끝(제목 줄 + 위 여백 18)
    var columnTop: Double { Self.top + 18 }
    /// 받침 아래의 여백: 둥근 판의 아랫변에서 18
    static let dockBottom = 18.0 + PaperShape.inset
    /// 좁은 창에서 오른쪽 칸과 나란히 있는 대화 칸(시안 `.tight`): 작업 줄의 토큰·줄 수와 받침 설명의 뒷부분을 뺀다.
    var tight: Bool { narrow && right }
}

/// 창: 사이드바, 제목 줄, 몸통(대화 칸과 받침, 오른쪽 칸).
struct WindowView: View {
    @Environment(\.colorScheme) private var scheme
    let model: ZoomModel
    let size: CGSize
    let now: Date
    /// 들어가기 전환의 진행(0 칸반, 1 대화)과 지금 보는 티켓의 카드(판 좌표, 본문 위 44 아래부터)
    var morph = 1.0
    var card: KanbanLayout.Card?

    /// 칸반은 사이드바 아래의 뷰 하나다(사용자 결정 2026-12-01): 사이드바는 그대로 있고 본문에서 판과 대화가 바뀐다.
    /// 칸반에서는 대화 줄 접기(사이드바를 닫는 모드)를 쓰지 않는다.
    static func sideWidth(_ model: ZoomModel, _ size: CGSize, board: Bool) -> Double {
        board ? WindowMetrics(size: size, sidebar: model.sidebarShown, right: model.rightShown, mini: false).sideW : model.metrics(size).sideW
    }

    var body: some View {
        let m = model.metrics(size)
        let e = morph
        let sideW = Self.sideWidth(model, size, board: e < 1)
        let mainW = size.width - sideW
        let full = CGRect(x: 0, y: 0, width: mainW, height: size.height)
        // 들어가기·나오기(컨테이너 변형, 시안 morphAnims): 카드 모양의 판이 카드 자리에서 본문 크기로 커지고 모서리가 펴진다.
        // 대화 화면은 판의 폭에 맞춰 줄인 채로 판과 함께 커지며 20~60% 사이에 나타나고, 카드의 내용은 처음 35% 동안 사라진다.
        // 판은 카드 쪽으로 살짝 물러나며(.98) 옅어진다. 사용자 지적 2026-12-01("너무 이상해")로 잘라 보이기를 걷어 냈다.
        let from = card.map { CGRect(x: $0.rect.minX, y: KanbanLayout.top + $0.rect.minY, width: $0.rect.width, height: $0.rect.height) } ?? full
        let box = CGRect(x: from.minX + (full.minX - from.minX) * e, y: from.minY + (full.minY - from.minY) * e,
                         width: from.width + (full.width - from.width) * e, height: from.height + (full.height - from.height) * e)
        let k = box.width / mainW
        let chatIn = e >= 1 ? 1 : smooth((e - 0.2) / 0.4)
        HStack(spacing: 0) {
            if sideW > 0 { Sidebar(model: model).frame(width: sideW).guideRegion(.side, model) }
            ZStack(alignment: .topLeading) {
                // 칸반: 카드가 커지는 동안 카드 쪽으로 물러나며 옅어진다
                if e < 0.999 {
                    Group {
                        if model.boardShown {
                            KanbanLayer(model: model, size: CGSize(width: mainW, height: size.height), now: now)
                        } else {
                            NewTicketLayer(model: model, size: CGSize(width: mainW, height: size.height), now: now)
                        }
                    }
                        .paper(model.guide == nil)
                        .scaleEffect(1 - 0.02 * e, anchor: UnitPoint(x: from.midX / mainW, y: from.midY / size.height))
                        .opacity(1 - e)
                        .allowsHitTesting(e < 0.02)
                }
                if e > 0.001 {
                    // 커지는 카드(판): 카드와 같은 판 색과 선, 들어 올린 그림자. 카드의 내용은 처음에 사라진다
                    if e < 1, let card {
                        ZStack(alignment: .topLeading) {
                            RoundedRectangle(cornerRadius: 12 * (1 - e)).fill(Tok.panel)
                                .overlay(RoundedRectangle(cornerRadius: 12 * (1 - e)).strokeBorder(Tok.line, lineWidth: 1))
                                .themeShadow(Tok.lift, scheme)
                            KanbanCard(model: model, card: card, now: now.timeIntervalSinceReferenceDate, enterable: true)
                                .opacity(1 - clamp01(e / 0.35))
                                .allowsHitTesting(false)
                        }
                        .frame(width: box.width, height: box.height, alignment: .topLeading)
                        .clipShape(RoundedRectangle(cornerRadius: 12 * (1 - e)))
                        .offset(x: box.minX, y: box.minY)
                    }
                    VStack(spacing: 0) {
                        TitleBar(model: model, metrics: m)
                            .frame(height: WindowMetrics.top)
                        HStack(spacing: 0) {
                            Group {
                                if m.mini { MiniRail(model: model, now: now) } else { Talk(model: model, metrics: m, now: now) }
                            }
                            .frame(width: m.talkW)
                            if m.right {
                                // 오른쪽 칸: 고른 탭의 내용(새 탭, 작업대, 브라우저, 파일, 변경, 터미널, 사이드 채팅)
                                RightPane(model: model, metrics: m, now: now)
                            }
                        }
                    }
                    .frame(width: mainW, height: size.height, alignment: .topLeading)
                    // 대화 칸(제목 줄의 왼쪽 + 대화)만 둥근 판이다. 둘레와 오른쪽 칸 사이로 창 뒤의 유리가 보인다
                    .background(alignment: .topLeading) { PaperCard(height: size.height).frame(width: m.talkW, height: size.height) }
                    .environment(\.paneGlassOff, e < 1)
                    // 판의 폭에 맞춰 줄인 대화 화면: 판 밖으로 나가는 아래쪽은 판의 모양으로 잘린다
                    .scaleEffect(e >= 1 ? 1 : k, anchor: .topLeading)
                    .offset(x: e >= 1 ? 0 : box.minX, y: e >= 1 ? 0 : box.minY)
                    .mask(alignment: .topLeading) {
                        RoundedRectangle(cornerRadius: 12 * (1 - e)).frame(width: box.width, height: box.height).offset(x: box.minX, y: box.minY)
                    }
                    .opacity(chatIn)
                    .allowsHitTesting(e > 0.98)
                }
                // 새 티켓 화면에서 들어올 때 날아가는 마크
                if model.homeFlying, e < 0.999 {
                    HomeFlight(model: model, size: size, sideW: sideW, morph: e)
                }
                // 설정: 본문 자리(칸반·대화 위)에 펼쳐진다
                if model.settingsOpen {
                    SettingsView(model: model)
                        .frame(width: mainW, height: size.height)
                        .paper()
                        .transition(.opacity)
                }
                if model.schedulesOpen {
                    ScheduleView(model: model, data: model.live.schedules)
                        .frame(width: mainW, height: size.height)
                        .paper()
                        .transition(.opacity)
                }
            }
            .frame(width: mainW, height: size.height, alignment: .topLeading)
        }
        .frame(width: size.width, height: size.height)
        // 창 뒤 전체가 유리이고 가운데 판들이 그 위에 놓인다. 첫 실행 안내 중에는 사이드바가 숨어 창 전체가 판의 바탕이다
        .background {
            if model.guide != nil { Rectangle().fill(Tok.bg) } else { PaneGlass(shot: Tok.bg) }
        }
        // 작은 마크: 레일 마크에서 갈라져 나와 작업대로 갔다가 돌아온다(재생 중)
    }
}

/// 대화 칸: 대화 기둥과 받침. 위쪽 200pt가 옅게 밝다(.talk).
struct Talk: View {
    let model: ZoomModel
    let metrics: WindowMetrics
    let now: Date
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        let _ = Perf.body("Talk")
        let size = metrics.size
        let layout = model.layout(in: size, at: now)
        let viewport = model.viewport(size)
        let dockState: DockState = {
            var s = model.dockState(at: now)
            if metrics.tight { s.captionRest = "" }
            return s
        }()
        let x = metrics.columnX - metrics.sideW
        let m = metrics
        // 작업대가 보고 있는 턴: 요청의 고리가 포인트 색이 된다
        let shown = model.benchState(size, at: now).shown
        let selectedTurn = layout.turns.indices.contains(shown) ? layout.turns[shown].id : nil
        ZStack(alignment: .topLeading) {
            // 바탕(위쪽 200pt가 옅게 밝은 판)은 WindowView의 `PaperCard`가 깐다
            Color.clear
            // 새로 놓인 줄이 움직이는 동안에는 대화 줄만 프레임마다 다시 그린다(창 전체는 그대로)
            // 창이 보이지 않으면(가려짐, 숨김, 다른 Space) 멈춘다. 보이면 그 시각의 모습으로 다시 그린다
            TimelineView(.animation(minimumInterval: 1.0 / 60, paused: !model.chatMoving || !AppActivity.shared.visible)) { context in
                let t = model.chatMoving ? context.date : now
                let _ = Perf.on && model.chatMoving ? (Perf.frames += 1) : ()
                let layout = t == now ? layout : model.layout(in: size, at: t)
                let scroll = model.scroll(for: layout, viewport: viewport)
                let place = markPlace(layout: layout, viewport: viewport, scroll: scroll, at: t)
                ZStack(alignment: .topLeading) {
                ChatColumn(
                    layout: layout, scroll: scroll, viewport: viewport, state: model.ticket.state,
                    hovered: model.hovered,
                    selected: m.right ? selectedTurn : nil,
                    expanded: { model.expanded($0) },
                    toggle: { model.toggle(turn: $0, in: size) },
                    // 시안의 대화 줄(.scroll)은 위아래 끝을 흐리게 하지 않는다
                    fades: false,
                    endMark: false,
                    motion: model.motion(at: t),
                    requestMenu: { model.requestAction($1, turn: $0) },
                    trailEnd: place.map { $0.y + scroll }
                )
                // 일하는 동안의 마크: 대화 줄의 지금 쓰는 자리에 있다. 받침과 오갈 때 미끄러진다
                if let place { mark(y: place.y, spot: place.spot) }
                }
                .frame(width: metrics.columnWidth, height: viewport, alignment: .topLeading)
            }
            .frame(width: metrics.columnWidth, height: viewport, alignment: .topLeading)
            .offset(x: x, y: 18)

            // 받침(입력 영역): 대화 줄의 선이 받침의 레일 마크로 들어온다
            DockView(
                state: dockState, width: metrics.columnWidth, now: now.timeIntervalSinceReferenceDate,
                mark: {
                    if model.markHome(at: now.timeIntervalSinceReferenceDate) {
                        RailMark(model: model, now: now, trayShown: dockState.trayShown, action: { model.tapMark() })
                    } else if !model.markAway {
                        // 마크가 받침으로 돌아오는 동안 받침의 자리에는 선만 마크의 가운데 높이까지 이어진다.
                        // 대화 줄에 가 있는 동안은 선이 마크에서 끝나므로(`LiveTrail`) 받침 쪽에 선을 남기지 않는다
                        Rectangle().fill(Tok.railLine).frame(width: 1.5, height: 8 + ChatMetrics.mark / 2)
                            .frame(width: ChatMetrics.mark, height: ChatMetrics.mark, alignment: .top)
                            .offset(y: -8)
                    }
                },
                field: {
                    DockField(model: model, state: dockState)
                },
                onCaption: { model.overlayKey = "model"; model.overlayOpen = true },
                onSend: { model.give() },
                onHalt: { model.halt() },
                onSteer: { model.steer($0) },
                onDrop: { model.dropItem($0) },
                onPick: { model.pick($0) },
                onPerm: { model.answerAsk($0) },
                                onMic: { model.toggleDictation(board: false) },
                onUnattach: { model.unattach($0) },
                onAttach: { model.chooseAttachments() },
                listening: Dictation.shared.listening,
                topLine: !model.markAway
            )
            .offset(x: x, y: 18 + viewport)

            // `@파일` 목록: 받침 바로 위, 글 쓰는 자리의 왼쪽 끝에 맞춘다
            if let mention = model.mention, dockState.trayShown {
                MentionPicker(model: model, state: mention, width: min(420, metrics.columnWidth - DockMetrics.trayX - 16))
                    .offset(x: x + DockMetrics.trayX + 8, y: 18 + viewport + DockMetrics.headHeight - MentionPicker.height(mention) - 6)
            }
        }
        .frame(width: metrics.talkW, height: size.height - WindowMetrics.top, alignment: .topLeading)
        // 둥근 판 밖으로 받침의 그림자가 번지지 않게 판의 모양(양옆과 아래)으로 자른다
        .clipShape(TalkClip())
    }
}

extension Talk {
    /// 받침을 떠난 마크의 자리(대화 칸 좌표). 대화 줄에 있으면 지금 쓰는 자리에, 오가는 동안은 받침과 그 자리 사이에 있다. 받침에 있으면 nil
    func markPlace(layout: ChatLayout, viewport: Double, scroll: Double, at date: Date) -> (y: Double, spot: MarkSpot?)? {
        let t = date.timeIntervalSinceReferenceDate
        let home = viewport + 8 + ChatMetrics.mark / 2
        let k = ChatMotion.glide(clamp01((t - model.markSwitchAt) / MarkSpot.glide))
        if model.markAway, let spot = MarkSpot.live(layout, motion: model.motion(at: date), now: t) {
            // 위로 넘어간 자리는 대화 칸 위 끝에, 아래는 받침 자리에 멈춘다
            let away = min(home, max(ChatMetrics.mark / 2, spot.y - scroll))
            model.markLastY = away
            return (home + (away - home) * k, spot)
        } else if !model.markAway, !model.markHome(at: t), let from = model.markLastY {
            return (from + (home - from) * k, nil)
        }
        return nil
    }

    func mark(y: Double, spot: MarkSpot?) -> some View {
        RailMark(model: model, now: now, trayShown: false, tool: spot?.tool, mood: spot.map { $0.writing ? .speak : .work },
                 action: { model.tapMark() })
            .frame(width: ChatMetrics.mark, height: ChatMetrics.mark)
            .position(x: ChatMetrics.rail / 2, y: y)
    }
}

// MARK: 사이드바

/// 사이드바: 프로젝트별 티켓. 칸반을 옆에서 본 모습(window.css의 .side). 상태는 작은 마크의 가운데 색으로 보인다.
/// 시안이 없는 것(새 티켓, 찾기, 예약 작업, 프로젝트 추가, 설정)은 제자리에 둔다.
struct Sidebar: View {
    let model: ZoomModel
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        let tickets = model.ticketRows
        VStack(alignment: .leading, spacing: 0) {
            Lights().frame(height: WindowMetrics.top - PaperShape.inset).padding(.top, PaperShape.inset).padding(.leading, 8)
            VStack(spacing: 2) {
                SideButton(icon: "plus", text: "새 티켓", key: "⌘N", isNew: true, action: { model.newTicket() })
                SideButton(icon: "board", text: "칸반으로 보기", key: "⌘0", on: model.zoom < 0.5 && model.boardShown && !model.settingsOpen && !model.schedulesOpen, action: { model.snap(to: 0) })
                SideButton(icon: "find", text: "찾기", key: "⌘K", action: { model.openFinder() })
                SideButton(icon: "clock", text: "예약 작업", on: model.schedulesOpen, action: { model.schedulesOpen = true })
            }
            // 프로젝트별·상태별
            HStack(spacing: 0) {
                ForEach([false, true], id: \.self) { byState in
                    let on = model.groupByState == byState
                    Button { model.groupByState = byState } label: {
                        Text(byState ? "상태별" : "프로젝트별")
                            .font(.system(size: 12.5)).foregroundStyle(on ? Tok.fg : Tok.muted)
                            .frame(maxWidth: .infinity).frame(height: 28)
                            .background(on ? Tok.glassOn : ThemeColor(light: .clear, dark: .clear), in: RoundedRectangle(cornerRadius: 7))
                            .overlay(RoundedRectangle(cornerRadius: 7).strokeBorder(on ? Tok.glassLine.color(scheme) : .clear, lineWidth: 1))
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(2)
            .background(Tok.fg.color(scheme).opacity(0.05), in: RoundedRectangle(cornerRadius: 9))
            .padding(.top, 12)
            if !model.groupByState {
                // 개수: 기다림, 새 결과, 진행 중
                Wrap(h: 12, v: 4) {
                    ForEach([(TicketRow.State.ask, "기다림"), (.new, "새 결과"), (.run, "진행 중")], id: \.0) { st, name in
                        HStack(spacing: 6) {
                            Circle().fill(st.tint).frame(width: 7, height: 7)
                            Text("\(name) \(tickets.filter { $0.state == st }.count)")
                        }
                        .frame(height: 19.2)
                    }
                }
                .font(.system(size: 12)).foregroundStyle(Tok.muted)
                .padding(.horizontal, 10).padding(.top, 10)
            }
            // 티켓이 많으면 목록만 스크롤된다(위의 단추와 아래의 프로젝트 추가·설정은 제자리에 있다)
            ScrollView(.vertical) {
            VStack(alignment: .leading, spacing: 0) {
                if model.groupByState {
                    ForEach(Tickets.columns, id: \.0) { st, name in
                        let mine = tickets.filter { $0.state == st }
                        if !mine.isEmpty {
                            HStack(spacing: 7) {
                                Circle().fill(st.tint).frame(width: 7, height: 7)
                                Text(name).foregroundStyle(Tok.sub)
                                Text("\(mine.count)").foregroundStyle(Tok.muted)
                            }
                            .font(.system(size: 12, weight: .medium)).frame(height: 19.2).padding(.horizontal, 10).padding(.bottom, 3).padding(.top, 12)
                            ForEach(mine) { t in TicketLine(ticket: t, tail: t.project, on: t.name == model.currentName && (model.zoom >= 0.5 || model.boardShown)) { model.open(ticketNamed: t.name) }.contextMenu { TicketMenu(model: model, name: t.name) } }
                        }
                    }
                } else {
                    ForEach(model.projects, id: \.self) { project in
                      VStack(alignment: .leading, spacing: 0) {
                        Text(project).font(.system(size: 12, weight: .medium, design: .monospaced)).foregroundStyle(Tok.muted)
                            .tracking(TextMeasure.monoTracking(12))
                            .frame(height: 19.2).padding(.horizontal, 10).padding(.bottom, 3).padding(.top, 12)
                        let mine = tickets.filter { $0.project == project }
                        ForEach(mine) { t in
                            TicketLine(ticket: t, tail: [.ask: "답을 기다림", .run: "일하는 중", .new: "안 본 결과"][t.state] ?? t.when, on: t.name == model.currentName && (model.zoom >= 0.5 || model.boardShown)) { model.open(ticketNamed: t.name) }
                                .contextMenu { TicketMenu(model: model, name: t.name) }
                        }
                        if mine.isEmpty {
                            Text("티켓 없음").font(.system(size: 12.5)).foregroundStyle(Tok.dim)
                                .padding(.horizontal, 10).frame(height: 22, alignment: .leading)
                        }
                      }
                      .frame(maxWidth: .infinity, alignment: .leading)
                      .guideSpot("project:" + project, model)
                    }
                }
            }
            .padding(.top, 6).padding(.bottom, 8)
            }
            .scrollIndicators(.automatic)
            // 스크롤되는 목록의 위아래 끝은 12pt에 걸쳐 옅게 사라진다(잘린 글자가 깨져 보이지 않게)
            .mask {
                VStack(spacing: 0) {
                    LinearGradient(colors: [.clear, .black], startPoint: .top, endPoint: .bottom).frame(height: 12)
                    Rectangle()
                    LinearGradient(colors: [.black, .clear], startPoint: .top, endPoint: .bottom).frame(height: 12)
                }
            }
            .frame(maxHeight: .infinity)
            VStack(spacing: 2) {
                SideButton(icon: "plus", text: "프로젝트 추가", action: { model.addProject() })
                SideButton(icon: "host", text: AppTools.remoteHost ?? "이 Mac", small: model.connectionLabel)
                SideButton(icon: "gear", text: "설정", key: "⌘,", on: model.settingsOpen, action: { model.settingsOpen = true })
                    .guideSpot("settings", model)
            }
        }
        .padding(.horizontal, 10).padding(.bottom, 10)
        .frame(maxHeight: .infinity, alignment: .top)
        .background { PaneGlass() }
    }
}

/// 양쪽 칸(사이드바, 오른쪽 칸)의 바탕: 창 뒤를 흐리게 비추는 macOS 사이드바 재질(Claude 데스크톱·Codex의 사이드바와 같은 재질).
/// 가운데 대화 칸만 불투명한 종이로 남는다. 창이 뒤로 가면 시스템 관례대로 불투명해진다.
/// `-shot`(`cacheDisplay`)은 창 뒤 섞기를 그리지 못하므로 찍을 때는 `shot` 색을 깐다.
/// `-shotglass YES`면 찍을 때도 유리를 둔다(`-shotticket`으로 화면을 열고 실제 화면 캡처로 유리를 볼 때).
struct PaneGlass: View {
    private static let shooting = UserDefaults.standard.string(forKey: "shot") != nil && !UserDefaults.standard.bool(forKey: "shotglass")
    var shot: ThemeColor = Tok.bg
    @Environment(\.paneGlassOff) private var off

    var body: some View {
        if Self.shooting || off {
            Rectangle().fill(shot)
        } else {
            Backdrop()
        }
    }

    private struct Backdrop: NSViewRepresentable {
        func makeNSView(context: Context) -> NSVisualEffectView {
            let v = NSVisualEffectView()
            v.material = .sidebar
            v.blendingMode = .behindWindow
            v.state = .followsWindowActiveState
            return v
        }
        func updateNSView(_ nsView: NSVisualEffectView, context: Context) {}
    }
}

/// 가운데 판의 모양: 놓인 자리에서 `inset`만큼 안으로 들어간 둥근 사각형. 둘레로 창 뒤의 유리가 보여 판이 유리 위에 떠 있다.
struct PaperShape: Shape {
    static let inset = 6.0
    static let radius = 12.0
    /// 테두리처럼 판 안쪽으로 더 들일 폭
    var more = 0.0
    func path(in rect: CGRect) -> Path {
        Path(roundedRect: rect.insetBy(dx: Self.inset + more, dy: Self.inset + more), cornerRadius: Self.radius - more, style: .continuous)
    }
}

/// 대화 칸(제목 줄 아래)을 판의 양옆·아래 모양으로 자른다. 위쪽은 제목 줄에 이어지므로 자르지 않는다.
struct TalkClip: Shape {
    func path(in rect: CGRect) -> Path {
        let i = PaperShape.inset
        return Path(roundedRect: CGRect(x: i, y: rect.minY - 40, width: rect.width - 2 * i, height: rect.height + 40 - i),
                    cornerRadius: PaperShape.radius, style: .continuous)
    }
}

/// 판의 테두리와 그림자: 유리와 판을 가르는 안쪽 선(어둠 white 8%, 밝음 black 7%), 밝은 테마에서는 옅은 그림자로 판을 띄운다.
extension Tok {
    static let paperEdge = ThemeColor(light: Color(.sRGB, red: 0, green: 0, blue: 0, opacity: 0.07), dark: Color(.sRGB, red: 1, green: 1, blue: 1, opacity: 0.08))
}

struct PaperEdge: View {
    var body: some View { PaperShape(more: 0.5).stroke(Tok.paperEdge, lineWidth: 1).allowsHitTesting(false) }
}

struct PaperLift: View {
    let fill: ThemeColor
    @Environment(\.colorScheme) private var scheme
    var body: some View {
        PaperShape().fill(fill).shadow(color: .black.opacity(scheme == .dark ? 0.22 : 0.07), radius: 6, y: 1)
    }
}

/// 대화 칸의 바탕: 둥근 판. 위쪽(제목 줄 + 200pt)이 옅게 밝다(.talk).
struct PaperCard: View {
    let height: Double
    @Environment(\.colorScheme) private var scheme
    var body: some View {
        PaperShape()
            .fill(LinearGradient(stops: [.init(color: Tok.panelTop.color(scheme), location: 0),
                                         .init(color: Tok.panel.color(scheme), location: min(1, (WindowMetrics.top + 200) / max(1, height)))],
                                 startPoint: .top, endPoint: .bottom))
            .background { PaperLift(fill: Tok.panel) }
            .overlay { PaperEdge() }
    }
}

extension View {
    /// 가운데 판(칸반, 새 티켓, 설정, 예약 작업)을 둥근 판 모양으로 자르고 테두리를 긋는다.
    @ViewBuilder func paper(_ on: Bool = true) -> some View {
        if on {
            self.clipShape(PaperShape()).overlay { PaperEdge() }.background { PaperLift(fill: Tok.panel) }
        } else {
            self
        }
    }
}

/// 카드가 대화 화면으로 커지는 동안(줄이고 잘라 그리는 동안) 유리를 칠한 바탕으로 바꾼다.
/// 유리는 AppKit 뷰라 SwiftUI의 `scaleEffect`·`mask`를 따르지 않아 판 밖으로 비어져 나올 수 있다.
private struct PaneGlassOffKey: EnvironmentKey { static let defaultValue = false }
extension EnvironmentValues {
    var paneGlassOff: Bool {
        get { self[PaneGlassOffKey.self] }
        set { self[PaneGlassOffKey.self] = newValue }
    }
}

/// 유리(`PaneGlass`) 위에 얹는 색. 어두운 테마에서 판 색(거의 검정)은 유리 위에서 구멍처럼 튀므로 흰빛을 얇게 얹어 고른 것을 띄운다.
/// 밝은 테마는 시안의 색 그대로다. 시안 HTML에는 유리가 없어 `Tokens.swift`(생성 파일)가 아닌 여기에 둔다.
extension Tok {
    /// 고른 줄·「새 티켓」의 바탕(밝음: 판 색)
    static let glassOn = ThemeColor(light: Color(hex: 0xffffff), dark: Color(.sRGB, red: 1, green: 1, blue: 1, opacity: 0.10))
    /// 고른 단추의 칩(밝음: 칩 색)
    static let glassChip = ThemeColor(light: Color(hex: 0xf5f6f7), dark: Color(.sRGB, red: 1, green: 1, blue: 1, opacity: 0.07))
    /// 고른 것의 테두리(밝음: 선 색)
    static let glassLine = ThemeColor(light: Color(hex: 0xe2e4e7), dark: Color(.sRGB, red: 1, green: 1, blue: 1, opacity: 0.08))
}

/// 넘치면 다음 줄로 넘기는 줄(flex-wrap). 항목은 제 크기를 지킨다.
struct Wrap: Layout {
    let h: Double
    let v: Double

    private func rows(_ width: Double, _ subviews: Subviews) -> [(CGPoint, CGSize)] {
        var out: [(CGPoint, CGSize)] = []
        var x = 0.0, y = 0.0, line = 0.0
        for s in subviews {
            let size = s.sizeThatFits(.unspecified)
            if x > 0, x + size.width > width - 0.5 { x = 0; y += line + v; line = 0 }
            out.append((CGPoint(x: x, y: y), size))
            x += size.width + h
            line = max(line, size.height)
        }
        return out
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = proposal.width ?? .infinity
        let r = rows(width, subviews)
        let w = r.map { $0.0.x + $0.1.width }.max() ?? 0
        let hgt = r.map { $0.0.y + $0.1.height }.max() ?? 0
        return CGSize(width: proposal.width ?? w, height: hgt)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        for (i, (p, size)) in rows(bounds.width, subviews).enumerated() {
            subviews[i].place(at: CGPoint(x: bounds.minX + p.x, y: bounds.minY + p.y), proposal: ProposedViewSize(size))
        }
    }
}

/// 신호등 자리(창의 닫기·줄이기·키우기). 실제 창에서는 macOS의 단추가 이 자리에 놓이므로 자리만 비워 두고,
/// 화면 밖에서 찍을 때만 시안처럼 동그라미를 그린다.
struct Lights: View {
    var body: some View {
        HStack(spacing: 8) {
            ForEach(0..<3, id: \.self) { _ in
                Circle().fill(ThemeColor(light: .clear, dark: .clear)).frame(width: 12, height: 12)
            }
        }
    }
}

struct SideButton: View {
    var body: some View {
        Button { action?() } label: { SideButtonLabel(icon: icon, text: text, key: key, small: small, isNew: isNew, live: action != nil, on: on) }
            .buttonStyle(.plain)
            .allowsHitTesting(action != nil)
    }
    let icon: String
    let text: String
    var key = ""
    var small = ""
    var isNew = false
    /// 지금 보는 뷰(칸반을 보는 동안의 「칸반으로 보기」)
    var on = false
    var action: (() -> Void)?
}

struct SideButtonLabel: View {
    let icon: String
    let text: String
    var key = ""
    var small = ""
    var isNew = false
    var live = false
    var on = false
    @State private var over = false
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        HStack(spacing: 9) {
            SVGIcon(d: WinIcon.d(icon)).frame(width: 15, height: 15).foregroundStyle(Tok.muted)
            Text(text).font(.system(size: 13.5)).foregroundStyle(isNew || on ? Tok.fg : Tok.sub)
            Spacer(minLength: 0)
            if !key.isEmpty { Text(key).font(.system(size: 11.5, design: .monospaced)).foregroundStyle(Tok.dim) }
            if !small.isEmpty { Text(small).font(.system(size: 12)).foregroundStyle(Tok.muted) }
        }
        .padding(.horizontal, 10).frame(height: 32)
        .background(isNew ? Tok.glassOn : on ? Tok.glassChip : (live && over ? Tok.hover : ThemeColor(light: .clear, dark: .clear)), in: RoundedRectangle(cornerRadius: 9))
        .overlay(RoundedRectangle(cornerRadius: 9).strokeBorder(isNew ? Tok.glassLine.color(scheme) : .clear, lineWidth: 1))
        .contentShape(Rectangle())
        .onHover { over = $0 }
    }
}

/// 사이드바의 티켓 한 줄: 작은 마크(테두리 육각형, 가운데가 상태 색), 이름, 상태나 시각. 지금 보는 티켓은 판 색 바탕.
struct TicketLine: View {
    let ticket: TicketRow
    let tail: String
    let on: Bool
    /// 누르면 그 티켓의 대화로 간다(칸반에서는 들어간다)
    var action: () -> Void = {}
    @Environment(\.colorScheme) private var scheme

    @State private var over = false

    var body: some View {
        Button(action: action) {
            HStack(spacing: 9) {
                SmallMark(tint: ticket.state.tint).frame(width: 16, height: 16)
                Text(ticket.name).font(.system(size: 13.5)).foregroundStyle(on ? Tok.fg : Tok.sub).lineLimit(1).truncationMode(.tail)
                Spacer(minLength: 0)
                Text(tail).font(.system(size: 12)).foregroundStyle(Tok.muted).lineLimit(1).fixedSize()
            }
            .padding(.horizontal, 10).frame(height: 34)
            .background(on ? Tok.glassOn : over ? Tok.hover : ThemeColor(light: .clear, dark: .clear), in: RoundedRectangle(cornerRadius: 9))
            .overlay(RoundedRectangle(cornerRadius: 9).strokeBorder(on ? Tok.glassLine.color(scheme) : .clear, lineWidth: 1))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .onHover { over = $0 }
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

// MARK: 제목 줄

/// 제목 줄: 몸통과 같은 칸으로 나뉜다. 왼쪽은 티켓(사이드바 단추, 이름, 브랜치, 확대 단추), 오른쪽은 오른쪽 칸의 용도 탭.
struct TitleBar: View {
    let model: ZoomModel
    let metrics: WindowMetrics
    @Environment(\.colorScheme) private var scheme

    /// 오른쪽 칸에 열어 둔 탭: 종류, 이름, 그림, 이름의 모양(주소·파일은 고정폭)
    /// 실제 데몬일 때의 탭 이름: 파일 탭은 연 파일의 이름, 아직 붙지 않은 탭은 종류의 이름.
    @MainActor static func liveTabs(_ model: ZoomModel) -> [(String, String, String, Bool)] {
        let file = model.live.panes.filePath.map { ($0 as NSString).lastPathComponent } ?? "파일"
        return [("bench", "작업대", "bench", false), ("browser", model.live.browser.title.isEmpty == false ? model.live.browser.title : "브라우저", "web", false), ("files", file, "code", model.live.panes.filePath != nil),
                ("changes", "변경", "diff", false), ("term", model.live.terminal.terminals.first { $0.id == model.live.terminal.current }?.name ?? "터미널", "term", true), ("chat", "사이드 채팅", "chat", false)]
    }
    static let levels = ["칸반", "대화", "사이에 한 말", "과정 전부"]

    var body: some View {
        HStack(spacing: 0) {
            HStack(spacing: 10) {
                if metrics.sideW == 0 { Lights().padding(.trailing, 6) }
                BarButton(icon: "sidebar", on: metrics.sideW > 0) { model.sidebarShown.toggle() }
                Text(model.currentName).font(.system(size: 14, weight: .semibold)).foregroundStyle(Tok.fg).lineLimit(1)
                // 브랜치: 티켓 폴더의 지금 브랜치
                if !metrics.mini && (!metrics.narrow || !metrics.right), let branch = model.branchName {
                    HStack(spacing: 6) {
                        SVGIcon(d: WinIcon.d("branch")).frame(width: 13, height: 13).foregroundStyle(Tok.muted)
                        Text(branch).font(.system(size: 12, design: .monospaced)).foregroundStyle(Tok.sub)
                    }
                    .padding(.horizontal, 9).frame(height: 26)
                    .background(Tok.chip, in: RoundedRectangle(cornerRadius: 8))
                }
                if !metrics.mini {
                    Spacer(minLength: 0)
                    zoomControl
                }
                if !metrics.right { BarButton(icon: "panel", on: false) { model.rightShown = true } }
            }
            .padding(.leading, 14).padding(.trailing, 14)
            .fixedSize(horizontal: metrics.mini, vertical: false)
            .frame(width: metrics.right && !metrics.mini ? metrics.talkW : nil)
            .frame(maxWidth: metrics.right ? nil : .infinity, maxHeight: .infinity)
            // 제목 줄 아래 선: 둥근 판 안에서만 긋는다
            .overlay(alignment: .bottom) { Rectangle().fill(Tok.line).frame(height: 1).padding(.horizontal, PaperShape.inset) }

            if metrics.right {
                HStack(spacing: 0) {
                    // 탭이 칸보다 넓으면 탭 줄이 오른쪽에서 잘리고, 칸 단추는 늘 보인다
                    HStack(spacing: 2) {
                        ForEach(Self.liveTabs(model), id: \.0) { tab in
                            let off = false
                            TabItem(tab: tab, on: model.rightTab == tab.0, narrow: metrics.narrow) { model.rightTab = tab.0 }
                                .opacity(off ? 0.4 : 1)
                                .allowsHitTesting(!off)
                        }
                        // 새 탭: 고르는 동안에는 그림 없는 「새 탭」이 고른 탭으로 붙는다
                        if model.rightTab == "pick" {
                            TabItem(tab: ("pick", "새 탭", "", false), on: true, narrow: false) {}
                        }
                        BarButton(icon: "plus", on: model.rightTab == "pick", size: 15, glass: true) { model.rightTab = "pick" }
                            .padding(.leading, 2)
                            .help("새 탭")
                    }
                    .fixedSize(horizontal: true, vertical: false)
                    .frame(minWidth: 0, maxWidth: .infinity, alignment: .leading)
                    .clipped()
                    BarButton(icon: "panel", on: true, glass: true) { model.rightShown = false }
                        .padding(.leading, 2)
                }
                .padding(.leading, 14).padding(.trailing, 10)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                // 오른쪽 칸의 탭 줄: 아래 칸과 같은 유리
                .background { PaneGlass(shot: Tok.panelTop) }
                .overlay(alignment: .bottom) { Rectangle().fill(Tok.line).frame(height: 1) }
            }
        }
        .padding(.top, PaperShape.inset)
        .frame(height: WindowMetrics.top)
        .zIndex(3)
    }

    /// 확대 단추: − 단계 이름 +. 과정 전부에서 +는 옅다.
    private var zoomControl: some View {
        let level = Int(model.zoom.rounded())
        return HStack(spacing: 0) {
            zoomStep("minus", on: true) { model.step(-1) }
            Text(Self.levels[max(0, min(3, level))]).font(.system(size: 12.5, weight: .medium)).foregroundStyle(Tok.fg).padding(.horizontal, 4)
            zoomStep("plus", on: level < 3) { model.step(1) }
        }
        .frame(height: 28)
        .background(Tok.panel, in: RoundedRectangle(cornerRadius: 9))
        .overlay(RoundedRectangle(cornerRadius: 9).strokeBorder(Tok.line, lineWidth: 1))
    }

    private func zoomStep(_ icon: String, on: Bool, _ action: @escaping () -> Void) -> some View {
        ZoomStep(icon: icon, on: on, action: action)
    }
}

/// 확대 단추의 −와 +(.zoom span): 누를 수 있으면 포인터를 올릴 때 진해지고, 끝 단계의 +는 옅다(.off).
struct ZoomStep: View {
    let icon: String
    let on: Bool
    let action: () -> Void
    @State private var over = false

    var body: some View {
        Button(action: action) {
            SVGIcon(d: WinIcon.d(icon)).frame(width: 13, height: 13)
                .foregroundStyle(!on ? Tok.chipLine : over ? Tok.fg : Tok.muted)
                .frame(width: 26, height: 26).contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .allowsHitTesting(on)
        .onHover { over = $0 }
    }
}

/// 제목 줄의 작은 단추(28): 켜진 것은 칩 바탕.
struct BarButton: View {
    let icon: String
    let on: Bool
    var size = 16.0
    /// 유리 위(오른쪽 칸의 탭 줄)에 놓인 단추
    var glass = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            SVGIcon(d: WinIcon.d(icon)).frame(width: size, height: size).foregroundStyle(on ? Tok.fg : Tok.muted)
                .frame(width: 28, height: 28)
                .background(on ? (glass ? Tok.glassChip : Tok.chip) : ThemeColor(light: .clear, dark: .clear), in: RoundedRectangle(cornerRadius: 8))
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

/// 오른쪽 칸의 탭: 그림과 이름(주소·파일은 고정폭 12.5, 최대 150), 고른 탭은 글자가 진하고 아래에 포인트 색 점(8)과 닫기.
struct TabItem: View {
    let tab: (String, String, String, Bool)
    let on: Bool
    let narrow: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 7) {
                if !tab.2.isEmpty { SVGIcon(d: WinIcon.d(tab.2)).frame(width: 15, height: 15) }
                if !narrow || on {
                    // 글 길이만큼, 150을 넘으면 말줄임
                    let natural = TextMeasure.width(tab.1, size: tab.3 ? 12.5 : 13, mono: tab.3) + 0.5
                    Text(tab.1)
                        .font(tab.3 ? .system(size: 12.5, design: .monospaced) : .system(size: 13))
                        .tracking(tab.3 ? TextMeasure.monoTracking(12.5) : 0)
                        .lineLimit(1).truncationMode(.tail).frame(width: min(150, natural), alignment: .leading)
                }
                if on {
                    SVGIcon(d: WinIcon.d("x")).frame(width: 10, height: 10).foregroundStyle(Tok.dim)
                        .frame(width: 16, height: 16).padding(.leading, -1).padding(.trailing, -3)
                }
            }
            .foregroundStyle(on ? Tok.fg : Tok.muted)
            .padding(.horizontal, 9).frame(height: 44)
            .overlay(alignment: .bottom) {
                if on {
                    // 아래 칸의 유리(NSView)가 SwiftUI 위에 그려져 선 아래로 내려간 부분이 가려지므로 점은 선 바로 위에 둔다
                    Circle().fill(Tok.accent).frame(width: 8, height: 8)
                        .offset(y: -3)
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

/// 작업대 넓게 쓸 때의 대화 줄(.mini): 선과 노드만 남는다. 턴마다 요청의 고리, 도구마다 육각형, 답의 점. 일하는 중인 턴은 지금까지의 도구만 있다.
/// 아래(.homeonly)에 레일 마크가 제자리에 있다.
struct MiniRail: View {
    let model: ZoomModel
    let now: Date
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        let turns = model.turns(at: now)
        let nodes = Self.nodes(turns)
        GeometryReader { g in
            let lineH = g.size.height - 84
            ZStack(alignment: .topLeading) {
                Rectangle().fill(Tok.railLine).frame(width: 1.5, height: max(0, lineH - 22)).offset(x: 42 - 0.75, y: 22)
                ForEach(Array(nodes.enumerated()), id: \.offset) { _, n in
                    let y = lineH * n.1 / 100
                    Group {
                        switch n.0 {
                        case "rq": Circle().fill(Tok.panel).overlay(Circle().strokeBorder(Tok.dim, lineWidth: 1.5)).frame(width: 10, height: 10)
                                .background(Circle().fill(Tok.panel).padding(-3))
                        case "an": Circle().fill(Tok.accent).frame(width: 9, height: 9).background(Circle().fill(Tok.panel).padding(-3))
                        default: MiniHex().frame(width: 16, height: 18)
                        }
                    }
                    .position(x: 42, y: y)
                }
                // 아래: 선이 레일 마크로 들어온다
                Rectangle().fill(Tok.railLine).frame(width: 1.5, height: 20).offset(x: 42 - 0.75, y: lineH)
                RailMark(model: model, now: now, trayShown: false, action: { model.railMini = false })
                    .frame(width: 54, height: 54)
                    .offset(x: 15, y: lineH + 8)
            }
        }
    }

    /// 노드의 자리(%): 예시 대화에서 센다. 턴 사이 2, 도구마다 1, 답 1.4.
    static func nodes(_ turns: [Turn]) -> [(String, Double)] {
        var out: [(String, Double)] = []
        var at = 0.0
        for (i, t) in turns.enumerated() {
            if i > 0 { at += 2 }
            out.append(("rq", at))
            for step in t.process where step.tool != nil { at += 1; out.append(("hx", at)) }
            if t.answer != nil { at += 1.4; out.append(("an", at)) }
        }
        return out.map { ($0.0, 8 + 88 * $0.1 / max(1, at)) }
    }
}

/// 접힌 대화 줄의 육각형 노드(.hexn): 판 색 바탕, 노드 선.
struct MiniHex: View {
    var body: some View {
        Canvas { ctx, size in
            let sx = size.width / 16, sy = size.height / 18
            var p = Path()
            p.addLines([(8, 1), (15, 5), (15, 13), (8, 17), (1, 13), (1, 5)].map { CGPoint(x: $0.0 * sx, y: $0.1 * sy) })
            p.closeSubpath()
            ctx.fill(p, with: .style(Tok.node))
            ctx.stroke(p, with: .style(Tok.nodeLine), style: StrokeStyle(lineWidth: 1.5, lineJoin: .round))
        }
    }
}

/// 사이드바 티켓의 메뉴
struct TicketMenu: View {
    let model: ZoomModel
    let name: String
    var body: some View {
        Button("이름 바꾸기…") { model.renameTicket(named: name) }
        Button("보관") { model.archiveTicket(named: name) }
        Divider()
        Button("지우기…", role: .destructive) { model.deleteTicket(named: name) }
    }
}
