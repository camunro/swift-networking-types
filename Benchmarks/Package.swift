// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "benchmarks",
    platforms: [
        .macOS(.v15)
    ],
    dependencies: [
        .package(name: "swift-networking-types", path: "../"),
        .package(url: "https://github.com/ordo-one/benchmark.git", from: "1.43.2"),
    ],
    targets: [
        .executableTarget(
            name: "NetworkingTypesBenchmarks",
            dependencies: [
                .product(name: "Benchmark", package: "benchmark"),
                .product(name: "NetworkingTypes", package: "swift-networking-types"),
            ],
            path: "Benchmarks/NetworkingTypesBenchmarks",
            plugins: [
                .plugin(name: "BenchmarkPlugin", package: "benchmark")
            ]
        )
    ]
)
