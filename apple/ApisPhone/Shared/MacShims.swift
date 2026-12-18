import UIKit

// Mac과 함께 쓰는 화면 코드(ApisMac/의 일부 파일)가 iOS에서도 빌드되도록 AppKit 이름을 UIKit 이름에 잇는다.
typealias NSFont = UIFont
typealias NSColor = UIColor

/// Mac의 측정 도구(`Perf`)가 부르는 자리. iPhone·iPad에서는 세지 않는다.
enum Perf {
    @inline(__always) static func body(_ name: String) {}
    static func measure<T>(_ add: (Double) -> Void, _ body: () -> T) -> T { body() }
}
