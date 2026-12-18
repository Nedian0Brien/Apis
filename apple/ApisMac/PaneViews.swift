import SwiftUI

// 오른쪽 칸의 탭. 기준: design `src/panes.js`, `src/panes.css`, `src/build_layout.py`(.pane, .pbar, .web, .dl, 새 탭).
// 모두 작업대의 다른 창이다. 마크의 흔적은 마크의 손 색(--hand), 사람이 짚은 것은 펜 색(--pen)으로 남는다.
// 탭의 내용은 Live*Pane(변경·파일·터미널·사이드 채팅·브라우저)이 그린다. 여기에는 함께 쓰는 조각이 있다.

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


/// 오른쪽 칸의 도구 줄(.pbar): 높이 44, 안쪽 12, 사이 6, 아래 선.
struct PaneBar<Content: View>: View {
    @ViewBuilder let content: Content
    /// 떼어 낸 창에서는 도구 줄이 창의 제목 줄을 겸한다: 신호등 자리를 비우고 칸 이름과 티켓 이름을 앞에 둔다
    @Environment(\.paneWindowTitle) private var title
    var body: some View {
        HStack(spacing: 6) {
            if let title {
                HStack(spacing: 6) {
                    Text(title.name).font(.system(size: 13, weight: .semibold)).foregroundStyle(Tok.fg)
                    if !title.ticket.isEmpty {
                        Text(title.ticket).font(.system(size: 12.5)).foregroundStyle(Tok.muted)
                    }
                }
                .lineLimit(1).truncationMode(.tail)
                .padding(.leading, 72).padding(.trailing, 10)
                .layoutPriority(-1)
            }
            content
        }
            .padding(.horizontal, 12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .frame(height: 44)
            .overlay(alignment: .bottom) { Rectangle().fill(Tok.line).frame(height: 1) }
    }
}

/// 떼어 낸 창의 제목(칸 이름, 티켓 이름): 칸의 도구 줄이 받아 제목 줄을 겸한다
struct PaneWindowTitle: Equatable { var name: String; var ticket: String }
private struct PaneWindowTitleKey: EnvironmentKey { static let defaultValue: PaneWindowTitle? = nil }
extension EnvironmentValues {
    var paneWindowTitle: PaneWindowTitle? {
        get { self[PaneWindowTitleKey.self] }
        set { self[PaneWindowTitleKey.self] = newValue }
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
        .overlay(RoundedRectangle(cornerRadius: 9).strokeBorder(Tok.glassLine, lineWidth: pri ? 0 : 1))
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

#if os(macOS)
/// 오른쪽 칸: 칸 나무(`RightPanes.swift`). 창 맨 위부터 그리며, 맨 위 칸의 머리줄이 제목 줄 높이다.
struct RightPane: View {
    let model: ZoomModel
    let metrics: WindowMetrics
    let now: Date
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        PaneNodeView(model: model, metrics: metrics, node: model.panes, now: now, top: true, trailing: true, leading: true)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            // 사이드바와 같은 유리. 내용을 담은 판(카드, diff 상자, 터미널)은 그 위에 불투명하게 놓인다
            .background { PaneGlass(shot: Tok.panel) }
            // 탭을 끄는 동안 놓일 자리와 끄는 탭(intent_panes-drag)
            // 터미널·브라우저(NSView)는 SwiftUI 위에 그려지므로, 표시는 그보다 뒤에 붙는 NSView(FloatingHost)에 그린다
            .overlay {
                if model.paneDrag != nil {
                    GeometryReader { geo in
                        FloatingHost(content: PaneDropOverlay(model: model, origin: geo.frame(in: .named("apisWin")).origin, width: geo.size.width).environment(\.colorScheme, scheme))
                    }
                }
            }
            .clipped()
            .task {
                // 확인용(`-shotdrag 종류>칸번호:자리`): 끄는 중인 한 장면을 세워 둔다
                guard let spec = UserDefaults.standard.string(forKey: "shotdrag") else { return }
                try? await Task.sleep(for: .seconds(1.2))
                model.shotDrag(spec)
            }
    }
}
#endif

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
