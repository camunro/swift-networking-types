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

import NetworkingTypes
import Testing

struct PrefixLengthTests {
    @Test
    func validatesEveryRawValue() throws {
        guard #available(anyAppleOS 26.0, *) else { return }
        for rawValue in UInt8.min...UInt8.max {
            if rawValue <= 32 {
                let prefixLength = try #require(IPv4PrefixLength(rawValue: rawValue))
                #expect(prefixLength.rawValue == rawValue)
                #expect(prefixLength.intValue == Int(rawValue))
                #expect(rawRoundTrip(prefixLength) == prefixLength)
            } else {
                #expect(IPv4PrefixLength(rawValue: rawValue) == nil)
            }

            if rawValue <= 128 {
                let prefixLength = try #require(IPv6PrefixLength(rawValue: rawValue))
                #expect(prefixLength.rawValue == rawValue)
                #expect(prefixLength.intValue == Int(rawValue))
                #expect(rawRoundTrip(prefixLength) == prefixLength)
            } else {
                #expect(IPv6PrefixLength(rawValue: rawValue) == nil)
            }
        }
    }

    @Test
    func acceptsEveryValidInteger() throws {
        guard #available(anyAppleOS 26.0, *) else { return }
        for value in 0...32 {
            let prefixLength = try #require(IPv4PrefixLength(value))
            #expect(prefixLength.intValue == value)
            #expect(prefixLength == IPv4PrefixLength(rawValue: UInt8(value)))
        }
        for value in 0...128 {
            let prefixLength = try #require(IPv6PrefixLength(value))
            #expect(prefixLength.intValue == value)
            #expect(prefixLength == IPv6PrefixLength(rawValue: UInt8(value)))
        }
    }

    @Test
    func rejectsOutOfRangeIntegersWithoutTrapping() {
        guard #available(anyAppleOS 26.0, *) else { return }
        for value in [Int.min, -256, -1, 33, 64, 128, 129, 255, 256, Int.max] {
            #expect(IPv4PrefixLength(value) == nil, "IPv4: \(value)")
        }
        for value in [Int.min, -256, -1, 129, 255, 256, Int.max] {
            #expect(IPv6PrefixLength(value) == nil, "IPv6: \(value)")
        }
    }

    @Test
    func roundTripsEveryValidDecimalLength() throws {
        guard #available(anyAppleOS 26.0, *) else { return }
        for value in 0...32 {
            let text = String(value)
            let prefixLength = try #require(IPv4PrefixLength(text))
            #expect(prefixLength.intValue == value)
            #expect(prefixLength.description == text)
            #expect(parseLosslessly(IPv4PrefixLength.self, text) == prefixLength)
            #expect(parseLosslessly(IPv4PrefixLength.self, prefixLength.description) == prefixLength)
        }
        for value in 0...128 {
            let text = String(value)
            let prefixLength = try #require(IPv6PrefixLength(text))
            #expect(prefixLength.intValue == value)
            #expect(prefixLength.description == text)
            #expect(parseLosslessly(IPv6PrefixLength.self, text) == prefixLength)
            #expect(parseLosslessly(IPv6PrefixLength.self, prefixLength.description) == prefixLength)
        }
    }

    @Test
    func rejectsInvalidTextThroughConcreteAndProtocolInitializers() {
        guard #available(anyAppleOS 26.0, *) else { return }
        for text in [
            "", "00", "000", "01", "024", "0128", "+0", "-0", "+24", "-1", " 24", "24 ",
            "\t24", "24\n", "2 4", "/24", "24/", "24/1", "24.0", "2e1", "0x18", "24a", "２４", "٢٤",
            "\u{00A0}24", "24\0", "129", "255", "256", "999", "1000", "999999999999999999999999999",
        ] {
            #expect(IPv4PrefixLength(text) == nil, "IPv4: \(text)")
            #expect(IPv6PrefixLength(text) == nil, "IPv6: \(text)")
            #expect(parseLosslessly(IPv4PrefixLength.self, text) == nil, "IPv4 witness: \(text)")
            #expect(parseLosslessly(IPv6PrefixLength.self, text) == nil, "IPv6 witness: \(text)")
        }

        for value in 33...128 {
            #expect(IPv4PrefixLength(String(value)) == nil)
            #expect(parseLosslessly(IPv4PrefixLength.self, String(value)) == nil)
            #expect(IPv6PrefixLength(String(value)) != nil)
        }
    }

    @Test
    func exposesFamilyConstants() {
        guard #available(anyAppleOS 26.0, *) else { return }
        #expect(IPv4PrefixLength.zero.rawValue == 0)
        #expect(IPv4PrefixLength.zero == IPv4PrefixLength(0))
        #expect(IPv4PrefixLength.maximum.rawValue == 32)
        #expect(IPv4PrefixLength.maximum == IPv4PrefixLength(32))
        #expect(IPv6PrefixLength.zero.rawValue == 0)
        #expect(IPv6PrefixLength.zero == IPv6PrefixLength(0))
        #expect(IPv6PrefixLength.maximum.rawValue == 128)
        #expect(IPv6PrefixLength.maximum == IPv6PrefixLength(128))
    }

    @Test
    func ordersConcreteLengthsNumerically() throws {
        guard #available(anyAppleOS 26.0, *) else { return }
        let ipv4 = try [32, 24, 0, 8, 16, 31].map { try #require(IPv4PrefixLength($0)) }
        #expect(ipv4.sorted().map(\.intValue) == [0, 8, 16, 24, 31, 32])
        #expect(IPv4PrefixLength.zero < IPv4PrefixLength.maximum)
        #expect(!(IPv4PrefixLength.maximum < IPv4PrefixLength.maximum))
        #expect(IPv4PrefixLength.maximum <= IPv4PrefixLength.maximum)

        let ipv6 = try [128, 64, 0, 32, 96, 127].map { try #require(IPv6PrefixLength($0)) }
        #expect(ipv6.sorted().map(\.intValue) == [0, 32, 64, 96, 127, 128])
        #expect(IPv6PrefixLength.zero < IPv6PrefixLength.maximum)
        #expect(!(IPv6PrefixLength.maximum < IPv6PrefixLength.maximum))
        #expect(IPv6PrefixLength.maximum <= IPv6PrefixLength.maximum)
    }

    @Test
    func concreteEqualityAndHashingPreserveLengthIdentity() throws {
        guard #available(anyAppleOS 26.0, *) else { return }
        let ipv4 = try #require(IPv4PrefixLength(24))
        let equalIPv4 = try #require(IPv4PrefixLength("24"))
        #expect(ipv4 == equalIPv4)
        #expect(ipv4 != .maximum)
        #expect(Set([ipv4, equalIPv4, .zero, .maximum]).count == 3)
        #expect([ipv4: "IPv4 prefix"][equalIPv4] == "IPv4 prefix")

        let ipv6 = try #require(IPv6PrefixLength(64))
        let equalIPv6 = try #require(IPv6PrefixLength("64"))
        #expect(ipv6 == equalIPv6)
        #expect(ipv6 != .maximum)
        #expect(Set([ipv6, equalIPv6, .zero, .maximum]).count == 3)
        #expect([ipv6: "IPv6 prefix"][equalIPv6] == "IPv6 prefix")
    }

    @Test
    func enumProjectionsPreserveEveryLengthAndFamily() throws {
        guard #available(anyAppleOS 26.0, *) else { return }
        for value in 0...32 {
            let concrete = try #require(IPv4PrefixLength(value))
            let prefixLength = PrefixLength.v4(concrete)
            #expect(prefixLength.ipv4 == concrete)
            #expect(prefixLength.ipv6 == nil)
            #expect(prefixLength.rawValue == concrete.rawValue)
            #expect(prefixLength.intValue == value)
            #expect(prefixLength.description == String(value))
            #expect(prefixLength.debugDescription == "PrefixLength.v4(IPv4PrefixLength(\(value)))")
        }
        for value in 0...128 {
            let concrete = try #require(IPv6PrefixLength(value))
            let prefixLength = PrefixLength.v6(concrete)
            #expect(prefixLength.ipv4 == nil)
            #expect(prefixLength.ipv6 == concrete)
            #expect(prefixLength.rawValue == concrete.rawValue)
            #expect(prefixLength.intValue == value)
            #expect(prefixLength.description == String(value))
            #expect(prefixLength.debugDescription == "PrefixLength.v6(IPv6PrefixLength(\(value)))")
        }
    }

    @Test
    func enumEqualityAndHashingIncludeFamily() throws {
        guard #available(anyAppleOS 26.0, *) else { return }
        let ipv4 = PrefixLength.v4(try #require(IPv4PrefixLength(24)))
        let equalIPv4 = PrefixLength.v4(try #require(IPv4PrefixLength("24")))
        let ipv6 = PrefixLength.v6(try #require(IPv6PrefixLength(24)))
        let equalIPv6 = PrefixLength.v6(try #require(IPv6PrefixLength("24")))
        #expect(ipv4 == equalIPv4)
        #expect(ipv6 == equalIPv6)
        #expect(ipv4 != ipv6)
        #expect(PrefixLength.v4(.zero) != PrefixLength.v6(.zero))
        #expect(ipv4.rawValue == ipv6.rawValue)
        #expect(ipv4.description == ipv6.description)
        #expect(Set([ipv4, equalIPv4, ipv6, equalIPv6]).count == 2)

        let values = [ipv4: "IPv4", ipv6: "IPv6"]
        #expect(values[equalIPv4] == "IPv4")
        #expect(values[equalIPv6] == "IPv6")

        var allLengths: Set<PrefixLength> = []
        for value in 0...32 {
            allLengths.insert(.v4(try #require(IPv4PrefixLength(value))))
        }
        for value in 0...128 {
            allLengths.insert(.v6(try #require(IPv6PrefixLength(value))))
        }
        #expect(allLengths.count == 162)
    }

    @Test
    func concreteDebugDescriptionsIncludeType() throws {
        guard #available(anyAppleOS 26.0, *) else { return }
        let ipv4 = try #require(IPv4PrefixLength(24))
        let ipv6 = try #require(IPv6PrefixLength(24))
        #expect(ipv4.debugDescription == "IPv4PrefixLength(24)")
        #expect(ipv6.debugDescription == "IPv6PrefixLength(24)")
        #expect(IPv4PrefixLength.zero.debugDescription == "IPv4PrefixLength(0)")
        #expect(IPv4PrefixLength.maximum.debugDescription == "IPv4PrefixLength(32)")
        #expect(IPv6PrefixLength.zero.debugDescription == "IPv6PrefixLength(0)")
        #expect(IPv6PrefixLength.maximum.debugDescription == "IPv6PrefixLength(128)")
    }

    private func rawRoundTrip<Value: RawRepresentable>(_ value: Value) -> Value? {
        Value(rawValue: value.rawValue)
    }

    private func parseLosslessly<Value: LosslessStringConvertible>(_: Value.Type, _ text: String) -> Value? {
        Value(text)
    }
}
