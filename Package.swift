// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "LinkPreview",
    platforms: [
        .iOS(.v17),
    ],
    products: [
        .library(name: "LinkPreview", targets: ["LinkPreview"]),
    ],
    targets: [
        .target(name: "LinkPreview"),
        .testTarget(name: "LinkPreviewTests", dependencies: ["LinkPreview"]),
    ]
)
