import SwiftUI

/// 도구 아이콘. 24칸 격자에 굵기 2의 선으로 그린다.
/// git, docker, edit, test는 design 레포 `works/2026-11-apis-logo/chat-motion.html`의 경로를 그대로 옮겼고,
/// 나머지는 같은 격자와 굵기로 이 프로토타입에서 더했다.
struct ToolIcon: Shape {
    let kind: ToolKind

    func path(in rect: CGRect) -> Path {
        var path = Path()
        func circle(_ x: Double, _ y: Double, _ r: Double) {
            path.addEllipse(in: CGRect(x: x - r, y: y - r, width: 2 * r, height: 2 * r))
        }
        func line(_ points: [(Double, Double)]) {
            path.move(to: CGPoint(x: points[0].0, y: points[0].1))
            for point in points.dropFirst() { path.addLine(to: CGPoint(x: point.0, y: point.1)) }
        }
        func square(_ x: Double, _ y: Double) {
            path.addRect(CGRect(x: x, y: y, width: 3, height: 3))
        }

        switch kind {
        case .git:
            circle(6, 5, 2.2)
            circle(6, 19, 2.2)
            circle(18, 9, 2.2)
            line([(6, 7.2), (6, 16.8)])
            path.move(to: CGPoint(x: 18, y: 11.2))
            path.addCurve(to: CGPoint(x: 6, y: 16.8), control1: CGPoint(x: 18, y: 15), control2: CGPoint(x: 6, y: 13.4))
        case .docker:
            path.move(to: CGPoint(x: 2.5, y: 15))
            path.addLine(to: CGPoint(x: 21.5, y: 15))
            path.addCurve(to: CGPoint(x: 14.5, y: 20.5), control1: CGPoint(x: 21.5, y: 18.3), control2: CGPoint(x: 18.8, y: 20.5))
            path.addLine(to: CGPoint(x: 9.5, y: 20.5))
            path.addCurve(to: CGPoint(x: 2.5, y: 15), control1: CGPoint(x: 5.2, y: 20.5), control2: CGPoint(x: 2.5, y: 18.3))
            path.closeSubpath()
            square(5, 11.5)
            square(9, 11.5)
            square(13, 11.5)
            square(9, 7.5)
            square(13, 7.5)
        case .edit:
            path.move(to: CGPoint(x: 4, y: 20))
            path.addLine(to: CGPoint(x: 5, y: 16))
            path.addLine(to: CGPoint(x: 16.5, y: 4.5))
            // 원본의 호(반지름 2.1)는 두 끝점 사이가 지름보다 길어 반원으로 그려진다.
            path.addArc(center: CGPoint(x: 18, y: 6), radius: 2.1213, startAngle: .degrees(225), endAngle: .degrees(45), clockwise: false)
            path.addLine(to: CGPoint(x: 8, y: 19))
            path.closeSubpath()
            line([(14.5, 6.5), (17.5, 9.5)])
        case .test:
            line([(5, 12.5), (9.5, 17), (19, 7.5)])
        case .pullRequest:
            circle(6, 5.5, 2.2)
            circle(6, 18.5, 2.2)
            circle(18, 18.5, 2.2)
            line([(6, 7.7), (6, 16.3)])
            path.move(to: CGPoint(x: 18, y: 16.3))
            path.addLine(to: CGPoint(x: 18, y: 10))
            path.addArc(center: CGPoint(x: 15, y: 10), radius: 3, startAngle: .degrees(0), endAngle: .degrees(-90), clockwise: true)
            path.addLine(to: CGPoint(x: 11.5, y: 7))
            line([(14, 4.5), (11.5, 7), (14, 9.5)])
        case .terminal:
            line([(5, 7.5), (10, 12), (5, 16.5)])
            line([(12.5, 17), (19.5, 17)])
        case .search:
            circle(10.5, 10.5, 6)
            line([(15, 15), (20, 20)])
        case .read:
            line([(13.5, 3.5), (6.5, 3.5), (6.5, 20.5), (17.5, 20.5), (17.5, 7.5), (13.5, 3.5), (13.5, 7.5), (17.5, 7.5)])
            line([(9.5, 12.5), (14.5, 12.5)])
            line([(9.5, 16.5), (14.5, 16.5)])
        case .undo:
            line([(8.5, 6), (4.5, 10), (8.5, 14)])
            path.move(to: CGPoint(x: 4.5, y: 10))
            path.addLine(to: CGPoint(x: 14.5, y: 10))
            path.addArc(center: CGPoint(x: 14.5, y: 14.75), radius: 4.75, startAngle: .degrees(-90), endAngle: .degrees(90), clockwise: false)
            path.addLine(to: CGPoint(x: 10.5, y: 19.5))
        }

        let scale = min(rect.width, rect.height) / 24
        return path.applying(CGAffineTransform(translationX: rect.minX, y: rect.minY).scaledBy(x: scale, y: scale))
    }
}

/// 도구 흔적의 육각형 테두리. 30×33 상자 안의 꼭짓점은 `chat-motion.html`의 HEXPTS와 같다.
struct HexOutline: Shape {
    func path(in rect: CGRect) -> Path {
        let points: [(Double, Double)] = [(15, 1.5), (28, 9), (28, 24), (15, 31.5), (2, 24), (2, 9)]
        var path = Path()
        for (index, point) in points.enumerated() {
            let p = CGPoint(x: rect.minX + point.0 / 30 * rect.width, y: rect.minY + point.1 / 33 * rect.height)
            if index == 0 { path.move(to: p) } else { path.addLine(to: p) }
        }
        path.closeSubpath()
        return path
    }
}

/// 도구를 쓴 자리에 남는 흔적. 아이콘이 든 육각형이다. 맨 아래 도형은 지나가는 세로 선을 가린다.
struct HexNode: View {
    let kind: ToolKind

    var body: some View {
        ZStack {
            HexOutline().fill(Theme.panel)
            HexOutline().stroke(Theme.panel, style: StrokeStyle(lineWidth: 7, lineJoin: .round))
            HexOutline().fill(Theme.node)
            HexOutline().stroke(Theme.nodeLine, style: StrokeStyle(lineWidth: 1.5, lineJoin: .round))
            ToolIcon(kind: kind)
                .stroke(Theme.nodeText, style: StrokeStyle(lineWidth: 2.0 * 14 / 24, lineCap: .round, lineJoin: .round))
                .frame(width: 14, height: 14)
        }
        .frame(width: 30, height: 33)
    }
}

/// 메시지를 쓴 자리에 남는 흔적. 작은 원이고, 둘레의 바탕색 고리가 세로 선을 끊는다.
/// 답은 9pt의 웜 플래티넘, 과정 안의 말은 7pt의 회색이다.
struct DotNode: View {
    var size = 9.0
    var color: ThemeColor = Theme.accent

    var body: some View {
        Circle()
            .fill(color)
            .frame(width: size, height: size)
            .background(Circle().fill(Theme.panel).frame(width: size + 6, height: size + 6))
            .frame(width: size + 6, height: size + 6)
    }
}

/// 요청이 들어온 자리. 속이 빈 고리다.
struct RingNode: View {
    var body: some View {
        Circle()
            .strokeBorder(Theme.dim, lineWidth: 1.5)
            .background(Circle().fill(Theme.panel))
            .frame(width: 10, height: 10)
            .background(Circle().fill(Theme.panel).frame(width: 16, height: 16))
            .frame(width: 16, height: 16)
    }
}

/// 묶은 도구 줄에 놓이는 작은 육각형. 선 위의 흔적과 같은 생김새를 22×24로 줄였다.
struct MiniHex: View {
    let kind: ToolKind

    var body: some View {
        ZStack {
            HexOutline().fill(Theme.node)
            HexOutline().stroke(Theme.nodeLine, style: StrokeStyle(lineWidth: 1.1, lineJoin: .round))
            ToolIcon(kind: kind)
                .stroke(Theme.nodeText, style: StrokeStyle(lineWidth: 2.0 * 11 / 24, lineCap: .round, lineJoin: .round))
                .frame(width: 11, height: 11)
        }
        .frame(width: 22, height: 24)
    }
}

/// 접힌 턴에서 요청의 고리와 답의 점을 잇는 꺾쇠. 선 왼쪽에 놓이고, 두 팔은 노드 앞에서 선과 같은 여백(3pt)을 두고 멈춘다.
/// `rect`의 위쪽 끝이 고리의 가운데 높이, 아래쪽 끝이 점의 가운데 높이, 오른쪽 끝이 선의 가운데다.
struct FoldBracket: Shape {
    func path(in rect: CGRect) -> Path {
        let x = rect.maxX - 15.75, radius = 4.25
        var path = Path()
        path.move(to: CGPoint(x: rect.maxX - 8, y: rect.minY))
        path.addArc(tangent1End: CGPoint(x: x, y: rect.minY), tangent2End: CGPoint(x: x, y: rect.minY + radius), radius: radius)
        path.addArc(tangent1End: CGPoint(x: x, y: rect.maxY), tangent2End: CGPoint(x: x + radius, y: rect.maxY), radius: radius)
        path.addLine(to: CGPoint(x: rect.maxX - 7.5, y: rect.maxY))
        return path
    }
}
