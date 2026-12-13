// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "FloksSW",
    platforms: [
        .iOS(.v17),
        .macOS(.v14)
    ],
    products: [
        .library(
            name: "FloksSW",
            targets: ["FloksSW"]
        )
    ],
    targets: [
        .target(
            name: "FloksSW"
        ),
        .testTarget(
            name: "FloksSWTests",
            dependencies: ["FloksSW"]
        )
    ]
)
