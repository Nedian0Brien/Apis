import SwiftUI

/// 입력 영역(받침)의 상태. 기준: design `chat-input.html`과 합친 화면의 부품 `src/chat_kit.js`의 `dockNode`.
struct DockState {
    struct Item: Identifiable { let id: Int; var text: String; var born: Double; var goneAt: Double? }

    var question = DockState.ask
    /// 물음이 옅은지(일하는 동안 「덧붙일 말이 있나요?」)
    var soft = false
    /// 받침이 나와 있는지. 일하는 동안 전달한 뒤에는 들어가 있다.
    var trayShown = true
    var working = false
    var queue: [Item] = []
    /// 답 받기: 받침에 올린 물음과 고른 것, 물음이 여럿일 때 「n/m」
    var asking: AskSpec?
    var chosen: Set<Int> = []
    var note = ""
    var text = ""
    /// 나오는 움직임과 감기는 움직임이 시작한 시각(절대 초)
    var drawAt: Double?
    var reelAt: Double?
    var model = "Fable 5.2"
    var captionRest = " · Claude Code · 고칠 때 묻지 않음"
    /// 지금 티켓의 컨텍스트: 쓴 토큰과 한도(데몬의 lastUsage). 모르면 nil
    var context: ContextUse?
    /// 함께 보낼 파일(이미지 밖의 첨부). 보낼 때 데몬에 올린다
    var files: [String] = []
    /// 받침 안, 글 위에 꼬리표로 서는 첨부(그림과 파일). 화면이 `dockState`에서 채운다
    var atts: [DockAtt] = []
    /// 글 쓰는 자리 위에 더 비우는 높이(새 티켓 화면에서 판 위에 걸친 마크 몫)
    var headroom = 0.0

    static let ask = "무엇을 할까요?", more = "덧붙일 말이 있나요?"

    var placeholder: String {
        if let a = asking { return a.kind == "perm" ? "거절할 때 이유를 적을 수 있습니다" : a.kind == "merge" ? "다른 말을 적어 마크에게 전하기" : "직접 적어 답하기" }
        return soft ? "채우면 턴이 끝날 때 전달됩니다" : "지시를 적거나 말하세요"
    }
    /// 전달할 수 있는지(채운 글이나 여러 개 고른 것이 있다)
    var filled: Bool {
        !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || (asking?.multi == true && !chosen.isEmpty)
            || (attached && asking == nil && !working)
    }
    /// 글 없이도 보낼 것이 붙어 있는지(그림, 파일, 짚은 것). 티켓 받침에서만 쓴다
    var attached = false
}

/// 받침에 붙인 것 하나(시안 chat-input.html의 .atts .tg): 그림이나 파일의 그림, 폴더(옅게), 이름(굵게), 빼기
struct DockAtt: Identifiable, Hashable {
    /// 빼기에 쓰는 열쇠(파일은 경로, 그림은 "img:" + id)
    let id: String
    let image: Bool
    var dir = ""
    let name: String

    /// 꼬리표의 폭: 안쪽 7·6, 그림 13, 사이 6, 고정폭 12.5의 폴더와 이름, 빼기 16. 칸보다 넓으면 이름이 줄어든다
    @MainActor func width(max: Double) -> Double {
        let text = TextMeasure.width(dir, size: 12.5, mono: true) + TextMeasure.width(name, size: 12.5, mono: true, weight: .semibold)
        return min(max, 7 + 13 + 6 + text * 1.04 + 6 + 16 + 6)
    }
}

/// 컨텍스트 창을 얼마나 썼는지
struct ContextUse: Equatable {
    var used: Double
    var max: Double
    var share: Double { max > 0 ? min(1, used / max) : 0 }
}

/// 받침의 치수. 시안의 CSS 값이고, 화면 밖 Chrome으로 그린 시안(`apple/parity/capture/dockref.py`)과 견줘 맞췄다.
enum DockMetrics {
    static let rail = ChatMetrics.rail, mk = ChatMetrics.mark
    /// 선 위의 높이(8 + 마크 반 − .75)와 그 아래 여백
    static let headHeight = 8 + 54.0 / 2 - 0.75
    static let headPad = 6.0
    /// 받침의 왼쪽 끝(선의 자리)과 채우는 자리의 안쪽 여백
    static let trayX = rail / 2 - 0.75
    static let innerPad = rail / 2 - 14.75
    static let radius = 16.0
    static let textTop = 13.0, textTopAfter = 8.0, textBottom = 2.0, textMin = 39.0, textMax = 180.0
    static let textLine = 15.5 * 1.55
    /// 글이 시작하는 높이: 고를 것이나 첨부가 위에 있으면 8, 아니면 13
    static func textTop(_ s: DockState) -> Double { (s.asking != nil || !s.atts.isEmpty ? textTopAfter : textTop) + s.headroom }
    static let rowHeight = 46.0
    static let queueTop = 10.0, itemHeight = 34.0, itemGap = 4.0
    static let picksTop = 12.0, picksGap = 6.0
    /// 첨부 줄(.atts): 위 14, 왼쪽 14, 오른쪽 12, 사이 6, 꼬리표 높이(12.5 × 1.5 + 2 + 2). 첨부가 있으면 글은 위 8에서 시작한다
    static let attsTop = 14.0, attsLeft = 14.0, attsRight = 12.0, attsGap = 6.0, attHeight = 12.5 * 1.5 + 4
}

/// 받침: 선 끝의 마크(누를 수 있는 물체), 선 위의 물음, 빛의 선으로 그려 낸 판과 채우는 자리.
struct DockView<MarkSlot: View, Field: View>: View {
    let state: DockState
    let width: Double
    var now = 0.0
    @ViewBuilder var mark: () -> MarkSlot
    /// 채우는 자리(글을 쓰는 곳). 정지 그림에서는 자리표시 글이 선다.
    @ViewBuilder var field: () -> Field
    var onMark: () -> Void = {}
    var onCaption: () -> Void = {}
    var onSend: () -> Void = {}
    var onHalt: () -> Void = {}
    var onSteer: (Int) -> Void = { _ in }
    var onDrop: (Int) -> Void = { _ in }
    var onPick: (Int) -> Void = { _ in }
    var onPerm: (String) -> Void = { _ in }
    /// 마이크: 받아쓰기를 켜고 끈다(Dictation.swift)
    var onMic: () -> Void = {}
    var onUnattach: (String) -> Void = { _ in }
    /// 클립: 붙일 파일·그림을 고른다(⌘⇧A와 같다)
    var onAttach: () -> Void = {}
    /// 받아쓰기 중인지(마이크가 빨갛게 선다)
    var listening = false
    /// 마크 위로 대화 줄의 선이 내려오는지(칸반의 판 아래 받침에는 없다: .kb-ask .ch-dock::before)
    var topLine = true
    /// 마크와 물음 없이 판만(새 티켓 화면: 마크와 물음은 화면 가운데에 크게 따로 선다). 판의 네 모서리가 모두 둥글다
    var bare = false

    private typealias D = DockMetrics
    @Environment(\.colorScheme) private var scheme

    /// 채우는 자리의 높이(글 줄 수에 따라 39~180)
    @MainActor static func fieldHeight(_ state: DockState, width: Double) -> Double {
        let top = D.textTop(state)
        // 줄바꿈과, 채우는 자리 너비(안쪽 여백 14씩)에서 꺾인 줄을 함께 센다
        let textW = width - D.trayX - D.innerPad - 28
        let paragraphs = state.text.split(separator: "\n", omittingEmptySubsequences: false).map(String.init)
        let lines = state.text.isEmpty ? 1 : Double(paragraphs.map { TextMeasure.lines($0, size: 15.5, width: textW) }.reduce(0, +))
        return min(D.textMax, max(D.textMin, top + lines * D.textLine + D.textBottom))
    }

    /// 받침 위 쌓인 것과 고를 것, 첨부 줄의 높이
    @MainActor static func topHeight(_ state: DockState, width: Double) -> Double {
        attsHeight(state, width: width) + {
            if let a = state.asking { return D.picksTop + PicksView.height(a, width: width - D.trayX - D.innerPad - 26) }
            let live = state.queue.filter { $0.goneAt == nil }
            guard !live.isEmpty else { return 0 }
            return D.queueTop + Double(live.count) * D.itemHeight + Double(live.count - 1) * D.itemGap
        }()
    }

    /// 첨부 줄이 놓일 폭
    static func attsWidth(_ width: Double) -> Double { width - D.trayX - D.innerPad - D.attsLeft - D.attsRight }

    /// 첨부 꼬리표를 줄마다 나눈다(flex-wrap)
    @MainActor static func attRows(_ atts: [DockAtt], width: Double) -> [[DockAtt]] {
        let avail = attsWidth(width)
        var rows: [[DockAtt]] = [], x = 0.0
        for a in atts {
            let w = a.width(max: avail)
            if rows.isEmpty || x + D.attsGap + w > avail { rows.append([a]); x = w } else { rows[rows.count - 1].append(a); x += D.attsGap + w }
        }
        return rows
    }

    @MainActor static func attsHeight(_ state: DockState, width: Double) -> Double {
        let n = Double(attRows(state.atts, width: width).count)
        return n == 0 ? 0 : D.attsTop + n * D.attHeight + (n - 1) * D.attsGap
    }

    @MainActor static func trayHeight(_ state: DockState, width: Double) -> Double {
        topHeight(state, width: width) + fieldHeight(state, width: width) + D.rowHeight
    }

    /// 받침까지 더한 높이. 받침이 들어가 있으면 마크 자리만.
    @MainActor static func height(_ state: DockState, width: Double) -> Double {
        state.trayShown ? D.headHeight + trayHeight(state, width: width) : max(D.headHeight, 8 + D.mk + 6)
    }

    var body: some View {
        let _ = Perf.body("DockView")
        let trayW = width - D.trayX
        let trayH = Self.trayHeight(state, width: width)
        let draw = DockMotion.draw(state.drawAt, now: now)
        let reel = DockMotion.reel(state.reelAt, now: now)
        if bare {
            tray(width: width, height: trayH, draw: draw, reel: reel)
                .frame(width: width, height: trayH, alignment: .topLeading)
                .opacity(state.trayShown ? 1 : 0)
        } else {
        ZStack(alignment: .topLeading) {
            // 선이 받침의 마크로 들어온다(.dock::before)
            if topLine { Rectangle().fill(Tok.railLine).frame(width: 1.5, height: 20).offset(x: D.trayX) }

            if state.trayShown {
                tray(width: trayW, height: trayH, draw: draw, reel: reel)
                    .offset(x: D.trayX, y: D.headHeight)
            }
            head(draw: draw, reel: reel)
                .frame(width: width - D.rail - 2, height: D.headHeight - D.headPad, alignment: .bottomLeading)
                .offset(x: D.rail)

            // 마크: 누를 수 있는 물체(왼쪽 위 8). 받침이 나와 있으면 마크 뒤 육각형의 오른쪽 아래 사분면이 받침 색이다
            mark()
                .frame(width: D.mk, height: D.mk)
                .offset(x: D.rail / 2 - D.mk / 2, y: 8)
        }
        .frame(width: width, height: Self.height(state, width: width), alignment: .topLeading)
        }
    }

    // MARK: 선 위: 물음과 꼬리표 또는 멈춤

    @ViewBuilder
    private func head(draw: DockMotion.Draw?, reel: Double?) -> some View {
        HStack(alignment: .bottom, spacing: 12) {
            question(draw: draw)
            if !state.note.isEmpty {
                Text(state.note).font(.system(size: 13)).foregroundStyle(Tok.muted).frame(height: 22)
            }
            Spacer(minLength: 0)
            if state.working {
                Button(action: onHalt) {
                    HStack(spacing: 5) {
                        RoundedRectangle(cornerRadius: 2 * 12 / 24).frame(width: 10 * 12 / 24, height: 10 * 12 / 24).frame(width: 12, height: 12)
                        Text("멈춤").font(.system(size: 12.5))
                    }
                    .foregroundStyle(Tok.sub)
                    .padding(.leading, 6).padding(.trailing, 8).frame(height: 22)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            } else if state.trayShown && state.asking == nil {
                Button(action: onCaption) {
                    (Text(state.model) + Text(state.captionRest))
                        .font(.system(size: 12.5)).foregroundStyle(Tok.muted)
                        .padding(.horizontal, 6).frame(height: 22)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .opacity(draw?.fill ?? 1)
            }
        }
        .opacity(reel.map { 1 - clamp01($0 / 0.14) } ?? 1)
    }

    /// 마크의 물음: 낱말마다 흐림이 걷히며 나타난다(나올 때, 낱말 사이 60ms, 지연 .32초).
    private func question(draw: DockMotion.Draw?) -> some View {
        let words = state.question.split(separator: " ").map(String.init)
        return HStack(spacing: 0) {
            ForEach(Array(words.enumerated()), id: \.offset) { i, w in
                let k = draw?.word(i) ?? 1
                Text(w + (i < words.count - 1 ? " " : ""))
                    .opacity(k).blur(radius: 7 * (1 - k)).offset(y: 5 * (1 - k))
            }
        }
        .font(.system(size: 15.5, weight: state.soft ? .medium : .semibold))
        .tracking(-0.0775)
        .foregroundStyle(state.soft ? Tok.muted : Tok.fg)
        .lineLimit(1)
        .frame(height: 22)
    }

    // MARK: 받침

    @ViewBuilder
    private func tray(width w: Double, height h: Double, draw: DockMotion.Draw?, reel: Double?) -> some View {
        let shape = UnevenRoundedRectangle(topLeadingRadius: bare ? D.radius : 0, bottomLeadingRadius: D.radius, bottomTrailingRadius: D.radius, topTrailingRadius: D.radius)
        let face = draw?.face ?? 1, melt = reel.map { 1 - CubicBezier.easeIn(clamp01($0 / 0.18)) } ?? 1
        let faceOpacity = face * melt
        ZStack(alignment: .topLeading) {
            // 면: 금속의 가장자리(위가 밝고 아래가 어둡다)와 그림자
            shape.fill(Tok.card)
                .overlay(shape.strokeBorder(LinearGradient(colors: [Tok.edgeHi.color(scheme), Tok.edgeLo.color(scheme)], startPoint: .top, endPoint: .bottom), lineWidth: 1.5))
                .themeShadow(Tok.trayShadow, scheme)
                .scaleEffect(draw.map { 0.992 + 0.008 * $0.face } ?? 1)
                .opacity(faceOpacity)

            inner(width: w, height: h)
                .opacity((draw?.fill ?? 1) * (reel.map { 1 - CubicBezier.easeIn(clamp01($0 / 0.16)) } ?? 1))

            // 빛의 선: 마크에서 나와 시계 방향으로 한 바퀴(나올 때), 감길 때는 전달 단추 쪽에서 두 갈래로 마크로
            DockLine(width: w, height: h, draw: draw, reel: reel, sand: state.asking != nil)
        }
        .frame(width: w, height: h, alignment: .topLeading)
    }

    private func inner(width w: Double, height h: Double) -> some View {
        let innerW = w - D.innerPad
        return VStack(alignment: .leading, spacing: 0) {
            if let a = state.asking {
                PicksView(spec: a, chosen: state.chosen, width: innerW - 26, onPick: onPick, onPerm: onPerm)
                    .padding(.top, D.picksTop).padding(.leading, 14).padding(.trailing, 12)
            } else if !state.queue.isEmpty {
                VStack(spacing: D.itemGap) {
                    ForEach(state.queue) { item in
                        QueueRow(item: item, now: now, steer: { onSteer(item.id) }, drop: { onDrop(item.id) })
                    }
                }
                .padding(.top, D.queueTop).padding(.leading, 12).padding(.trailing, 10)
            }
            // 붙인 것: 고를 것·쌓인 것 아래, 글 쓰는 자리 바로 위의 꼬리표(시안 .atts)
            if !state.atts.isEmpty {
                VStack(alignment: .leading, spacing: D.attsGap) {
                    ForEach(Array(Self.attRows(state.atts, width: width).enumerated()), id: \.offset) { _, row in
                        HStack(spacing: D.attsGap) {
                            ForEach(row) { a in AttTag(att: a, maxWidth: Self.attsWidth(width)) { onUnattach(a.id) } }
                        }
                    }
                }
                .padding(.top, D.attsTop).padding(.leading, D.attsLeft).padding(.trailing, D.attsRight)
            }
            field()
                .frame(width: innerW, height: Self.fieldHeight(state, width: width), alignment: .topLeading)
            HStack(spacing: 4) {
                if let c = state.context { ContextGauge(use: c).padding(.leading, 4) }
                Spacer(minLength: 6)
                Button(action: onAttach) {
                    SVGIcon(d: ChatIcon.dockClip).frame(width: 17, height: 17).foregroundStyle(Tok.muted)
                        .frame(width: 30, height: 30).contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .help("파일·그림 붙이기 (⌘⇧A)")
                .accessibilityLabel("파일·그림 붙이기")
                // 마이크(말로 채우기): 받아쓰는 동안 경고 색
                Button(action: onMic) {
                    SVGIcon(d: ChatIcon.dockMic).frame(width: 17, height: 17).foregroundStyle(listening ? Tok.minus : Tok.muted)
                        .frame(width: 30, height: 30).contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("말로 채우기")
                Button(action: onSend) {
                    HStack(spacing: 7) {
                        Text("전달").font(.system(size: 13.5, weight: .medium))
                        SVGIcon(d: ChatIcon.dockGive).frame(width: 13, height: 13).opacity(0.75)
                    }
                    .padding(.leading, 14).padding(.trailing, 12).frame(height: 30)
                    .foregroundStyle(state.filled ? Tok.goFg : Tok.dim)
                    .background(state.filled ? Tok.go : ThemeColor(light: .clear, dark: .clear), in: RoundedRectangle(cornerRadius: 9))
                    .overlay(RoundedRectangle(cornerRadius: 9).strokeBorder(state.filled ? .clear : Tok.chipLine.color(scheme), lineWidth: 1))
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                // .disabled는 글자를 한 번 더 옅게 한다: 시안의 옅은 색(--dim) 그대로 두고 누르기만 막는다
                .allowsHitTesting(state.filled)
                .padding(.leading, 4)
            }
            .padding(.leading, 8).padding(.trailing, 10).padding(.top, 6).padding(.bottom, 10)
            .frame(width: innerW, height: D.rowHeight)
        }
        .padding(.leading, D.innerPad)
        .frame(width: w, height: h, alignment: .topLeading)
    }
}

/// 컨텍스트 막대: 작은 고리와 쓴 몫. 80%를 넘으면 고리가 경고 색이 된다(곧 대화 줄임이 온다)
struct ContextGauge: View {
    let use: ContextUse
    var body: some View {
        let k = use.share
        let warn = k >= 0.8
        HStack(spacing: 5) {
            ZStack {
                Circle().stroke(Tok.line, lineWidth: 2)
                Circle().trim(from: 0, to: max(0.02, k)).stroke(warn ? Tok.minus : Tok.muted, style: StrokeStyle(lineWidth: 2, lineCap: .round))
                    .rotationEffect(.degrees(-90))
            }
            .frame(width: 12, height: 12)
            Text("\(Int((k * 100).rounded()))%").font(.system(size: 11.5).monospacedDigit()).foregroundStyle(warn ? Tok.minus : Tok.dim)
        }
        .frame(height: 30)
        .help("컨텍스트 \(TimelineMapper.tokenWords(Int(use.used))) / \(TimelineMapper.tokenWords(Int(use.max)))")
        .accessibilityLabel("컨텍스트 \(Int((k * 100).rounded()))퍼센트 사용")
    }
}

/// 첨부 꼬리표(시안 .tg): 파일 색 12% 바탕, 모서리 6, 고정폭 12.5. 그림과 파일은 파일 색, 폴더는 옅게, 이름은 굵게.
struct AttTag: View {
    let att: DockAtt
    let maxWidth: Double
    let remove: () -> Void
    @Environment(\.colorScheme) private var scheme
    static let fileIcon = "M13.5 3.5h-7v17h11v-13zM13.5 3.5v4h4M9.5 12.5h5M9.5 16.5h5"
    static let imageIcon = "M4 5.5h16v13H4zM4 15.5l4.5-4.5 4 4 2.5-2.5 5 5"

    var body: some View {
        HStack(spacing: 6) {
            SVGIcon(d: att.image ? Self.imageIcon : Self.fileIcon).frame(width: 13, height: 13).foregroundStyle(Tok.kFile)
            (Text(att.dir).foregroundStyle(Tok.muted) + Text(att.name).fontWeight(.semibold).foregroundStyle(Tok.fg))
                .font(.mono(12.5)).lineLimit(1).truncationMode(.middle)
            Button(action: remove) {
                SVGIcon(d: WinIcon.d("x")).frame(width: 10, height: 10).foregroundStyle(Tok.dim)
                    .frame(width: 16, height: 16).contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .help("빼기")
            .accessibilityLabel("\(att.name) 빼기")
        }
        .padding(.leading, 7).padding(.trailing, 6).padding(.vertical, 2)
        .frame(height: DockMetrics.attHeight)
        // 들어가면 제 폭 그대로, 칸보다 넓으면 칸 폭에서 이름이 가운데부터 줄어든다
        .modifier(AttWidth(fits: att.width(max: .infinity) < maxWidth, maxWidth: maxWidth))
        .background(Tok.kFile.color(scheme).opacity(0.12), in: RoundedRectangle(cornerRadius: 6))
    }
}

/// 받침의 빛의 선(.ln, .hf, .lt). 경로는 시안의 `trace()` 그대로다: 왼쪽 위(마크 자리)에서 나와 시계 방향으로 돌아 마크로 돌아온다.
struct DockLine: View {
    let width: Double
    let height: Double
    let draw: DockMotion.Draw?
    let reel: Double?
    let sand: Bool
    @Environment(\.colorScheme) private var scheme

    static func outline(_ w: Double, _ h: Double) -> Path {
        let e = 0.75, r = min(15.25, h / 2 - e)
        var p = Path()
        p.move(to: CGPoint(x: 0, y: e))
        p.addLine(to: CGPoint(x: w - e - r, y: e))
        p.addArc(center: CGPoint(x: w - e - r, y: e + r), radius: r, startAngle: .degrees(-90), endAngle: .degrees(0), clockwise: false)
        p.addLine(to: CGPoint(x: w - e, y: h - e - r))
        p.addArc(center: CGPoint(x: w - e - r, y: h - e - r), radius: r, startAngle: .degrees(0), endAngle: .degrees(90), clockwise: false)
        p.addLine(to: CGPoint(x: e + r, y: h - e))
        p.addArc(center: CGPoint(x: e + r, y: h - e - r), radius: r, startAngle: .degrees(90), endAngle: .degrees(180), clockwise: false)
        p.addLine(to: CGPoint(x: e, y: 0))
        return p
    }
    /// 감기는 두 갈래: 전달 단추 쪽(오른쪽 아래)에서 위로 돌아, 아래로 돌아 마크(왼쪽 위)에서 끝난다.
    static func halves(_ w: Double, _ h: Double) -> (Path, Path) {
        let e = 0.75, r = min(15.25, h / 2 - e)
        var up = Path()
        up.move(to: CGPoint(x: w - e, y: h - e - r))
        up.addLine(to: CGPoint(x: w - e, y: e + r))
        up.addArc(center: CGPoint(x: w - e - r, y: e + r), radius: r, startAngle: .degrees(0), endAngle: .degrees(-90), clockwise: true)
        up.addLine(to: CGPoint(x: 0, y: e))
        var down = Path()
        down.move(to: CGPoint(x: w - e, y: h - e - r))
        down.addArc(center: CGPoint(x: w - e - r, y: h - e - r), radius: r, startAngle: .degrees(0), endAngle: .degrees(90), clockwise: false)
        down.addLine(to: CGPoint(x: e + r, y: h - e))
        down.addArc(center: CGPoint(x: e + r, y: h - e - r), radius: r, startAngle: .degrees(90), endAngle: .degrees(180), clockwise: false)
        down.addLine(to: CGPoint(x: e, y: 0))
        return (up, down)
    }

    var body: some View {
        Canvas { ctx, _ in
            let light = (sand ? Tok.sand : Tok.beam).color(scheme)
            if let d = draw, d.line > 0.001 {
                let path = Self.outline(width, height).trimmedPath(from: 0, to: d.trace)
                var g = ctx
                g.opacity = d.line
                g.addFilter(.shadow(color: light, radius: 3))
                g.stroke(path, with: .color(light), style: StrokeStyle(lineWidth: 1.8, lineCap: .round))
            }
            if let r = reel {
                let k = DockMotion.reelEase(clamp01(r / 0.52))
                let (up, down) = Self.halves(width, height)
                for half in [up, down] {
                    ctx.stroke(half.trimmedPath(from: k, to: 1), with: .color(Tok.railLine.color(scheme)), lineWidth: 1.5)
                    var g = ctx
                    g.addFilter(.shadow(color: light, radius: 4))
                    g.stroke(half.trimmedPath(from: k, to: min(1, k + 0.12)), with: .color(light), style: StrokeStyle(lineWidth: 2.6, lineCap: .round))
                }
            }
        }
        .frame(width: width, height: height)
        .allowsHitTesting(false)
    }
}

/// 받침의 움직임. 모두 시안의 키프레임 값이고 시각의 함수다.
enum DockMotion {
    struct Draw {
        /// 선이 그려진 정도(0~1), 선의 투명도(다 그린 뒤 가라앉는다), 받침 면, 물음·꼬리표·채우는 자리의 나타남
        var trace: Double, line: Double, face: Double, fill: Double
        var age: Double
        /// 물음의 낱말 i(.55초 --glide, 지연 .32초 + i × 60ms)
        func word(_ i: Int) -> Double { CubicBezier(0.22, 1, 0.36, 1)(clamp01((age - 0.32 - Double(i) * 0.06) / 0.55)) }
    }
    static let drawEase = CubicBezier(0.3, 0.7, 0.2, 1)
    static let solidEase = CubicBezier(0.22, 1, 0.36, 1)
    static let reelEase = CubicBezier(0.45, 0, 0.8, 0.5)

    /// 나올 때: 선이 .6초에 한 획으로 윤곽을 그리고 .56초부터 .36초에 가라앉는다. 면은 .44초부터 .5초에 차오른다. 글은 .34초부터 .25초.
    static func draw(_ at: Double?, now: Double) -> Draw? {
        guard let at else { return nil }
        let a = now - at
        guard a < 1.1 else { return nil }
        let trace = drawEase(clamp01(a / 0.6))
        let line = a < 0.56 ? 1 : 1 - CubicBezier.easeOut(clamp01((a - 0.56) / 0.36))
        let face = solidEase(clamp01((a - 0.44) / 0.5))
        let fill = CubicBezier.easeOut(clamp01((a - 0.34) / 0.25))
        return Draw(trace: trace, line: line, face: face, fill: fill, age: a)
    }

    /// 감길 때: 시작한 뒤의 초. .54초가 지나면 끝난다.
    static func reel(_ at: Double?, now: Double) -> Double? {
        guard let at else { return nil }
        let a = now - at
        return a >= 0 && a < 0.54 ? a : nil
    }
}

/// 받침 위에 쌓인 것 하나: 글, 지금 끼워 넣기, 빼기. 들어올 때 아래에서 떠오르고(.26초), 마크에게 갈 때 왼쪽으로 미끄러지며 사라진다.
struct QueueRow: View {
    let item: DockState.Item
    let now: Double
    let steer: () -> Void
    let drop: () -> Void

    var body: some View {
        let inK = CubicBezier(0.22, 1, 0.36, 1)(clamp01((now - item.born) / 0.26))
        let goK = item.goneAt.map { clamp01((now - $0) / 0.26) } ?? 0
        HStack(spacing: 4) {
            Text(item.text).font(.system(size: 13.5)).foregroundStyle(Tok.sub).lineLimit(1).truncationMode(.tail)
                .frame(maxWidth: .infinity, alignment: .leading)
            Button(action: steer) {
                Text("지금 끼워 넣기").font(.system(size: 12.5)).foregroundStyle(Tok.muted).padding(.horizontal, 8).frame(height: 26).contentShape(Rectangle())
            }.buttonStyle(.plain)
            Button(action: drop) {
                SVGIcon(d: ChatIcon.dockX).frame(width: 11, height: 11).foregroundStyle(Tok.muted).frame(width: 26, height: 26).contentShape(Rectangle())
            }.buttonStyle(.plain).accessibilityLabel("빼기")
        }
        .padding(.leading, 12).padding(.trailing, 5).padding(.vertical, 4)
        .frame(height: DockMetrics.itemHeight)
        .background(Tok.chip, in: RoundedRectangle(cornerRadius: 9))
        .overlay(RoundedRectangle(cornerRadius: 9).strokeBorder(Tok.chipLine, lineWidth: 1))
        .opacity(inK * (1 - CubicBezier.easeIn(goK)))
        .offset(x: -28 * CubicBezier(0.5, 0, 0.9, 0.5)(goK), y: 6 * (1 - inK))
        .scaleEffect(1 - 0.04 * goK)
    }
}

/// 답 받기: 받침에 올린 고를 것. 실행 허가는 실행할 것과 허락·늘 허락·거절, 결정 요청은 선택지(하나면 동그라미, 여러 개면 네모, 권장은 맨 위).
struct PicksView: View {
    let spec: AskSpec
    let chosen: Set<Int>
    let width: Double
    var onPick: (Int) -> Void = { _ in }
    var onPerm: (String) -> Void = { _ in }
    /// 고를 수 없는 것(첫 실행 안내에서 이 Mac에 없는 에이전트): 제자리에 흐리게 둔다
    var disabled: Set<Int> = []
    /// 고를 것 앞에 그릴 프로바이더 로고(첫 실행 안내의 에이전트 고르기)
    var logos: [String?] = []
    @Environment(\.colorScheme) private var scheme

    /// 높이: 허가는 실행할 것(8 + 18.4 + 1 + 20 + 9 + 2) + 6 + 단추 줄(32), 결정은 선택지마다(설명이 있으면 61.42) + 사이 6.
    @MainActor
    static func height(_ spec: AskSpec, width: Double) -> Double {
        if !spec.plan.isEmpty { return planHeight(spec, width: width) + 6 + 32 }
        if spec.kind == "perm" || spec.kind == "merge" { return 58.4 + 6 + 32 }
        let rows = spec.options.map { o -> Double in
            let small = o.1.isEmpty ? 0 : 1 + Double(TextMeasure.lines(o.1, size: 12.5, width: width - 2 - 23 - 26)) * 12.5 * 1.5
            return 8 + 14 * 1.62 + small + 9 + 2
        }
        return rows.reduce(0, +) + Double(max(0, rows.count - 1)) * 6
    }

    /// 계획 상자의 높이: 계획 글(13, 줄 1.5)과 안쪽 여백 20. 길면 280에서 멈추고 안에서 민다.
    @MainActor
    static func planHeight(_ spec: AskSpec, width: Double) -> Double {
        let lines = TextMeasure.lines(spec.plan, size: 13, width: width - 26)
        return min(280, Double(lines) * 13 * 1.5 + 20)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            if spec.kind == "perm" || spec.kind == "merge" {
                if !spec.plan.isEmpty {
                // 계획 승인: 계획 전문을 마크다운으로, 넘치면 상자 안에서 민다
                ScrollView(.vertical) {
                    Text(ChatMarkdown.attributed(spec.plan))
                        .font(.system(size: 13))
                        .lineHeight(.exact(points: 13 * 1.5))
                        .foregroundStyle(Tok.fg)
                        .textSelection(.enabled)
                        .frame(width: width - 26, alignment: .leading)
                        .padding(.vertical, 10)
                }
                .scrollIndicators(.automatic)
                .padding(.horizontal, 13)
                .frame(width: width, height: Self.planHeight(spec, width: width), alignment: .topLeading)
                .background(Tok.inset, in: RoundedRectangle(cornerRadius: 9))
                .overlay(RoundedRectangle(cornerRadius: 9).strokeBorder(Tok.chipLine, lineWidth: 1))
                } else {
                VStack(alignment: .leading, spacing: 1) {
                    Text(spec.place).font(.system(size: 11.5, design: .monospaced)).foregroundStyle(Tok.muted).frame(height: 18.4)
                    Text(spec.code).font(.system(size: 12.5, design: .monospaced)).foregroundStyle(Tok.fg).frame(height: 20)
                }
                .tracking(TextMeasure.monoTracking(12.5))
                .padding(.horizontal, 13).padding(.top, 9).padding(.bottom, 10)
                .frame(width: width, alignment: .leading)
                .background(Tok.inset, in: RoundedRectangle(cornerRadius: 9))
                .overlay(RoundedRectangle(cornerRadius: 9).strokeBorder(Tok.chipLine, lineWidth: 1))
                }
                HStack(spacing: 6) {
                    let labels = spec.kind == "merge" ? ["합치기", "PR 만들기", "나중에"]
                        : !spec.plan.isEmpty && spec.always.isEmpty ? ["허락", "거절"]
                        : ["허락", spec.always.isEmpty ? "이런 명령은 늘 허락" : spec.always, "거절"]
                    ForEach(labels, id: \.self) { label in
                        let yes = label == labels[0]
                        Button { onPerm(label) } label: {
                            Text(yes && !spec.plan.isEmpty ? "계획대로 진행" : label).font(.system(size: 13.5, weight: yes ? .medium : .regular))
                                .foregroundStyle(yes ? Tok.goFg : Tok.fg)
                                .padding(.horizontal, 12).frame(height: 30)
                                .background(yes ? Tok.go : ThemeColor(light: .clear, dark: .clear), in: RoundedRectangle(cornerRadius: 9))
                                .overlay(RoundedRectangle(cornerRadius: 9).strokeBorder(yes ? .clear : Tok.chipLine.color(scheme), lineWidth: 1))
                                .contentShape(Rectangle())
                        }.buttonStyle(.plain)
                    }
                }
                .padding(.top, 2)
            } else {
                ForEach(Array(spec.options.enumerated()), id: \.offset) { i, o in
                    let on = chosen.contains(i)
                    Button { onPick(i) } label: {
                        HStack(alignment: .center, spacing: 10) {
                            knob(on).frame(width: 16)
                            if i < logos.count, let logo = logos[i] { ProviderLogo(name: logo, size: 20) }
                            VStack(alignment: .leading, spacing: 1) {
                                HStack(spacing: 6) {
                                    Text(o.0).font(.system(size: 14, weight: .semibold)).foregroundStyle(Tok.fg)
                                    if i == 0 && spec.recommend { Text("권장").font(.system(size: 12, weight: .medium)).foregroundStyle(Tok.muted) }
                                }
                                .frame(height: 14 * 1.62)
                                if !o.1.isEmpty { Text(o.1).font(.system(size: 12.5)).lineHeight(.exact(points: 12.5 * 1.5)).foregroundStyle(Tok.sub).frame(minHeight: 18.75) }
                            }
                        }
                        .padding(.leading, 12).padding(.trailing, 13).padding(.top, 9).padding(.bottom, 10)
                        .frame(width: width, alignment: .leading)
                        .background(Tok.panel, in: RoundedRectangle(cornerRadius: 10))
                        .overlay(RoundedRectangle(cornerRadius: 10).strokeBorder(on ? Tok.sand.color(scheme).mix(with: Tok.chipLine.color(scheme), by: 0.3) : Tok.chipLine.color(scheme), lineWidth: 1))
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .disabled(disabled.contains(i))
                    .opacity(disabled.contains(i) ? 0.5 : 1)
                }
            }
        }
    }

    @ViewBuilder private func knob(_ on: Bool) -> some View {
        if spec.multi {
            RoundedRectangle(cornerRadius: 4).fill(on ? Tok.sand : ThemeColor(light: .clear, dark: .clear))
                .overlay(RoundedRectangle(cornerRadius: 4).strokeBorder(on ? .clear : Tok.bracket.color(scheme), lineWidth: 1.5))
                .frame(width: 14, height: 14)
        } else {
            Circle().strokeBorder(on ? Tok.sand : Tok.bracket, lineWidth: on ? 4.5 : 1.5).frame(width: 14, height: 14)
        }
    }
}

extension DockState {
    /// 대조 그림의 상태(시안 부품의 dockref.py와 같은 것)
    static func sample(_ name: String) -> DockState {
        var s = DockState()
        switch name {
        case "work":
            s.working = true; s.trayShown = false; s.question = ""
        case "more":
            s.working = true; s.question = more; s.soft = true
            s.queue = [Item(id: 1, text: "단추 옆 안내 문구도 같은 말로 맞춰 줘.", born: -10)]
        case "perm":
            s.working = true
            s.asking = AskSpec(kind: "perm", question: "이 명령을 실행해도 될까요?", place: "~/project/summary-api", code: "./scripts/publish-docs.sh --prod")
            s.question = s.asking!.question
        default: break
        }
        return s
    }
}

private struct AttWidth: ViewModifier {
    let fits: Bool
    let maxWidth: Double
    func body(content: Content) -> some View {
        if fits { content.fixedSize() } else { content.frame(width: maxWidth, alignment: .leading) }
    }
}

extension DockAtt {
    /// 파일 꼬리표: 바로 위 폴더 이름(옅게)과 파일 이름
    static func file(_ path: String) -> DockAtt {
        let url = URL(fileURLWithPath: path)
        let dir = url.deletingLastPathComponent().lastPathComponent
        return DockAtt(id: path, image: false, dir: dir.isEmpty || dir == "/" ? "" : dir + "/", name: url.lastPathComponent)
    }
}
