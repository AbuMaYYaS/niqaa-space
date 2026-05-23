// swift-tools-version: 6.0

import PackageDescription

let package = Package(
    name: "NiqaaSpace",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .executable(name: "NiqaaSpace", targets: ["NiqaaSpace"])
    ],
    targets: [
        .executableTarget(
            name: "NiqaaSpace",
            path: "Sources/NiqaaSpace"
        )
    ]
)
