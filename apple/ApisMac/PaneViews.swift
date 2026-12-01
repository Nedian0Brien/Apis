import SwiftUI

// 오른쪽 칸의 탭. 기준: design `src/panes.js`, `src/panes.css`, `src/build_layout.py`(.pane, .pbar, .web, .dl, 새 탭).
// 모두 작업대의 다른 창이다. 마크의 흔적은 마크의 손 색(--hand), 사람이 짚은 것은 펜 색(--pen)으로 남는다.
// 그림이라 눌리지 않는다(시안도 inert). 내용은 예시 대화와 같은 이야기다.

/// 탭에서 짚은 것(PANE_PICKS): 대화 줄 끝의 「다음 요청에 함께 전해짐」에 올라간다.
enum PanePicks {
    static let lines: [String: [CtxLine]] = [
        "browser": [CtxLine(icon: "web", text: "입력 상자", addr: "localhost:3000")],
        "files": [CtxLine(icon: "code", text: "12–13줄", addr: "web/hero.tsx")],
        "changes": [CtxLine(icon: "diff", text: "이 부분 다시", addr: "web/hero.tsx:14")],
        "term": [CtxLine(icon: "term", text: "경고 1줄", addr: "npm run lint")],
        // 사이드 채팅: 짚은 답과, 곁의 마크가 고친 것(사람이 짚지 않아도 본 작업에 늘 전해진다)
        "chat": [CtxLine(icon: "chat", text: "strip()은 앞뒤만 지운다", addr: "사이드 채팅"),
                 CtxLine(icon: "edit", text: "사이드 채팅에서 고침", addr: "web/hero.tsx +1 −1", fixed: true)],
    ]
}

// MARK: 공용 조각

extension Font {
    static func mono(_ size: Double, weight: Font.Weight = .regular) -> Font { .system(size: size, weight: weight, design: .monospaced) }
}

extension View {
    /// 고정폭 글자의 자간을 Chrome의 폭에 맞춘다.
    func monoTrack(_ size: Double) -> some View { tracking(TextMeasure.monoTracking(size)) }
    /// CSS의 줄 높이처럼 한 줄 상자의 높이를 정한다.
    func lineBox(_ h: Double) -> some View { frame(height: h) }
}

/// 전해지는 줄 하나(.cv-cx): 펜 색 그림(늘 전해지는 것은 포인트 색으로 채움), 글, 주소, 없을 때의 말.
struct CtxRowView: View {
    let row: CtxRowBox

    var body: some View {
        HStack(spacing: 5) {
            SVGIcon(d: WinIcon.d(row.line.icon), filled: false)
                .frame(width: 13, height: 13)
                .foregroundStyle(row.line.off ? Tok.dim : row.line.fixed ? Tok.accentText : Tok.pen)
                .frame(width: 22, height: 22)
            Text(row.text).font(.system(size: 12.5)).foregroundStyle(row.line.off ? Tok.dim : Tok.fg).strikethrough(row.line.off)
                .lineLimit(1).truncationMode(.tail).frame(width: row.ct, alignment: .leading)
            if row.ca > 0 {
                Text(row.line.addr).font(.mono(11.5)).monoTrack(11.5).foregroundStyle(Tok.sub)
                    .lineLimit(1).truncationMode(.tail)
                    .padding(.horizontal, 5).frame(width: row.ca, height: 20.4, alignment: .leading)
                    .background(Tok.chip, in: RoundedRectangle(cornerRadius: 5))
                    .opacity(row.line.off ? 0.5 : 1)
            }
            if row.cn > 0 { Text(row.line.none).font(.system(size: 11.5)).foregroundStyle(Tok.dim).fixedSize().opacity(row.line.off ? 0.5 : 1) }
        }
        .frame(width: row.width, height: 26, alignment: .leading)
    }
}

/// 「다음 요청에 함께 전해짐」(.scroll .cv-ctx): 받침 바로 위, 레일 선이 지나간다.
struct PendingNode: View {
    let rows: [CtxRowBox]

    var body: some View {
        let h = ChatLayout.pendingHeight(rows.count)
        ZStack(alignment: .topLeading) {
            Rectangle().fill(Tok.railLine).frame(width: 1.5, height: h).offset(x: ChatMetrics.rail / 2 - 0.75)
            VStack(alignment: .leading, spacing: 0) {
                Text("다음 요청에 함께 전해짐").font(.system(size: 11.5)).foregroundStyle(Tok.muted)
                    .lineBox(18.4).padding(.leading, 3).padding(.top, 4).padding(.bottom, 3)
                VStack(alignment: .leading, spacing: 1) { ForEach(rows, id: \.self) { CtxRowView(row: $0) } }
            }
            .padding(.top, 4).padding(.leading, ChatMetrics.rail)
        }
        .frame(height: h, alignment: .topLeading)
    }
}

/// 마크가 거기 있었다는 작은 육각형(.pn-hx): 손 색 테두리, 찬 것은 손 색으로 채움.
struct HandHex: View {
    var fill = true
    var body: some View {
        Canvas { ctx, size in
            let sx = size.width / 16, sy = size.height / 18
            var p = Path()
            p.addLines([(8, 1.5), (14.5, 5.25), (14.5, 12.75), (8, 16.5), (1.5, 12.75), (1.5, 5.25)].map { CGPoint(x: $0.0 * sx, y: $0.1 * sy) })
            p.closeSubpath()
            ctx.fill(p, with: .style(fill ? Tok.hand : Tok.handSoft))
            ctx.stroke(p, with: .style(Tok.hand), style: StrokeStyle(lineWidth: 2 * sx, lineJoin: .round))
        }
    }
}

/// 짚음 꼬리표(.pn-pick): 펜 색 바탕, 판 색 글자.
struct PickTag: View {
    var body: some View {
        HStack(spacing: 5) {
            SVGIcon(d: WinIcon.d("aim")).frame(width: 12, height: 12)
            Text("짚음").font(.system(size: 12, weight: .semibold))
        }
        .foregroundStyle(Tok.panel)
        .padding(.leading, 6).padding(.trailing, 8).frame(height: 22)
        .background(Tok.pen, in: RoundedRectangle(cornerRadius: 7))
        .fixedSize()
    }
}

/// 오른쪽 칸의 도구 줄(.pbar): 높이 44, 안쪽 12, 사이 6, 아래 선.
struct PaneBar<Content: View>: View {
    @ViewBuilder let content: Content
    var body: some View {
        HStack(spacing: 6) { content }
            .padding(.horizontal, 12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .frame(height: 44)
            .overlay(alignment: .bottom) { Rectangle().fill(Tok.line).frame(height: 1) }
    }
}

/// 도구 줄의 단추(.pb): 28, 그림 15. off는 옅게, on은 포인트 색 바탕.
struct PaneButton: View {
    let icon: String
    var off = false
    var on = false
    @Environment(\.colorScheme) private var scheme
    var body: some View {
        SVGIcon(d: WinIcon.d(icon)).frame(width: 15, height: 15)
            .foregroundStyle(off ? Tok.chipLine : on ? Tok.accentText : Tok.muted)
            .frame(width: 28, height: 28)
            .background(on ? Tok.accent.color(scheme).opacity(0.18) : .clear, in: RoundedRectangle(cornerRadius: 8))
    }
}

/// 도구 줄의 말(.note)
struct PaneNote: View {
    let text: String
    var body: some View { Text(text).font(.system(size: 12.5)).foregroundStyle(Tok.muted).lineLimit(1).fixedSize() }
}

/// 테두리 단추(.chipb): 높이 28, 안쪽 10. pri는 주 단추 색.
struct ChipButton: View {
    let text: String
    var icon = ""
    var pri = false
    var body: some View {
        HStack(spacing: 6) {
            if !icon.isEmpty { SVGIcon(d: WinIcon.d(icon)).frame(width: 13, height: 13).foregroundStyle(Tok.muted) }
            Text(text).font(.system(size: 12.5, weight: pri ? .medium : .regular)).foregroundStyle(pri ? Tok.goFg : Tok.fg)
        }
        .padding(.horizontal, 10).frame(height: 28)
        .background(pri ? Tok.go : ThemeColor(light: .clear, dark: .clear), in: RoundedRectangle(cornerRadius: 9))
        .overlay(RoundedRectangle(cornerRadius: 9).strokeBorder(Tok.chipLine, lineWidth: pri ? 0 : 1))
        .fixedSize()
    }
}

/// 파일 칸·터미널 칸의 작은 탭(.ftab)
struct FileTab<Lead: View>: View {
    let text: String
    var on = false
    @ViewBuilder let lead: Lead
    var body: some View {
        HStack(spacing: 7) {
            lead
            Text(text).font(.mono(12.5)).monoTrack(12.5)
        }
        .foregroundStyle(on ? Tok.fg : Tok.muted)
        .padding(.horizontal, 10).frame(height: 28)
        .background(on ? Tok.chip : ThemeColor(light: .clear, dark: .clear), in: RoundedRectangle(cornerRadius: 8))
        .fixedSize()
    }
}

/// 코드의 글자에 옅은 색을 입힌다: 예약어(포인트 글자 색), 문자열(초록), 주석(옅은 회색). 시안의 `paint`.
enum Paint {
    static func code(_ text: String) -> AttributedString {
        var out = AttributedString(text)
        let ns = text as NSString
        let re = try! NSRegularExpression(pattern: #"(#.*$|//.*$)|("[^"]*"|'[^']*')|\b(export|function|return|def|if|not|import|from|const|await)\b"#)
        for m in re.matches(in: text, range: NSRange(location: 0, length: ns.length)) {
            guard let r = Range(m.range, in: text), let ar = Range(r, in: out) else { continue }
            out[ar].foregroundColor = m.range(at: 1).location != NSNotFound ? Tok.dim.color(scheme) : m.range(at: 2).location != NSNotFound ? Tok.plus.color(scheme) : Tok.accentText.color(scheme)
        }
        return out
    }
    nonisolated(unsafe) static var scheme: ColorScheme = .light
}

/// 칠한 코드 한 줄: 화면의 테마로 색을 고른다.
struct CodeText: View {
    let text: String
    var size = 12.5
    @Environment(\.colorScheme) private var scheme
    var body: some View {
        Paint.scheme = scheme
        return Text(Paint.code(text)).font(.mono(size)).monoTrack(size).lineLimit(1).fixedSize()
    }
}

// MARK: 오른쪽 칸

/// 오른쪽 칸: 고른 탭의 내용. 작업대(bench)는 6단계의 캔버스다.
struct RightPane: View {
    let model: ZoomModel
    let metrics: WindowMetrics
    let now: Date

    var body: some View {
        Group {
            switch model.rightTab {
            case "term" where model.live != nil:
                if let live = model.live { LiveTermPane(data: live.terminal, onPick: { model.pick($0, content: $1) }) }
            case "chat" where model.live != nil:
                if let live = model.live { LiveSideChatPane(data: live.side) }
            case "browser" where model.live != nil:
                if let live = model.live { LiveBrowserPane(data: live.browser, onPick: { model.pick($0, content: $1) }) }
            case _ where model.isLive && model.rightTab == "pick":
                // 아직 데몬에 붙지 않은 탭: 예시 내용을 보이지 않고 빈 칸으로 둔다
                Color.clear
            case "pick": PickPane()
            case "browser": BrowserPane()
            case "files":
                if let live = model.live { LiveFilesPane(data: live.panes, narrow: metrics.narrow, onPick: { model.pick($0, content: $1) }) } else { FilesPane(narrow: metrics.narrow) }
            case "changes":
                if let live = model.live { LiveChangesPane(data: live.panes, narrow: metrics.narrow, branch: model.branchName, onPick: { model.pick($0, content: $1) }) } else { ChangesPane(narrow: metrics.narrow) }
            case "term": TermPane()
            case "chat": SideChatPane()
            default: BenchPane(model: model, metrics: metrics, now: now)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(Tok.panel)
        .clipped()
        .overlay(alignment: .leading) { Rectangle().fill(Tok.line).frame(width: 1) }
        // 탭의 내용은 그림이라 눌리지 않는다(시안도 inert). 작업대는 손으로 다룬다
        .allowsHitTesting(model.rightTab == "bench" || (model.isLive && ["files", "changes", "term", "chat", "browser"].contains(model.rightTab)))
    }
}

/// 새 탭: 열 수 있는 것의 목록, 최근에 본 것, 준비 중인 것.
struct PickPane: View {
    static let open: [(String, String, String, String)] = [
        ("bench", "작업대", "마크가 올린 것을 함께 보고 표시를 남긴다", "⌘1"), ("web", "브라우저", "주소를 열고, 요소를 짚어 마크에게 가리킨다", "⌘2"),
        ("tree", "파일", "프로젝트의 파일을 찾아 연다", "⌘P"), ("diff", "변경", "바뀐 줄을 보고 커밋하거나 PR을 만든다", "⌘3"),
        ("term", "터미널", "작업 폴더에서 명령을 실행한다", "⌃`"), ("chat", "사이드 채팅", "본 작업을 멈추지 않고 곁에서 묻는다", "⌘4"),
    ]

    var body: some View {
        GeometryReader { g in
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 10) {
                    SVGIcon(d: WinIcon.d("find")).frame(width: 15, height: 15).foregroundStyle(Tok.muted)
                    Text("열 것을 찾거나 주소를 입력").font(.system(size: 14.5)).foregroundStyle(Tok.dim)
                }
                .padding(.horizontal, 14).frame(maxWidth: .infinity, alignment: .leading).frame(height: 40)
                .background(Tok.chip, in: RoundedRectangle(cornerRadius: 11))
                .padding(.bottom, 14)
                ForEach(Array(Self.open.enumerated()), id: \.offset) { i, o in row(o.0, o.1, o.2, o.3, on: i == 0) }
                label("최근에 본 것")
                ForEach([("web", "localhost:3000"), ("code", "server/summary.py"), ("code", "web/hero.tsx")], id: \.1) { row($0.0, $0.1, "", "", rec: true) }
                label("준비 중")
                row("map", "코드베이스", "코드의 구조를 그림으로 본다", "", soon: true)
                row("pulse", "작업 현황", "여러 티켓의 진행을 한눈에 본다", "", soon: true)
            }
            .frame(width: min(460, g.size.width - 48))
            .frame(maxWidth: .infinity)
            .padding(.top, 56)
        }
    }

    private func label(_ text: String) -> some View {
        Text(text).font(.system(size: 12)).foregroundStyle(Tok.muted).lineBox(19.2)
            .padding(.horizontal, 12).padding(.top, 14).padding(.bottom, 4)
    }

    private func row(_ icon: String, _ name: String, _ desc: String, _ key: String, on: Bool = false, rec: Bool = false, soon: Bool = false) -> some View {
        HStack(spacing: 12) {
            SVGIcon(d: WinIcon.d(icon)).frame(width: 17, height: 17).foregroundStyle(soon ? Tok.dim : Tok.sub).frame(width: 20)
            VStack(alignment: .leading, spacing: 0) {
                Text(name).font(rec ? .mono(13, weight: .medium) : .system(size: 14.5, weight: .medium)).foregroundStyle(soon ? Tok.dim : Tok.fg)
                if !desc.isEmpty { Text(desc).font(.system(size: 12.5)).foregroundStyle(Tok.muted).lineLimit(1) }
            }
            Spacer(minLength: 0)
            Text(key).font(.mono(11.5)).foregroundStyle(Tok.dim)
        }
        .padding(.horizontal, 12).frame(height: 46)
        .background(on ? Tok.chip : ThemeColor(light: .clear, dark: .clear), in: RoundedRectangle(cornerRadius: 10))
    }
}

/// 사용자의 앱 화면(예시, .web): 위에 길잡이, 가운데 제목·설명·입력 상자·단추.
/// 브라우저 칸에서는 마크가 살핀 요소(제목, 단추)에 손 색 점선과 작은 육각형이, 사람이 짚은 입력 상자에 펜 표시가 붙는다.
struct WebPage: View {
    let label: String
    var marks = false
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 18) {
                Text("요약기").font(.system(size: 15, weight: .bold)).foregroundStyle(Tok.fg).padding(.trailing, 8)
                Text("기록"); Text("설정")
            }
            .font(.system(size: 13.5)).foregroundStyle(Tok.muted)
            .padding(.horizontal, 28).frame(maxWidth: .infinity, alignment: .leading).frame(height: 48)
            .overlay(alignment: .bottom) { Rectangle().fill(Tok.line).frame(height: 1) }
            GeometryReader { g in
                VStack(alignment: .leading, spacing: 14) {
                    Text("긴 글을 세 줄로").font(.system(size: 34, weight: .semibold)).tracking(-0.68).foregroundStyle(Tok.fg)
                        .lineBox(40.8).fixedSize().modifier(Seen(on: marks))
                    Text("글을 붙여 넣으면 핵심만 남깁니다.").font(.system(size: 15.5)).foregroundStyle(Tok.sub).lineBox(24.8)
                    Text("여기에 글을 붙여 넣으세요").font(.system(size: 14)).foregroundStyle(Tok.dim)
                        .lineBox(22.4).padding(.top, 12).padding(.leading, 14)
                        .frame(maxWidth: .infinity, alignment: .topLeading).frame(height: 120, alignment: .topLeading)
                        .background(Tok.card, in: RoundedRectangle(cornerRadius: 12))
                        .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(Tok.line, lineWidth: 1))
                        .background(marks ? RoundedRectangle(cornerRadius: 19).fill(Tok.penSoft).padding(-7) : nil)
                        .overlay(marks ? RoundedRectangle(cornerRadius: 15).strokeBorder(Tok.pen, lineWidth: 2).padding(-5) : nil)
                        .overlay(alignment: .topTrailing) { if marks { PickTag().offset(x: -10, y: -13) } }
                    Text(label).font(.system(size: 14.5, weight: .medium)).foregroundStyle(Tok.goFg)
                        .padding(.horizontal, 18).frame(height: 38)
                        .background(Tok.go, in: RoundedRectangle(cornerRadius: 10))
                        .modifier(Seen(on: marks))
                }
                .padding(.top, g.size.width * 0.09).padding(.horizontal, g.size.width * 0.12)
            }
        }
        .background(Tok.panel)
    }
}

/// 마크가 살핀 요소(.pn-seen): 손 색 점선(바깥 6), 오른쪽 바깥에 찬 육각형.
struct Seen: ViewModifier {
    let on: Bool
    func body(content: Content) -> some View {
        content
            .overlay { if on { RoundedRectangle(cornerRadius: 12).strokeBorder(Tok.hand, style: StrokeStyle(lineWidth: 1.5, dash: [3, 3])).padding(-7.5) } }
            .overlay(alignment: .trailing) { if on { HandHex().frame(width: 14, height: 16).offset(x: 26) } }
    }
}

/// 브라우저: 앞뒤·새로 고침, 주소, 가리키기(켜짐), 고정.
struct BrowserPane: View {
    var body: some View {
        VStack(spacing: 0) {
            PaneBar {
                PaneButton(icon: "left"); PaneButton(icon: "right", off: true); PaneButton(icon: "reload")
                HStack(spacing: 8) {
                    Text("localhost:3000").font(.mono(12.5)).monoTrack(12.5).foregroundStyle(Tok.sub)
                    Spacer(minLength: 0)
                    Text("1280 × 800").font(.system(size: 12)).foregroundStyle(Tok.muted).fixedSize()
                }
                .padding(.horizontal, 12).frame(maxWidth: .infinity).frame(height: 30)
                .background(Tok.chip, in: RoundedRectangle(cornerRadius: 9))
                PaneButton(icon: "aim", on: true); PaneButton(icon: "pin")
            }
            WebPage(label: "요약 만들기", marks: true)
        }
    }
}

/// 파일: 왼쪽 나무(마크가 읽은 파일은 빈 점, 고친 파일은 찬 점), 오른쪽 편집기(읽은 범위의 띠, 고친 줄, 짚은 줄).
struct FilesPane: View {
    let narrow: Bool
    static let tree: [(dir: Bool, depth: Int, name: String, mark: String, on: Bool)] = [
        (true, 0, "server", "", false), (false, 1, "summary.py", "ed", false), (false, 1, "models.py", "rd", false), (false, 1, "client.py", "", false),
        (true, 0, "web", "", false), (false, 1, "hero.tsx", "ed", true), (false, 1, "page.tsx", "", false),
        (true, 0, "tests", "", false), (false, 1, "test_summary.py", "ed", false), (false, 0, "README.md", "", false), (false, 0, "pyproject.toml", "", false),
    ]
    /// web/hero.tsx(고친 뒤): 줄 번호와 글
    static let hero: [(Int, String)] = [(10, "export function Hero() {"), (11, "  return (<section>"), (12, "    <h1>긴 글을 세 줄로</h1>"), (13, "    <p>글을 붙여 넣으면 핵심만 남깁니다.</p>"), (14, "    <Button>요약 만들기</Button>"), (15, "  </section>);"), (16, "}")]
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        VStack(spacing: 0) {
            PaneBar { PaneNote(text: "summary-api"); Spacer(minLength: 0); ChipButton(text: "작업대에 올리기", icon: "bench") }
            HStack(spacing: 0) {
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(Self.tree, id: \.name) { t in
                        HStack(spacing: 7) {
                            SVGIcon(d: WinIcon.d(t.dir ? "folder" : "code")).frame(width: 13, height: 13).foregroundStyle(Tok.muted)
                            Text(t.name).font(.system(size: 13)).foregroundStyle(t.dir || t.on ? Tok.fg : Tok.sub).lineLimit(1)
                            Spacer(minLength: 0)
                            if !t.mark.isEmpty {
                                Circle().fill(t.mark == "ed" ? Tok.hand : ThemeColor(light: .clear, dark: .clear))
                                    .overlay(Circle().strokeBorder(Tok.hand, lineWidth: 1.5)).frame(width: 8, height: 8)
                            }
                        }
                        .padding(.leading, 8 + Double(t.depth) * 14).padding(.trailing, 8).frame(height: 28)
                        .background(t.on ? Tok.chip : ThemeColor(light: .clear, dark: .clear), in: RoundedRectangle(cornerRadius: 7))
                    }
                    Spacer(minLength: 0)
                }
                .padding(.vertical, 10).padding(.horizontal, 8)
                .frame(width: narrow ? 190 : 220)
                .overlay(alignment: .trailing) { Rectangle().fill(Tok.line).frame(width: 1) }

                VStack(spacing: 0) {
                    HStack(spacing: 2) {
                        FileTab(text: "hero.tsx", on: true) { SVGIcon(d: WinIcon.d("code")).frame(width: 12, height: 12) }
                        FileTab(text: "summary.py") { SVGIcon(d: WinIcon.d("code")).frame(width: 12, height: 12) }
                        Spacer(minLength: 0)
                    }
                    .padding(.horizontal, 8).frame(height: 38)
                    .overlay(alignment: .bottom) { Rectangle().fill(Tok.line).frame(height: 1) }
                    VStack(spacing: 0) {
                        ForEach(Self.hero, id: \.0) { n, text in
                            let rd = n >= 12 && n <= 15, ed = n == 14, pk = n == 12 || n == 13
                            HStack(spacing: 0) {
                                Rectangle().fill(ed ? Tok.hand.color(scheme) : rd ? Tok.hand.color(scheme).opacity(0.45) : .clear).frame(width: 5)
                                Text(String(n)).font(.mono(12.5)).monoTrack(12.5).foregroundStyle(Tok.dim)
                                    .frame(width: 30, alignment: .trailing).padding(.trailing, 14)
                                CodeText(text: text).foregroundStyle(Tok.sub)
                                Spacer(minLength: 0)
                            }
                            .frame(height: 23.75)
                            .background(pk ? Tok.penSoft.color(scheme) : ed ? Tok.plus.color(scheme).opacity(0.10) : .clear)
                            .overlay(alignment: .trailing) { if pk { Rectangle().fill(Tok.pen).frame(width: 3) } }
                            .overlay(alignment: .trailing) { if n == 12 { PickTag().padding(.trailing, 16) } }
                        }
                        Spacer(minLength: 0)
                    }
                    .padding(.vertical, 10)
                }
            }
        }
    }
}

/// 바뀐 줄(.dl): 줄 번호 두 칸(전, 후), 표시 한 칸, 글. 낱말 단위로 바뀐 부분을 한 번 더 칠한다.
struct DiffBox: View {
    /// [표시(@, 공백, +, -), 전 번호, 후 번호, 글, 바뀐 부분]
    static let hero: [(String, String, String, String, String)] = [
        ("@", "", "", "@@ export function Hero()", ""), (" ", "12", "12", "    <h1>긴 글을 세 줄로</h1>", ""), (" ", "13", "13", "    <p>글을 붙여 넣으면 핵심만 남깁니다.</p>", ""),
        ("-", "14", "", "    <Button>요약</Button>", "요약"), ("+", "", "14", "    <Button>요약 만들기</Button>", "요약 만들기"), (" ", "15", "15", "  </section>);", ""), (" ", "16", "16", "}", ""),
    ]
    let lines: [(String, String, String, String, String)]
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        VStack(spacing: 0) {
            ForEach(Array(lines.enumerated()), id: \.offset) { _, l in
                if l.0 == "@" {
                    Text(l.3).font(.mono(12)).monoTrack(12).foregroundStyle(Tok.muted)
                        .padding(.horizontal, 16).frame(maxWidth: .infinity, alignment: .leading).frame(height: 33.2)
                        .background(Tok.inset)
                        .overlay(alignment: .top) { Rectangle().fill(Tok.chipLine).frame(height: 1) }
                        .overlay(alignment: .bottom) { Rectangle().fill(Tok.chipLine).frame(height: 1) }
                } else {
                    let add = l.0 == "+", del = l.0 == "-"
                    HStack(spacing: 0) {
                        Text(l.1).frame(width: 33.8 - 11.7, alignment: .trailing).padding(.trailing, 11.7).foregroundStyle(Tok.dim)
                        Text(l.2).frame(width: 33.8 - 11.7, alignment: .trailing).padding(.trailing, 11.7).foregroundStyle(Tok.dim)
                        Text(add ? "+" : del ? "−" : "").frame(width: 18.2).foregroundStyle(add ? Tok.plus : del ? Tok.minus : Tok.muted)
                        Text(body(l, add: add, del: del)).foregroundStyle(add ? Tok.fg : Tok.sub).lineLimit(1).fixedSize()
                        Spacer(minLength: 0)
                    }
                    .font(.mono(13)).monoTrack(13)
                    .frame(height: 23.4)
                    .background(add ? Tok.plus.color(scheme).opacity(0.11) : del ? Tok.minus.color(scheme).opacity(0.09) : .clear)
                }
            }
        }
        .padding(.vertical, 10)
    }

    private func body(_ l: (String, String, String, String, String), add: Bool, del: Bool) -> AttributedString {
        Paint.scheme = scheme
        var out = Paint.code(l.3)
        if !l.4.isEmpty, let r = out.range(of: l.4) {
            out[r].backgroundColor = (del ? Tok.minus : Tok.plus).color(scheme).opacity(del ? 0.22 : 0.26)
        }
        return out
    }
}

/// 변경: 바뀐 파일의 목록(마크가 고친 파일에 찬 점), 고른 파일의 바뀐 덩어리(짚음), 아래에 커밋.
struct ChangesPane: View {
    let narrow: Bool
    static let files: [(String, String, Int, Int, Bool)] = [("server/", "summary.py", 4, 2, false), ("tests/", "test_summary.py", 12, 0, false), ("web/", "hero.tsx", 1, 1, true)]
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        VStack(spacing: 0) {
            PaneBar { PaneNote(text: "main과 비교 · 파일 3개 · +17 −3"); Spacer(minLength: 0); ChipButton(text: "fix/empty-summary", icon: "branch") }
            HStack(spacing: 0) {
                VStack(alignment: .leading, spacing: 0) {
                    Text("바뀐 파일").font(.system(size: 12, weight: .medium)).foregroundStyle(Tok.muted).lineBox(19.2)
                        .padding(.horizontal, 8).padding(.bottom, 6)
                    ForEach(Self.files, id: \.1) { f in
                        VStack(alignment: .leading, spacing: 2) {
                            HStack(spacing: 10) {
                                HStack(spacing: 0) {
                                    Circle().fill(Tok.hand).frame(width: 7, height: 7).padding(.trailing, 7)
                                    Text(f.0).foregroundStyle(Tok.muted)
                                    Text(f.1)
                                }
                                .font(.mono(12.5)).monoTrack(12.5).lineLimit(1)
                                Spacer(minLength: 0)
                                HStack(spacing: 0) {
                                    Text("+\(f.2)").foregroundStyle(Tok.plus)
                                    if f.3 > 0 { Text(" "); Text("−\(f.3)").foregroundStyle(Tok.minus) }
                                }
                                .font(.mono(12, weight: .medium)).monoTrack(12)
                            }
                            .frame(height: 20)
                            HStack(spacing: 2) {
                                let t = Double(f.2 + f.3)
                                Capsule().fill(Tok.plus).frame(width: Double(f.2) / t * 56, height: 3)
                                Capsule().fill(Tok.minus).frame(width: Double(f.3) / t * 56, height: 3)
                            }
                            .padding(.top, 3)
                        }
                        .foregroundStyle(f.4 ? Tok.fg : Tok.sub)
                        .padding(.vertical, 7).padding(.horizontal, 8)
                        .background(f.4 ? Tok.chip : ThemeColor(light: .clear, dark: .clear), in: RoundedRectangle(cornerRadius: 8))
                    }
                    Spacer(minLength: 0)
                }
                .padding(.vertical, 10).padding(.horizontal, 8)
                .frame(width: narrow ? 200 : 250)
                .overlay(alignment: .trailing) { Rectangle().fill(Tok.line).frame(width: 1) }

                VStack(spacing: 0) {
                    VStack(spacing: 0) {
                        HStack(spacing: 6) {
                            Text("web/hero.tsx").font(.mono(12, weight: .semibold)).monoTrack(12).foregroundStyle(Tok.fg)
                            Spacer(minLength: 0)
                            PickTag()
                            act("aim", "짚기"); act("reload", "되돌리기")
                        }
                        .padding(.leading, 12).padding(.trailing, 6).frame(height: 36)
                        .background(Tok.panelTop)
                        .overlay(alignment: .bottom) { Rectangle().fill(Tok.chipLine).frame(height: 1) }
                        DiffBox(lines: DiffBox.hero)
                    }
                    .background(Tok.panel)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                    .overlay(RoundedRectangle(cornerRadius: 10).strokeBorder(Tok.pen, lineWidth: 1))
                    .background(RoundedRectangle(cornerRadius: 13).fill(Tok.penSoft).padding(-4))
                    .padding(.horizontal, 14).padding(.top, 14)
                    Spacer(minLength: 0)
                }
            }
            HStack(spacing: 8) {
                Text("빈 본문과 공백만 있는 본문은 요약을 건너뜀").font(.system(size: 13.5)).foregroundStyle(Tok.fg).lineLimit(1)
                    .padding(.horizontal, 12).frame(maxWidth: .infinity, alignment: .leading).frame(height: 32)
                    .background(Tok.card, in: RoundedRectangle(cornerRadius: 9))
                    .overlay(RoundedRectangle(cornerRadius: 9).strokeBorder(Tok.chipLine, lineWidth: 1))
                ChipButton(text: "PR 만들기"); ChipButton(text: "커밋", pri: true)
            }
            .padding(.vertical, 10).padding(.horizontal, 12)
            .background(Tok.panelTop)
            .overlay(alignment: .top) { Rectangle().fill(Tok.line).frame(height: 1) }
        }
    }

    private func act(_ icon: String, _ text: String) -> some View {
        HStack(spacing: 5) {
            SVGIcon(d: WinIcon.d(icon)).frame(width: 12, height: 12)
            Text(text).font(.system(size: 12))
        }
        .foregroundStyle(Tok.muted).padding(.horizontal, 8).frame(height: 24).fixedSize()
    }
}

/// 터미널: 마크가 실행한 명령은 프롬프트 자리에 작은 육각형, 사람이 실행한 명령은 프롬프트 그대로, 짚은 출력 줄은 펜 표시.
struct TermPane: View {
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        VStack(spacing: 0) {
            PaneBar {
                FileTab(text: "zsh", on: true) { SVGIcon(d: WinIcon.d("term")).frame(width: 12, height: 12) }
                FileTab(text: "dev 서버") { Circle().fill(Tok.plus).frame(width: 7, height: 7) }
                PaneButton(icon: "plus")
                Spacer(minLength: 0)
                PaneNote(text: "summary-api")
            }
            VStack(alignment: .leading, spacing: 0) {
                mine("pytest tests/test_summary.py"); line("14 passed in 0.41s", Tok.plus); line("")
                mine("pytest tests/test_summary.py"); line("16 passed in 0.44s", Tok.plus); line("")
                you("npm run lint"); line("web/hero.tsx", Tok.sub)
                line("  14:5  warning  <Button>에 type 속성이 없습니다", Tok.sand)
                    .padding(.horizontal, 16).frame(maxWidth: .infinity, alignment: .leading)
                    .background(Tok.penSoft).overlay(alignment: .leading) { Rectangle().fill(Tok.pen).frame(width: 3) }
                    .overlay(alignment: .trailing) { PickTag().padding(.trailing, 14) }
                    .padding(.horizontal, -16)
                line("1 problem (0 errors, 1 warning)", Tok.sub); line("")
                HStack(spacing: 0) {
                    Text("summary-api ❯ ").foregroundStyle(Tok.accentText)
                    Rectangle().fill(Tok.fg.color(scheme).opacity(0.65)).frame(width: 7.15, height: 14.3)
                }
                .font(.mono(13)).monoTrack(13).frame(height: 22.75)
                Spacer(minLength: 0)
            }
            .padding(.vertical, 14).padding(.horizontal, 16)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .background(Tok.inset)
        }
    }

    private func line(_ text: String, _ color: ThemeColor = Tok.sub) -> some View {
        Text(text.isEmpty ? " " : text).font(.mono(13)).monoTrack(13).foregroundStyle(color).lineLimit(1).fixedSize().frame(height: 22.75)
    }
    private func mine(_ cmd: String) -> some View {
        HStack(spacing: 9) { HandHex().frame(width: 12, height: 13.5); Text(cmd).foregroundStyle(Tok.fg) }
            .font(.mono(13)).monoTrack(13).frame(height: 22.75)
    }
    private func you(_ cmd: String) -> some View {
        HStack(spacing: 0) { Text("summary-api ❯ ").foregroundStyle(Tok.accentText); Text(cmd).foregroundStyle(Tok.fg) }
            .font(.mono(13)).monoTrack(13).frame(height: 22.75)
    }
}

/// 사이드 채팅: 본 작업을 멈추지 않고 곁에서 묻고 시킨다. 곁의 마크가 답하고 고치기도 한다.
struct SideChatPane: View {
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        VStack(spacing: 0) {
            PaneBar {
                HStack(spacing: 8) {
                    CreatureView(mood: .awake, seed: 3).frame(width: 20, height: 20)
                    Text("곁의 마크").font(.system(size: 13, weight: .semibold)).foregroundStyle(Tok.fg)
                }
                .fixedSize()
                PaneNote(text: "본 작업은 계속")
                Spacer(minLength: 0)
                ChipButton(text: "Sonnet 5.5")
            }
            GeometryReader { g in
                VStack(alignment: .leading, spacing: 14) {
                    Spacer(minLength: 0)
                    user("strip()은 탭이랑 줄바꿈도 지워?", width: g.size.width)
                    answer([("네. 인자 없이 부르면 앞뒤의 공백, 탭, 줄바꿈을 모두 지웁니다. 그래서 ", false), (#""\t\n".strip()"#, true), ("은 빈 문자열이 되고, 지금 고친 조건에 걸립니다.", false)], width: g.size.width)
                        .background(RoundedRectangle(cornerRadius: 16).fill(Tok.penSoft).padding(-16))
                        .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(Tok.pen, lineWidth: 2).padding(-8))
                        .overlay(alignment: .topTrailing) { PickTag().offset(x: 4, y: -19) }
                    user("가운데 있는 공백은?", width: g.size.width)
                    VStack(alignment: .leading, spacing: 6) {
                        answer([("가운데 공백은 그대로 둡니다. 앞과 뒤만 지웁니다.", false)], width: g.size.width)
                        HStack(spacing: 5) {
                            SVGIcon(d: WinIcon.d("aim")).frame(width: 12, height: 12)
                            Text("본 작업에 전하기").font(.system(size: 12))
                        }
                        .foregroundStyle(Tok.muted).lineBox(19.2)
                    }
                    user("아까 lint 경고도 고쳐 줘.", width: g.size.width)
                    HStack(spacing: 8) {
                        HStack(spacing: 5) {
                            SVGIcon(d: WinIcon.d("edit")).frame(width: 13, height: 13)
                            Text("수정").font(.system(size: 12.5, weight: .semibold))
                        }
                        .foregroundStyle(Tok.kEdit)
                        Text("web/hero.tsx").font(.mono(12)).monoTrack(12).foregroundStyle(Tok.fg)
                            .padding(.horizontal, 7).padding(.vertical, 2).background(Tok.chip, in: RoundedRectangle(cornerRadius: 6))
                        HStack(spacing: 0) { Text("+1").foregroundStyle(Tok.plus); Text(" "); Text("−1").foregroundStyle(Tok.minus) }
                            .font(.mono(12)).monoTrack(12)
                        Spacer(minLength: 0)
                    }
                    .padding(.horizontal, 12).frame(width: (g.size.width - 40) * 0.92, height: 36)
                    .background(Tok.card, in: RoundedRectangle(cornerRadius: 10))
                    .overlay(RoundedRectangle(cornerRadius: 10).strokeBorder(Tok.chipLine, lineWidth: 1))
                    answer([("14번째 줄의 단추에 ", false), (#"type="button""#, true), ("을 넣었습니다. 본 작업에도 전해집니다.", false)], width: g.size.width)
                }
                .padding(.vertical, 18).padding(.horizontal, 20)
                .frame(width: g.size.width, height: g.size.height, alignment: .bottomLeading)
            }
            HStack(spacing: 8) {
                Text("곁에서 물어보기").font(.system(size: 14.5)).foregroundStyle(Tok.dim)
                Spacer(minLength: 0)
                PaneButton(icon: "send")
            }
            .padding(.leading, 14).padding(.trailing, 8).padding(.vertical, 8)
            .background(Tok.card, in: RoundedRectangle(cornerRadius: 14))
            .overlay(RoundedRectangle(cornerRadius: 14).strokeBorder(Tok.chipLine, lineWidth: 1))
            .padding(.horizontal, 16).padding(.bottom, 16)
        }
    }

    private func user(_ text: String, width: Double) -> some View {
        HStack {
            Spacer(minLength: 0)
            Text(text).font(.system(size: 14.5)).foregroundStyle(Tok.fg).lineSpacing(14.5 * 0.6 - 4)
                .padding(.horizontal, 14).padding(.vertical, 9)
                .background(Tok.bubble, in: UnevenRoundedRectangle(topLeadingRadius: 16, bottomLeadingRadius: 16, bottomTrailingRadius: 5, topTrailingRadius: 16))
                .overlay(UnevenRoundedRectangle(topLeadingRadius: 16, bottomLeadingRadius: 16, bottomTrailingRadius: 5, topTrailingRadius: 16).strokeBorder(Tok.bubbleLine, lineWidth: 1))
                .frame(maxWidth: (width - 40) * 0.8, alignment: .trailing)
        }
    }

    private func answer(_ parts: [(String, Bool)], width: Double) -> some View {
        var a = AttributedString()
        for (text, code) in parts {
            var piece = AttributedString(code ? " \(text) " : text)
            if code {
                piece.font = .mono(13)
                piece.backgroundColor = Tok.chip.color(scheme)
            }
            a += piece
        }
        return Text(a).font(.system(size: 14.5)).foregroundStyle(Tok.fg).lineSpacing(14.5 * 0.6 - 4)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: (width - 40) * 0.92, alignment: .leading)
    }
}
