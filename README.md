# Swift Networking Types

Swift Networking Types is a Swift package of common value types for networking code, such as IP addresses and port numbers.

> [!IMPORTANT]
> This package is under active development and has not yet reached a 1.0.0.
## Getting Started

### Prerequisites

`swift-networking-types` requires Swift 6.4 or newer.

### Adding the Package

Add `swift-networking-types` as a dependency in your `Package.swift`, and add the `NetworkingTypes` product to the targets that use it:

```swift
// swift-tools-version: 6.4
import PackageDescription

let package = Package(
    name: "MyPackage",
    dependencies: [
        .package(
            url: "https://github.com/swiftlang/swift-networking-types.git",
            .upToNextMinor(from: "0.1.0")
        )
    ],
    targets: [
        .target(
            name: "MyTarget",
            dependencies: [
                .product(name: "NetworkingTypes", package: "swift-networking-types")
            ]
        )
    ]
)
```

### Usage

```swift
import NetworkingTypes

let address = IPAddress("2001:db8::1")
let port: Port = 443
```

### Building and Testing

Build the package with `swift build`, and run its tests with `swift test`.

## Versioning

While the package is at `0.x.x`, its API may change. Adopt it with `.upToNextMinor(from:)`; breaking changes will be accompanied by a minor version bump during this period.

## Contributing

Contributions to Swift are welcomed and encouraged! Please see the [Contributing guide](https://www.swift.org/contributing/) and the [Swift Code of Conduct](https://www.swift.org/code-of-conduct/).

Bug reports and feature requests are tracked with [GitHub Issues](https://github.com/swiftlang/swift-networking-types/issues).

Questions and discussion are welcome in the Networking category of the [Swift Forums](https://forums.swift.org/).
