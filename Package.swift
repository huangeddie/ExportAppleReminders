// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "ExportAppleReminders",
    platforms: [.macOS(.v14)],
    targets: [
        .target(
            name: "ExportAppleRemindersLib",
            path: "Sources/ExportAppleRemindersLib",
            linkerSettings: [
                .linkedFramework("EventKit")
            ]
        ),
        .executableTarget(
            name: "ExportAppleReminders",
            dependencies: ["ExportAppleRemindersLib"],
            path: "Sources/ExportAppleReminders"
        ),
        .testTarget(
            name: "ExportAppleRemindersTests",
            dependencies: ["ExportAppleRemindersLib"],
            path: "Tests/ExportAppleRemindersTests"
        )
    ]
)
