# swift-networking-types

## Prefix lengths

The package requires Swift 6.4 or later. These prefix-length types require
Apple OS 26 or later on Apple platforms.

`IPv4PrefixLength` and `IPv6PrefixLength` represent validated lengths in `0...32`
and `0...128`, respectively. Their failable initializers accept a `UInt8` raw value,
an `Int`, or decimal text without a slash. Invalid values return `nil`.

```swift
import NetworkingTypes

if #available(anyAppleOS 26.0, *),
    let ipv4 = IPv4PrefixLength(24),
    let ipv6 = IPv6PrefixLength("64")
{
    let lengths: [PrefixLength] = [.v4(ipv4), .v6(ipv6)]
    for length in lengths {
        print(length.debugDescription)
        // PrefixLength.v4(IPv4PrefixLength(24)), then PrefixLength.v6(IPv6PrefixLength(64))
    }
}
```

Text uses unpadded ASCII decimal digits: `"0"`, `"24"`, and `"128"` are valid
spellings when they fit the family. Signs, whitespace, leading zeros, and a slash
are rejected. Both concrete types provide `.zero`, `.maximum`, and numeric ordering.

`PrefixLength` preserves the family in its enum case and equality. Its `ipv4` and
`ipv6` properties extract the matching concrete type. Its `rawValue`, `intValue`,
and `description` properties omit the family; `debugDescription` includes it.
The enum has no family-guessing initializer or cross-family ordering.
