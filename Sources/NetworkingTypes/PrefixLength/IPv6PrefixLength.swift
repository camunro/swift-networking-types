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

/// The number of leading prefix bits in an IPv6 address, inclusively between 0 and 128.
///
/// A prefix length describes a boundary within an address. It does not identify a network
/// without the corresponding address bits. Zero includes the entire IPv6 address space;
/// 128 identifies a single address when combined with those bits.
public struct IPv6PrefixLength: Sendable, Hashable, RawRepresentable {
    /// The validated prefix length, inclusively between 0 and 128.
    public let rawValue: UInt8

    /// Creates a prefix length from an unsigned integer, returning `nil` for values above 128.
    public init?(rawValue: UInt8) {
        guard rawValue <= 128 else {
            return nil
        }
        self.rawValue = rawValue
    }

    /// Creates a prefix length from an integer, returning `nil` for values outside `0...128`.
    public init?(_ value: Int) {
        guard let rawValue = UInt8(exactly: value) else {
            return nil
        }
        self.init(rawValue: rawValue)
    }

    /// The prefix length as an `Int`.
    public var intValue: Int {
        Int(self.rawValue)
    }
}

extension IPv6PrefixLength {
    /// The prefix length zero, written `/0` in CIDR notation.
    public static var zero: Self {
        Self(rawValue: 0)!
    }

    /// The maximum IPv6 prefix length, written `/128` in CIDR notation.
    public static var maximum: Self {
        Self(rawValue: 128)!
    }
}

extension IPv6PrefixLength: Comparable {
    /// Orders shorter prefix lengths before longer prefix lengths.
    public static func < (lhs: Self, rhs: Self) -> Bool {
        lhs.rawValue < rhs.rawValue
    }
}

extension IPv6PrefixLength: LosslessStringConvertible {
    /// Decimal text without a slash or leading zeros, such as `"64"`.
    public var description: String {
        self.rawValue.description
    }

    /// Creates a prefix length from decimal text without a slash.
    ///
    /// Accepts `"0"` or unpadded ASCII decimal digits beginning with `1...9`, with a value
    /// of at most 128. Returns `nil` for all other input, including signs and whitespace.
    public init?(_ description: String) {
        guard let rawValue = PrefixLengthTextParser.parse(description) else {
            return nil
        }
        self.init(rawValue: rawValue)
    }
}

extension IPv6PrefixLength: CustomDebugStringConvertible {
    /// A representation that includes the type, such as `"IPv6PrefixLength(64)"`.
    public var debugDescription: String {
        "IPv6PrefixLength(\(self.description))"
    }
}
