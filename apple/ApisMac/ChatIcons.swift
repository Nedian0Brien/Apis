import SwiftUI

/// 대화 줄의 그림. 경로 문자열은 시안 그대로다: 도구 기록 시안(`chat-tools.html`)의 `ICON`,
/// 확대 단계 시안(`chat-levels.html`)에만 있던 것(docker, test, pr), 채팅 부품(`src/chat_kit.js`)이 더한 web, canvas.
enum ChatIcon {
    static let paths: [String: String] = [
        "git": "M3.8 5a2.2 2.2 0 1 0 4.4 0a2.2 2.2 0 1 0-4.4 0M3.8 19a2.2 2.2 0 1 0 4.4 0a2.2 2.2 0 1 0-4.4 0M15.8 9a2.2 2.2 0 1 0 4.4 0a2.2 2.2 0 1 0-4.4 0M6 7.2v9.6M18 11.2c0 3.8-12 2.2-12 5.6",
        "edit": "M4 20l1-4L16.5 4.5a2.1 2.1 0 013 3L8 19l-4 1zM14.5 6.5l3 3",
        "terminal": "M5 7.5l5 4.5l-5 4.5M12.5 17h7",
        "search": "M4.5 10.5a6 6 0 1 0 12 0a6 6 0 1 0-12 0M15 15l5 5",
        "read": "M13.5 3.5h-7v17h11v-13zM13.5 3.5v4h4M9.5 12.5h5M9.5 16.5h5",
        "ok": "M5 12.5l4.5 4.5L19 7.5",
        "no": "M6 6l12 12M18 6L6 18",
        "docker": "M2.5 15h19c0 3.3-2.7 5.5-7 5.5h-5c-4.3 0-7-2.2-7-5.5zM5 11.5h3v3H5zM9 11.5h3v3H9zM13 11.5h3v3h-3zM9 7.5h3v3H9zM13 7.5h3v3h-3z",
        "test": "M5 12.5l4.5 4.5L19 7.5",
        "pr": "M3.8 5.5a2.2 2.2 0 1 0 4.4 0a2.2 2.2 0 1 0-4.4 0M3.8 18.5a2.2 2.2 0 1 0 4.4 0a2.2 2.2 0 1 0-4.4 0M15.8 18.5a2.2 2.2 0 1 0 4.4 0a2.2 2.2 0 1 0-4.4 0M6 7.7v8.6M18 16.3V10a3 3 0 0 0-3-3h-3.5M14 4.5L11.5 7l2.5 2.5",
        "web": "M3.5 12a8.5 8.5 0 1 0 17 0a8.5 8.5 0 1 0-17 0M3.5 12h17M12 3.5c2.6 2.4 2.6 14.6 0 17M12 3.5c-2.6 2.4-2.6 14.6 0 17",
        "canvas": "M4 6h16v9H4zM8 15v4M16 15v4M4 10.5h16",
    ]

    static func d(_ name: String) -> String { paths[name] ?? "" }

    // 입력 영역 시안(chat-input.html)의 그림
    static let dockMic = "M12 3.5a2.8 2.8 0 0 0-2.8 2.8v5.4a2.8 2.8 0 0 0 5.6 0V6.3A2.8 2.8 0 0 0 12 3.5zM6 11.5a6 6 0 0 0 12 0M12 17.5v3"
    static let dockGive = "M19 6v6a3 3 0 0 1-3 3H6M10 11l-4 4 4 4"
    /// 시안 chat-input.html의 clip
    static let dockClip = "M19 11.5l-7.2 7.2a4.2 4.2 0 0 1-6-6l7.6-7.6a2.8 2.8 0 0 1 4 4l-7.5 7.5a1.4 1.4 0 0 1-2-2l6.6-6.6"
    static let dockX = "M6 6l12 12M18 6L6 18"
}

extension ToolKind {
    /// 도구 카드의 색(시안의 `--k`): 읽기 파랑, 검색 보라, 터미널 청록, 수정 호박색, Git 자주, 브라우저 올리브, 캔버스의 표시는 마크의 손 색.
    var tint: ThemeColor {
        switch self {
        case .read: Tok.kFile
        case .search: Tok.kSearch
        case .terminal: Tok.kTerm
        case .edit: Tok.kEdit
        case .git: Tok.kGit
        case .web: Tok.kWeb
        case .canvas: Tok.hand
        }
    }
}

/// 24×24 상자의 선 그림(선 2, 둥근 끝)을 정한 크기로 그린다. 색은 `foregroundStyle`로 준다.
struct ChatGlyph: View {
    let name: String
    var size: Double

    var body: some View {
        SVGIcon(d: ChatIcon.d(name)).frame(width: size, height: size)
    }
}

/// 도구의 육각형. 꼭짓점은 시안의 `HEXPTS`(30×33 상자)다. 상자가 다른 비율이면 SVG처럼 가운데 맞춰 고르게 줄인다.
struct HexShape: Shape {
    static let points: [CGPoint] = [
        CGPoint(x: 15, y: 1.5), CGPoint(x: 28, y: 9), CGPoint(x: 28, y: 24),
        CGPoint(x: 15, y: 31.5), CGPoint(x: 2, y: 24), CGPoint(x: 2, y: 9),
    ]

    func path(in rect: CGRect) -> Path {
        let k = min(rect.width / 30, rect.height / 33)
        let ox = rect.minX + (rect.width - 30 * k) / 2, oy = rect.minY + (rect.height - 33 * k) / 2
        var path = Path()
        path.addLines(Self.points.map { CGPoint(x: ox + $0.x * k, y: oy + $0.y * k) })
        path.closeSubpath()
        return path
    }
}

/// 육각형 그림(`hexSVG`): 바탕(패널색 칠과 굵은 테두리, 지나가는 선을 끊는다)과 얼굴(노드색, 1.5 테두리).
/// 선의 굵기는 viewBox 단위라 작게 그리면 함께 줄어든다.
struct HexBadge: View {
    let icon: String
    var width = 30.0
    var height = 33.0
    var iconSize = 14.0
    /// 얼굴의 테두리색. 실패한 도구는 벽돌색이다.
    var edge: ThemeColor = Tok.nodeLine
    /// 그림의 색. 도구 카드에서는 도구의 색, 묶은 줄과 실패한 도구에서는 다른 색이다.
    var ink: ThemeColor = Tok.nodeFg

    var body: some View {
        let k = min(width / 30, height / 33)
        ZStack {
            HexShape().fill(Tok.panel)
            HexShape().stroke(Tok.panel, style: StrokeStyle(lineWidth: 7 * k, lineJoin: .round))
            HexShape().fill(Tok.node)
            HexShape().stroke(edge, style: StrokeStyle(lineWidth: 1.5 * k, lineJoin: .round))
            ChatGlyph(name: icon, size: iconSize).foregroundStyle(ink)
        }
        .frame(width: width, height: height)
    }
}

/// 말을 쓴 자리에 남는 점. 둘레의 바탕색 띠(3pt)가 세로 선과 꺾쇠의 팔을 끊는다.
struct DotNode: View {
    var size = 9.0
    var color: ThemeColor = Tok.accent

    var body: some View {
        Circle()
            .fill(color)
            .frame(width: size, height: size)
            .background(Circle().fill(Tok.panel).frame(width: size + 6, height: size + 6))
            .frame(width: size + 6, height: size + 6)
    }
}

/// 요청이 들어온 자리: 속이 빈 고리(10pt, 테두리 1.5). 보고 있는 턴이면 테두리가 포인트 색이다.
struct RingNode: View {
    var edge: ThemeColor = Tok.dim

    var body: some View {
        Circle()
            .strokeBorder(edge, lineWidth: 1.5)
            .background(Circle().fill(Tok.panel))
            .frame(width: 10, height: 10)
            .background(Circle().fill(Tok.panel).frame(width: 16, height: 16))
            .frame(width: 16, height: 16)
    }
}
