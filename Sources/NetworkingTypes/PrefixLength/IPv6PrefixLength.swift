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

/// A validated number of leading bits in an IPv6 prefix.
///
/// The value is in `0...128` and specifies how many leading bits of an IPv6
/// address form a prefix, as described in
/// [RFC 4291, Section 2.3](https://www.rfc-editor.org/rfc/rfc4291.html#section-2.3).
///
/// Use this type for prefix-length parameters and length bounds in IPv6 APIs.
/// It validates the family-specific range and distinguishes these values from
/// ``IPv4PrefixLength``. The failable initializers reject out-of-range values.
///
/// A prefix length does not contain address bits and cannot identify a network
/// by itself. When combined with address bits, a prefix length of zero describes
/// the entire IPv6 address space, and a length of 128 describes a single address.
@available(anyAppleOS 26.0, *)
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
    ///
    /// Use this projection for shifts, counts, and other operations that take
    /// Swift's default integer type.
    public var intValue: Int {
        Int(self.rawValue)
    }
}

@available(anyAppleOS 26.0, *)
extension IPv6PrefixLength {
    /// The prefix length zero, written `/0` in CIDR notation.
    ///
    /// No address bits are fixed by a prefix of this length, so it covers the
    /// entire IPv6 address space.
    public static var zero: Self {
        Self(rawValue: 0)!
    }

    /// The maximum IPv6 prefix length, written `/128` in CIDR notation.
    ///
    /// All 128 address bits are fixed by a prefix of this length, so it identifies
    /// a single address when combined with those bits.
    public static var maximum: Self {
        Self(rawValue: 128)!
    }
}

@available(anyAppleOS 26.0, *)
extension IPv6PrefixLength: Comparable {
    /// Orders shorter prefix lengths before longer prefix lengths.
    public static func < (lhs: Self, rhs: Self) -> Bool {
        lhs.rawValue < rhs.rawValue
    }
}

@available(anyAppleOS 26.0, *)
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

@available(anyAppleOS 26.0, *)
extension IPv6PrefixLength: CustomDebugStringConvertible {
    /// A representation that includes the type, such as `"IPv6PrefixLength(64)"`.
    public var debugDescription: String {
        "IPv6PrefixLength(\(self.description))"
    }
}
