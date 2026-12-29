// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "TibetanCore",
    platforms: [.iOS(.v26), .macOS(.v15)],
    products: [
        .library(name: "TibetanCore", targets: ["TibetanCore"]),
    ],
    dependencies: [
        .package(url: "https://github.com/open-spaced-repetition/swift-fsrs", from: "6.0.0"),
    ],
    targets: [
        .target(
            name: "TibetanCore",
            dependencies: [.product(name: "FSRS", package: "swift-fsrs")]
        ),
    ]
)
