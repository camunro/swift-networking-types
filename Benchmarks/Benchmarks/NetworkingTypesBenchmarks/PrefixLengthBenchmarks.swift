//===----------------------------------------------------------------------===//
//
// This source file is part of the Swift.org open source project
//
// Copyright (c) 2026 Apple Inc. and the Swift project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
//
// See https://swift.org/LICENSE.txt for license information
// See https://swift.org/CONTRIBUTORS.txt for the list of Swift project authors
//
//===----------------------------------------------------------------------===//

import Benchmark
import NetworkingTypes

@available(anyAppleOS 26.0, *)
func registerPrefixLengthBenchmarks() {
    measure("IPv4PrefixLength.init-UInt8", inputs: [0, 24, 32], using: IPv4PrefixLength.init(rawValue:))
    measure("IPv6PrefixLength.init-UInt8", inputs: [0, 64, 128], using: IPv6PrefixLength.init(rawValue:))

    measure("IPv4PrefixLength.init-Int", inputs: [0, 24, 32], using: IPv4PrefixLength.init)
    measure("IPv6PrefixLength.init-Int", inputs: [0, 64, 128], using: IPv6PrefixLength.init)

    measure("IPv4PrefixLength.init-String", inputs: ["0", "24", "32"], using: IPv4PrefixLength.init)
    measure("IPv6PrefixLength.init-String", inputs: ["0", "64", "128"], using: IPv6PrefixLength.init)
}

private func measure<Input: Sendable, Value>(
    _ name: String,
    inputs: [Input],
    using initialize: @escaping @Sendable (Input) -> Value?
) {
    Benchmark(
        name,
        configuration: .init(
            metrics: [.mallocCountTotal],
            scalingFactor: .kilo,
            maxDuration: .seconds(10_000_000),
            maxIterations: 10
        )
    ) { benchmark in
        for _ in benchmark.scaledIterations {
            for input in inputs {
                blackHole(initialize(input))
            }
        }
    }
}
