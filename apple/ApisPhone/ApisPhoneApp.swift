import SwiftUI

@main
struct ApisPhoneApp: App {
    @State private var model = PhoneModel()

    init() {
        // 확인용: `-pair <주소>`로 페어링해 연다(시뮬레이터)
        if let text = UserDefaults.standard.string(forKey: "pair") { UserDefaults.standard.set(text, forKey: "offer") }
    }

    var body: some Scene {
        WindowGroup {
            PhoneRoot(model: model)
                #if DEBUG
                .task { if UserDefaults.standard.bool(forKey: "measurecheck") { MeasureCheck.run() } }
                #endif
        }
    }
}
