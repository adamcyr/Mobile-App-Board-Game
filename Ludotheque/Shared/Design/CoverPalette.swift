import SwiftUI

/// Colors of a generated cover, used when a game has no photo.
/// Each game gets a stable palette derived from its `id`, which also tints its setup progress card.
/// Deep, slightly muted colors so generated covers sit quietly next to real box photos.
struct CoverPalette {
    let background: Color
    /// Accent for the cover's frame and rule, and the progress bar.
    let shape: Color
    /// Text color that stays readable on `background`.
    let text: Color

    static let all: [CoverPalette] = [
        CoverPalette(background: Color(hex: 0x1F2A44), shape: Color(hex: 0xE9C46A), text: .white),
        CoverPalette(background: Color(hex: 0x2D4A3E), shape: Color(hex: 0xC9D6A3), text: .white),
        CoverPalette(background: Color(hex: 0x8C3B2E), shape: Color(hex: 0xF2C6A0), text: .white),
        CoverPalette(background: Color(hex: 0x4A2C4F), shape: Color(hex: 0xE7B7C8), text: .white),
        CoverPalette(background: Color(hex: 0x1E5A73), shape: Color(hex: 0xA8DADC), text: .white),
        CoverPalette(background: Color(hex: 0xD9A441), shape: Color(hex: 0x5A3E12), text: Color(hex: 0x2B1D05)),
        CoverPalette(background: Color(hex: 0xA3B18A), shape: Color(hex: 0x344E41), text: Color(hex: 0x1B261F)),
        CoverPalette(background: Color(hex: 0x3D405B), shape: Color(hex: 0xF4A261), text: .white),
    ]

    static func forSeed(_ seed: UUID) -> CoverPalette {
        all[index(for: seed.uuidString, count: all.count)]
    }

    /// Stable index in `0..<count` for a key. Uses FNV-1a: unlike `hashValue`,
    /// the result does not change between launches.
    static func index(for key: String, count: Int) -> Int {
        precondition(count > 0, "count must be positive")
        var hash: UInt64 = 0xcbf29ce484222325
        for byte in key.utf8 {
            hash ^= UInt64(byte)
            hash = hash &* 0x100000001b3
        }
        return Int(hash % UInt64(count))
    }
}

extension BoardGame {
    var coverPalette: CoverPalette {
        CoverPalette.forSeed(id)
    }
}
