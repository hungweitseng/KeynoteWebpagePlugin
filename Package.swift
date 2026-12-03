// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "KeynoteWebpage",
    platforms: [.macOS(.v13)],
    targets: [
        .executableTarget(
            name: "KeynoteWebpage",
            path: "Sources/KeynoteWebpage",
            linkerSettings: [
                .linkedFramework("AppKit"),
                .linkedFramework("WebKit"),
            ]
        )
    ]
)
