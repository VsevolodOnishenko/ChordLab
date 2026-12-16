// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "ChordLabCore",
    platforms: [.iOS(.v17)],
    products: [
        .library(name: "ChordLabCore", targets: ["ChordLabCore"]),
    ],
    targets: [
        .target(name: "ChordLabCore"),
        .testTarget(name: "ChordLabCoreTests", dependencies: ["ChordLabCore"]),
    ]
)
