import AppKit
import SwiftUI

@main
struct ApisPrototypeApp: App {
    @State private var model = ZoomModel()

    /// 확인용: `-snapshot <경로>`로 실행하면 창을 띄우지 않고 지금 확대 값의 화면을 PNG로 쓰고 끝낸다.
    init() {
        guard let path = UserDefaults.standard.string(forKey: "snapshot") else { return }
        let width = UserDefaults.standard.object(forKey: "width") == nil ? 1240.0 : UserDefaults.standard.double(forKey: "width")
        let height = UserDefaults.standard.object(forKey: "height") == nil ? 800.0 : UserDefaults.standard.double(forKey: "height")
        let renderer = ImageRenderer(
            content: ZoomScreen(model: ZoomModel())
                .frame(width: width, height: height)
                .environment(\.colorScheme, .dark)
        )
        renderer.scale = 2
        if let image = renderer.nsImage, let tiff = image.tiffRepresentation,
           let bitmap = NSBitmapImageRep(data: tiff), let png = bitmap.representation(using: .png, properties: [:]) {
            try? png.write(to: URL(fileURLWithPath: path))
        }
        exit(0)
    }

    var body: some Scene {
        WindowGroup("Apis 프로토타입") {
            ZoomScreen(model: model)
                .frame(minWidth: 1000, minHeight: 660)
                .preferredColorScheme(.dark)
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
                Button("요약본") { model.snap(to: 1) }
                    .keyboardShortcut("1", modifiers: .command)
                Button("상세 메시지") { model.snap(to: 2) }
                    .keyboardShortcut("2", modifiers: .command)
                Button("도구 사용 기록") { model.snap(to: 3) }
                    .keyboardShortcut("3", modifiers: .command)
            }
        }
    }
}
