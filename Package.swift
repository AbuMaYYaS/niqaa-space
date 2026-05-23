// swift-tools-version: 6.0

import PackageDescription

let package = Package(
    name: "Niqaa",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .executable(name: "Niqaa", targets: ["Niqaa"])
    ],
    targets: [
        .executableTarget(
            name: "Niqaa",
            path: "Sources/Niqaa"
        )
    ]
)
