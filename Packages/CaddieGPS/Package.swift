// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "CaddieGPS",
    platforms: [.iOS(.v17), .watchOS(.v10), .macOS(.v14)],
    products: [
        .library(name: "CaddieGPS", targets: ["CaddieGPS"])
    ],
    targets: [
        .target(name: "CaddieGPS"),
        .testTarget(name: "CaddieGPSTests", dependencies: ["CaddieGPS"])
    ]
)
