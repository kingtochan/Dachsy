// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "Dachsy",
    platforms: [.macOS(.v14)],
    targets: [
        .executableTarget(
            name: "Dachsy",
            path: "Sources/Dachsy",
            resources: [
                .process("Resources")
            ]
        )
    ]
)
