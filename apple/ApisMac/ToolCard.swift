import SwiftUI

/// 도구 카드(도구 기록 시안 `chat-tools.html`의 `toolRow`, 합의한 모습 b: 도구마다 카드 하나).
/// 머리 줄에 도구 이름, 색 꼬리표에 담은 대상, 결과, 오른쪽 끝의 통과 비율·종료 코드·시간·성공 표시가 있고,
/// 아래에 내용(출력, 바뀐 줄, 찾은 곳, 메모)이 있다. 자리는 `ChatLayout.cardBox`가 정한다.
struct ToolCard: View {
    let card: CardBox
    let width: Double
    var moreHover = false
    /// 누르면 작업대로 가는 줄에 포인터가 있다: 대상에 밑줄(.ch-tool.jump:hover .ch-t)
    var jumpHover = false
    /// 실행 중: 꼬리표 위로 빛이 지나가고 결과와 시간은 아직 없다
    var running = false
    /// 끝난 뒤 결과가 나타난 정도(0~1)
    var shown = 1.0
    var now = 0.0

    private typealias M = ChatMetrics
    private var step: ToolStep { card.step }

    var body: some View {
        let _ = Perf.body("ToolCard")
        let shape = RoundedRectangle(cornerRadius: M.cardRadius)
        ZStack(alignment: .topLeading) {
            shape.fill(Tok.card)
            ForEach(Array(card.head.enumerated()), id: \.offset) { _, item in
                let late = item.kind == .result || item.kind == .meta
                headItem(item.kind)
                    .frame(width: item.frame.width, height: item.frame.height, alignment: item.kind == .meta ? .trailing : .leading)
                    .opacity(late ? shown : 1)
                    .offset(x: 1 + item.frame.minX - (late ? 6 * (1 - shown) : 0), y: 1 + item.frame.minY)
            }
            if !card.lines.isEmpty { content.offset(x: 1, y: 1 + card.headHeight) }
            shape.strokeBorder(Tok.chipLine, lineWidth: 1)
        }
        .frame(width: width, height: card.cardHeight, alignment: .topLeading)
        .clipShape(shape)
    }

    // MARK: 머리 줄

    @ViewBuilder
    private func headItem(_ kind: HeadItem.Kind) -> some View {
        switch kind {
        case .name:
            Text(step.name).font(.system(size: 12, weight: .semibold)).foregroundStyle(step.kind.tint).fixedSize()
        case .target:
            target
        case .result:
            result
        case .meta:
            meta
        }
    }

    /// 대상의 꼬리표(`.tc`): 도구 색을 12% 깐 바탕, 앞에 작은 그림. 파일은 폴더를 흐리게 이름을 굵게, 명령은 프로그램 이름을 굵게.
    private var target: some View {
        HStack(spacing: 6) {
            ChatGlyph(name: Self.targetGlyph(step), size: 13).foregroundStyle(step.kind.tint)
            Self.targetParts(step).reduce(Text("")) { text, part in
                text + Text(part.text)
                    .font(.system(size: 13, weight: part.bold ? .semibold : .regular, design: .monospaced))
                    .foregroundStyle(part.color)
                    .underline(jumpHover)
            }
            .tracking(TextMeasure.monoTracking(13))
            .lineLimit(1)
        }
        .padding(.leading, 7)
        .padding(.trailing, 8)
        .frame(height: 13 * 1.62 + 4)
        .background(step.kind.tint.opacity(0.12), in: RoundedRectangle(cornerRadius: 6))
        .overlay { if running { Shimmer(now: now).clipShape(RoundedRectangle(cornerRadius: 6)) } }
        .fixedSize()
    }

    /// 결과(`.ts`): 고친 줄 수와 다섯 칸, 아니면 결과 글(실패하면 벽돌색).
    @ViewBuilder
    private var result: some View {
        if let added = step.added, let removed = step.removed {
            HStack(spacing: 6) {
                Text("\(Text("+\(added)").foregroundStyle(Tok.plus)) \(Text("−\(removed)").foregroundStyle(Tok.minus))")
                    .font(.system(size: 13))
                // 고친 줄 수를 다섯 칸으로 나눠 보인다(`.sq`)
                let plus = Int((5 * Double(added) / Double(max(1, added + removed))).rounded())
                HStack(spacing: 2) {
                    ForEach(0..<5, id: \.self) { k in
                        RoundedRectangle(cornerRadius: 2).fill(k < plus ? Tok.plus : Tok.minus).frame(width: 7, height: 7)
                    }
                }
                .offset(y: 1)
            }
            .fixedSize()
        } else {
            Text(step.summary).font(.system(size: 13)).foregroundStyle(step.ok ? Tok.sub : Tok.minus).fixedSize()
        }
    }

    /// 오른쪽 끝(`.tm`): 테스트의 통과와 실패 비율, 종료 코드 · 시간, 성공 표시. 사이 8.
    private var meta: some View {
        HStack(spacing: 8) {
            if let pass = step.pass, let fail = step.fail {
                let total = Double(max(1, pass + fail))
                HStack(spacing: 0) {
                    Rectangle().fill(Tok.plus).frame(width: 84 * Double(pass) / total)
                    Rectangle().fill(Tok.minus).frame(width: 84 * Double(fail) / total)
                }
                .frame(width: 84, height: 5, alignment: .leading)
                .background(Tok.line)
                .clipShape(RoundedRectangle(cornerRadius: 3))
                .accessibilityLabel("통과 \(pass), 실패 \(fail)")
            }
            let bits = Self.metaText(step)
            if !bits.isEmpty {
                Text(bits).font(.system(size: 12).monospacedDigit()).foregroundStyle(Tok.muted).fixedSize()
            }
            ChatGlyph(name: step.ok ? "ok" : "no", size: 11)
                .foregroundStyle(step.ok ? Tok.plus : Tok.minus)
                .frame(width: 15, height: 15)
                .accessibilityLabel(step.ok ? "성공" : "실패")
        }
        .frame(maxWidth: .infinity, alignment: .trailing)
    }

    // MARK: 내용

    /// 내용 블록(`.tb`): 위 테두리, 옅은 바탕, 고정폭 12.5에 줄 높이 1.65. 더한 줄과 뺀 줄은 줄 전체에 바탕을 깐다.
    private var content: some View {
        let inner = width - 2
        return VStack(alignment: .leading, spacing: 0) {
            Rectangle().fill(Tok.chipLine).frame(height: 1)
            VStack(alignment: .leading, spacing: 0) {
                ForEach(Array(card.lines.enumerated()), id: \.offset) { _, line in
                    codeLine(line.index, rows: line.rows, width: inner)
                }
                if let more = card.more {
                    Text(more)
                        .font(.system(size: 12))
                        .foregroundStyle(Tok.accentText)
                        .frame(height: 12 * 1.65)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 3)
                        .background(Tok.hover.opacity(moreHover ? 1 : 0), in: RoundedRectangle(cornerRadius: 6))
                        .padding(.top, 2)
                        .offset(y: -0.8)
                }
            }
            .padding(.vertical, M.blockPad)
            .frame(width: inner, alignment: .leading)
            .background(Tok.inset)
        }
        .frame(width: inner, alignment: .leading)
    }

    @ViewBuilder
    private func codeLine(_ index: Int, rows: Int, width: Double) -> some View {
        let h = Double(rows) * M.codeBox
        if let note = step.note, step.out == nil, step.diff == nil, step.hits == nil {
            Text(note)
                .font(.system(size: M.codeSize))
                .foregroundStyle(Tok.muted)
                .frame(height: h)
                .padding(.horizontal, 12)
                .frame(width: width, alignment: .leading)
        } else if let hits = step.hits {
            let hit = hits[index]
            mono(
                Text("\(hit.path):\(hit.line)").foregroundStyle(Tok.muted)
                    + Text(Self.leading(hit.before)).foregroundStyle(Tok.sub)
                    + Text(hit.match).foregroundStyle(Tok.sub)
                    + Text(hit.after).foregroundStyle(Tok.sub),
                rows: rows, width: width
            )
            .overlay(alignment: .topLeading) { mark(hit, width: width) }
        } else {
            let line = (step.out ?? step.diff ?? [])[index]
            let color: ThemeColor = switch line.kind {
            case "a", "d": Tok.fg
            case "h": Tok.muted
            case "e": Tok.minus
            default: Tok.sub
            }
            mono(Text(line.text.isEmpty ? " " : line.text).foregroundStyle(color), rows: rows, width: width)
                .background(line.kind == "a" ? Tok.addBg : line.kind == "d" ? Tok.delBg : ThemeColor(light: .clear, dark: .clear))
        }
    }

    /// 고정폭 한 줄(`.ln`): 좌우 12, 줄이 넘치면 그 너비에서 꺾인다(pre-wrap).
    private func mono(_ text: Text, rows: Int, width: Double) -> some View {
        text
            .font(.system(size: M.codeSize, design: .monospaced))
            .tracking(TextMeasure.monoTracking(M.codeSize))
            .lineHeight(.exact(points: M.codeBox))
            .fixedSize(horizontal: false, vertical: true)
            .offset(y: 1.4)
            // 그리는 폭을 잰 폭보다 3 넓힌다: SwiftUI의 고정폭 글(한글 섞임)이 CoreText로 잰 것보다 조금 일찍 꺾여 아래 줄과 겹치던 것을 막는다
            .frame(width: width - 21, height: Double(rows) * M.codeBox, alignment: .topLeading)
            .padding(.leading, 12).padding(.trailing, 9)
    }

    /// 찾은 말의 바탕(`.ln mark`): 앞부분의 너비만큼 비켜 놓는다.
    private func mark(_ hit: SearchHit, width: Double) -> some View {
        let before = "\(hit.path):\(hit.line)" + Self.leading(hit.before)
        let x = TextMeasure.width(before, size: M.codeSize, mono: true)
        let w = TextMeasure.width(hit.match, size: M.codeSize, mono: true)
        return RoundedRectangle(cornerRadius: 3)
            .fill(Tok.hitBg)
            .frame(width: w + 2, height: M.codeSize * 1.2)
            .offset(x: 12 + x - 1, y: (M.codeBox - M.codeSize * 1.2) / 2)
    }

    // MARK: 글

    struct Part { let text: String; let bold: Bool; let color: ThemeColor }

    /// 꼬리표 앞의 그림: 따로 정한 것(`glyph`), 브라우저와 캔버스는 자기 그림, 파일은 읽기, 검색은 검색, 나머지는 터미널.
    static func targetGlyph(_ step: ToolStep) -> String {
        if let glyph = step.glyph { return glyph.rawValue }
        switch step.kind {
        case .web, .canvas: return step.kind.rawValue
        case .read, .edit: return "read"
        case .search: return "search"
        default: return "terminal"
        }
    }

    /// 꼬리표의 글(chat_kit `target`, 도구 기록 시안 `target`): 파일은 폴더와 이름, 검색은 검색어, 명령은 프로그램 이름과 나머지.
    static func targetParts(_ step: ToolStep) -> [Part] {
        let text = step.target
        if step.glyph != nil || step.kind == .web || step.kind == .canvas {
            return [Part(text: text, bold: true, color: Tok.fg)]
        }
        switch step.kind {
        case .read, .edit:
            if let cut = text.lastIndex(of: "/") {
                let next = text.index(after: cut)
                return [Part(text: String(text[..<next]), bold: false, color: Tok.muted), Part(text: String(text[next...]), bold: true, color: Tok.fg)]
            }
            return [Part(text: text, bold: true, color: Tok.fg)]
        case .search:
            return [Part(text: text, bold: true, color: Tok.fg)]
        default:
            if let cut = text.firstIndex(of: " ") {
                return [Part(text: String(text[..<cut]), bold: true, color: Tok.fg), Part(text: String(text[cut...]), bold: false, color: Tok.sub)]
            }
            return [Part(text: text, bold: true, color: Tok.fg)]
        }
    }

    /// 오른쪽 끝의 글: 0이 아닌 종료 코드와 시간.
    static func metaText(_ step: ToolStep) -> String {
        var bits: [String] = []
        if let code = step.code, code != 0 { bits.append("종료 코드 \(code)") }
        if !step.time.isEmpty { bits.append(step.time) }
        return bits.joined(separator: " · ")
    }

    /// 찾은 곳 한 줄의 글. 줄 앞의 공백은 두 칸으로 줄인다.
    static func hitText(_ hit: SearchHit) -> String {
        "\(hit.path):\(hit.line)" + leading(hit.before) + hit.match + hit.after
    }

    static func leading(_ text: String) -> String {
        let trimmed = text.drop { $0 == " " || $0 == "\t" }
        return trimmed.count < text.count ? "  " + trimmed : text
    }
}
