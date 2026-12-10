// swift-tools-version: 5.10
import PackageDescription

let package = Package(
    name: "TextSegmentation",
    products: [
        .library(name: "TextSegmentation", targets: ["TextSegmentation"]),
        .executable(name: "TextSegmentationBenchmark", targets: ["TextSegmentationBenchmark"]),
    ],
    targets: [
        .target(name: "TextSegmentation", path: "Sources/TextSegmentation"),
        .executableTarget(
            name: "TextSegmentationBenchmark",
            dependencies: ["TextSegmentation"],
            path: "Sources/TextSegmentationBenchmark"
        ),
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
