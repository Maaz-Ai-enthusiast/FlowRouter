// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "FlowRouter",
    platforms: [
        .iOS(.v16)
    ],
    products: [
        .library(
            name: "FlowRouter",
            targets: ["FlowRouter"]
        )
    ],
    dependencies: [],
    targets: [
        .target(
            name: "FlowRouter",
            dependencies: [],
            path: "Sources/FlowRouter"
        ),
        .testTarget(
            name: "FlowRouterTests",
            dependencies: ["FlowRouter"],
            path: "Tests/FlowRouterTests"
        )
    ]
)
