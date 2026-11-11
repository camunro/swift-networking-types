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

/// The decimal grammar shared by both address families; callers validate the family range.
internal enum PrefixLengthTextParser {
    internal static func parse(_ description: String) -> UInt8? {
        var value: UInt16 = 0
        var digitCount = 0
        for byte in description.utf8 {
            // Reject padding and cap the digit count before arithmetic can overflow.
            guard
                byte >= UInt8(ascii: "0"),
                byte <= UInt8(ascii: "9"),
                digitCount < 3,
                digitCount == 0 || value != 0
            else {
                return nil
            }
            value = value * 10 + UInt16(byte - UInt8(ascii: "0"))
            digitCount += 1
        }
        guard digitCount > 0 else {
            return nil
        }
        return UInt8(exactly: value)
    }
}
