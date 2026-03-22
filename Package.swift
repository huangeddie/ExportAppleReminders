// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "Jodo",
    platforms: [.macOS(.v13)],
    targets: [
        .target(
            name: "JodoLib",
            path: "Sources/JodoLib",
            linkerSettings: [
                .linkedFramework("EventKit")
            ]
        ),
        .executableTarget(
            name: "Jodo",
            dependencies: ["JodoLib"],
            path: "Sources/Jodo"
        ),
        .testTarget(
            name: "JodoTests",
            dependencies: ["JodoLib"],
            path: "Tests/JodoTests"
        )
    ]
)
