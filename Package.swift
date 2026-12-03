// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "AppAboutKit",
    defaultLocalization: "en",
    platforms: [.macOS(.v14), .iOS(.v17)],
    products: [
        .library(name: "AppAboutKit", targets: ["AppAboutKit"])
    ],
    targets: [
        .target(
            name: "AppAboutKit",
            resources: [.process("Resources")]
        ),
        .testTarget(
            name: "AppAboutKitTests",
            dependencies: ["AppAboutKit"]
        ),
    ]
)
