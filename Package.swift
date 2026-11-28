// swift-tools-version: 6.3
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "open-figi-swift",
	platforms: [
		.macOS(.v14)
	],
    products: [
        .library(
            name: "OpenFIGI",
            targets: ["OpenFIGI"]
        ),
    ],
    targets: [
        .target(
            name: "OpenFIGI",
            path: "Sources/open-figi-swift"
        ),
        .testTarget(
            name: "OpenFIGITests",
            dependencies: ["OpenFIGI"],
            path: "Tests/OpenFIGITests"
        ),
    ],
    swiftLanguageModes: [.v6]
)
