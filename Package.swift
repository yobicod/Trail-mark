// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "Trailmark",
    platforms: [.macOS(.v26)],
    targets: [
        .executableTarget(name: "Trailmark", resources: [.process("Artwork")]),
        .testTarget(name: "TrailmarkTests", dependencies: ["Trailmark"])
    ]
)
