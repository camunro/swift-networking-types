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

// Freeze the IPv4 and IPv6 case set while retaining family-specific values.
/// A validated prefix length that retains its IPv4 or IPv6 family.
///
/// Use this type when an API accepts prefix lengths from either address family.
/// Each case contains a validated ``IPv4PrefixLength`` or ``IPv6PrefixLength``.
/// The family is part of the value's identity: an IPv4 prefix length of 24 and
/// an IPv6 prefix length of 24 are distinct values.
///
/// Prefix lengths are also useful as separately encoded length bounds. For example,
/// a route origin authorization can include an optional `maxLength` field
/// ([RFC 9582, Section 4.3.2.2](https://www.rfc-editor.org/rfc/rfc9582.html#section-4.3.2.2)).
/// This type validates the family-specific range. The containing model must enforce
/// relationships with other fields, such as `maxLength` being at least the associated
/// prefix's length.
///
/// A prefix length does not contain address bits and cannot identify a network by
/// itself. The ``rawValue``, ``intValue``, and ``description`` projections omit the
/// family and cannot reconstruct the complete value on their own. Use ``ipv4`` or
/// ``ipv6`` to extract a matching concrete type, or ``debugDescription`` to display
/// the family with the length.
@available(anyAppleOS 26.0, *)
@frozen
public enum PrefixLength: Sendable, Hashable {
    /// An IPv4 prefix length, inclusively between 0 and 32.
    case v4(IPv4PrefixLength)

    /// An IPv6 prefix length, inclusively between 0 and 128.
    case v6(IPv6PrefixLength)

    /// The IPv4 prefix length, or `nil` if this value stores an IPv6 prefix length.
    public var ipv4: IPv4PrefixLength? {
        switch self {
        case .v4(let prefixLength):
            return prefixLength
        case .v6:
            return nil
        }
    }

    /// The IPv6 prefix length, or `nil` if this value stores an IPv4 prefix length.
    public var ipv6: IPv6PrefixLength? {
        switch self {
        case .v4:
            return nil
        case .v6(let prefixLength):
            return prefixLength
        }
    }

    /// The validated prefix length as a `UInt8`, omitting the address family.
    ///
    /// This property alone is insufficient to reconstruct a `PrefixLength`.
    public var rawValue: UInt8 {
        switch self {
        case .v4(let prefixLength):
            return prefixLength.rawValue
        case .v6(let prefixLength):
            return prefixLength.rawValue
        }
    }

    /// The prefix length as an `Int`, omitting the address family.
    public var intValue: Int {
        Int(self.rawValue)
    }
}

@available(anyAppleOS 26.0, *)
extension PrefixLength: CustomStringConvertible {
    /// Decimal text without a slash or leading zeros, omitting the address family.
    ///
    /// For example, both IPv4 and IPv6 prefix lengths of 24 are represented as `"24"`.
    /// Use `debugDescription` when the family should be included.
    public var description: String {
        self.rawValue.description
    }
}

@available(anyAppleOS 26.0, *)
extension PrefixLength: CustomDebugStringConvertible {
    /// A representation that includes the family, such as `"PrefixLength.v4(IPv4PrefixLength(24))"`.
    public var debugDescription: String {
        switch self {
        case .v4(let prefixLength):
            return "PrefixLength.v4(\(prefixLength.debugDescription))"
        case .v6(let prefixLength):
            return "PrefixLength.v6(\(prefixLength.debugDescription))"
        }
    }
}
