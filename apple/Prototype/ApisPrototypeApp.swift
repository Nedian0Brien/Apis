import AppKit
import SwiftUI

@main
struct ApisPrototypeApp: App {
    @State private var model = ZoomModel()

    /// 실행 인자 `-theme light`나 `-theme dark`로 테마를 고정한다. 없으면 시스템을 따른다.
    private static let scheme: ColorScheme? = {
        switch UserDefaults.standard.string(forKey: "theme") {
        case "light": .light
        case "dark": .dark
        default: nil
        }
    }()

    /// 확인용 실행 인자.
    /// `-snapshot <경로>`: 창을 띄우지 않고 지금 상태의 화면을 PNG로 쓰고 끝낸다.
    /// `-film <폴더> -filmturn <턴>`: 그 턴의 작업 줄을 눌렀을 때의 움직임을 1/120초 간격의 PNG로 쓰고 끝낸다. 한 번 더 눌러 되돌아가는 움직임까지 담는다.
    init() {
        let defaults = UserDefaults.standard
        let width = defaults.object(forKey: "width") == nil ? 1240.0 : defaults.double(forKey: "width")
        let height = defaults.object(forKey: "height") == nil ? 800.0 : defaults.double(forKey: "height")
        let size = CGSize(width: width, height: height)

        if let folder = defaults.string(forKey: "film") {
            let model = ZoomModel()
            let turn = defaults.string(forKey: "filmturn") ?? model.ticket.turns.last?.id ?? ""
            var index = 0
            func shoot() {
                Self.write(model, size: size, scale: 1, to: "\(folder)/f\(String(format: "%03d", index)).png")
                index += 1
            }
            var time = Date(timeIntervalSinceReferenceDate: 0)
            model.frozenTime = time
            for _ in 0..<2 {
                shoot()
                model.toggle(turn: turn, in: size)
                for _ in 0..<26 {
                    time += 1.0 / 120
                    model.frozenTime = time
                    shoot()
                }
            }
            exit(0)
        }

        // `-marksheet <경로>`: 마크의 몸짓 아홉 가지를 두 테마로 늘어놓은 그림을 쓰고 끝낸다(시안 mark-alive.html의 무대 크기 132pt).
        // `-marktime <초>`와 함께 써서 몸짓을 바꾼 뒤 그 시각의 모습을 시안의 같은 시각과 견준다. `-markside`로 크기를 바꾼다.
        if let path = defaults.string(forKey: "marksheet") {
            let side = defaults.object(forKey: "markside") == nil ? 132.0 : defaults.double(forKey: "markside")
            let sheet = VStack(spacing: 0) {
                ForEach([ColorScheme.light, .dark], id: \.self) { scheme in
                    HStack(spacing: 24) {
                        ForEach(Mood.allCases, id: \.self) { mood in
                            VStack(spacing: 10) {
                                CreatureView(mood: mood, seed: 7, announce: true).frame(width: side, height: side)
                                Text(mood.name).font(.system(size: 12)).foregroundStyle(Tok.sub)
                            }
                        }
                    }
                    .padding(.horizontal, 40).padding(.vertical, 46)
                    .background(Tok.panel)
                    .environment(\.colorScheme, scheme)
                }
            }
            let renderer = ImageRenderer(content: sheet)
            renderer.scale = 2
            if let image = renderer.nsImage, let tiff = image.tiffRepresentation,
               let bitmap = NSBitmapImageRep(data: tiff), let png = bitmap.representation(using: .png, properties: [:]) {
                try? png.write(to: URL(fileURLWithPath: path))
            }
            exit(0)
        }

        guard let path = defaults.string(forKey: "snapshot") else { return }
        Self.write(ZoomModel(), size: size, scale: 2, to: path)
        exit(0)
    }

    private static func write(_ model: ZoomModel, size: CGSize, scale: Double, to path: String) {
        let renderer = ImageRenderer(
            content: ZoomScreen(model: model)
                .frame(width: size.width, height: size.height)
                .environment(\.colorScheme, scheme ?? .dark)
        )
        renderer.scale = scale
        if let image = renderer.nsImage, let tiff = image.tiffRepresentation,
           let bitmap = NSBitmapImageRep(data: tiff), let png = bitmap.representation(using: .png, properties: [:]) {
            try? png.write(to: URL(fileURLWithPath: path))
        }
    }

    var body: some Scene {
        WindowGroup("Apis 프로토타입") {
            ZoomScreen(model: model)
                .frame(minWidth: 1000, minHeight: 660)
                .preferredColorScheme(Self.scheme)
                .onAppear { WheelInput.shared.attach(model) }
        }
        .defaultSize(width: 1240, height: 800)
        .windowStyle(.hiddenTitleBar)
        .commands {
            CommandMenu("확대 단계") {
                Button("확대") { model.step(1) }
                    .keyboardShortcut("=", modifiers: .command)
                Button("축소") { model.step(-1) }
                    .keyboardShortcut("-", modifiers: .command)
                Divider()
                Button("칸반") { model.snap(to: 0) }
                    .keyboardShortcut("0", modifiers: .command)
                Button("대화") { model.snap(to: 1) }
                    .keyboardShortcut("1", modifiers: .command)
                Button("사이에 한 말") { model.snap(to: 2) }
                    .keyboardShortcut("2", modifiers: .command)
                Button("과정 전부") { model.snap(to: 3) }
                    .keyboardShortcut("3", modifiers: .command)
            }
        }
    }
}
