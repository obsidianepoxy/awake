// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "awake",
    platforms: [.macOS(.v13)],
    targets: [
        .target(name: "PowerAssertions", path: "Sources/PowerAssertions", publicHeadersPath: "include"),
        .target(name: "AwakeCore", path: "Sources/AwakeCore"),
        .executableTarget(
            name: "awake",
            dependencies: ["PowerAssertions", "AwakeCore"],
            path: "Sources/awake"
        ),
        .testTarget(name: "AwakeCoreTests", dependencies: ["AwakeCore"], path: "Tests/AwakeCoreTests"),
    ]
)
