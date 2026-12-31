// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "QRTool",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .executable(name: "QRTool", targets: ["QRTool"])
    ],
    targets: [
        .executableTarget(
            name: "QRTool",
            path: "Sources/QRTool"
        ),
        .testTarget(
            name: "QRToolTests",
            dependencies: ["QRTool"],
            path: "Tests/QRToolTests"
        )
    ]
)
