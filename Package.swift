// swift-tools-version: 6.3

import PackageDescription

let package = Package(
    name: "test-wasm-swift",
    targets: [
        .executableTarget(name: "hello-essentials"),
        .executableTarget(name: "hello-foundation"),
        .executableTarget(name: "usage-essentials"),
        .executableTarget(name: "usage-foundation"),
    ],
    swiftLanguageModes: [.v6]
)
