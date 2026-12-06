// swift-tools-version: 5.10
import PackageDescription

let package = Package(
    name: "TextSegmentation",
    products: [
        .library(name: "TextSegmentation", targets: ["TextSegmentation"]),
    ],
    targets: [
        .target(name: "TextSegmentation", path: "Sources/TextSegmentation"),
        .testTarget(
            name: "TextSegmentationTests",
            dependencies: ["TextSegmentation"],
            path: "Tests",
            sources: ["TextSegmentationTests"],
            resources: [
                .copy("Conformance"),
            ]
        ),
    ]
)
