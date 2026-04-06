// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "URLFetcher",
    platforms: [
        .macOS(.v12)
    ],
    products: [
        .library(
            name: "URLFetcher",
            targets: ["URLFetcher"]
        ),
    ],
    targets: [
        .target(
            name: "URLFetcher",
            dependencies: []
        ),
        .testTarget(
            name: "URLFetcherTests",
            dependencies: ["URLFetcher"]
        ),
    ]
)
