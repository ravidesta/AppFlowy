// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "LuminousCoachAI",
    platforms: [
        .iOS(.v16),
        .macOS(.v13),
    ],
    products: [
        .library(
            name: "LuminousCoachAI",
            targets: ["LuminousCoachAI"]
        ),
    ],
    targets: [
        .target(
            name: "LuminousCoachAI",
            path: "LuminousCoachAI"
        ),
    ]
)
