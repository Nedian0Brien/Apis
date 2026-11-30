// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "ApisKit",
    platforms: [.macOS(.v15), .iOS(.v18)],
    products: [
        .library(name: "ApisKit", targets: ["ApisProtocol", "ApisConnection", "ApisSync"]),
    ],
    targets: [
        .target(name: "ApisProtocol"),
        .target(name: "ApisConnection", dependencies: ["ApisProtocol"]),
        .target(name: "ApisSync", dependencies: ["ApisProtocol", "ApisConnection"]),
        .testTarget(
            name: "ApisKitTests",
            dependencies: ["ApisProtocol", "ApisConnection", "ApisSync"],
            resources: [.copy("Fixtures")]
        ),
    ]
)
