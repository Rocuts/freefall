// swift-tools-version: 6.0
import PackageDescription
let package = Package(name: "demo", platforms: [.macOS(.v14)],
    dependencies: [.package(name: "Freefall", path: "../freefall/app")],
    targets: [.executableTarget(name: "demo", dependencies: [.product(name: "FreefallClient", package: "Freefall"), .product(name: "FreefallCore", package: "Freefall")], swiftSettings: [.swiftLanguageMode(.v5)])])
