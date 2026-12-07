import SwiftUI

/// Colors and pattern of a generated cover, used when a game has no photo.
/// Each game gets a stable palette derived from its `id`, which also tints its game sheet.
struct CoverPalette {
    enum Pattern: CaseIterable {
        case moon, diamonds, lanterns, band, bubbles, planet
    }

    let background: Color
    let shape: Color
    /// Text color that stays readable on `background`.
    let text: Color
    let pattern: Pattern

    static let all: [CoverPalette] = [
        CoverPalette(background: Color(hex: 0x24275E), shape: Color(hex: 0xFFD84D), text: .white, pattern: .moon),
        CoverPalette(background: Color(hex: 0xFFB020), shape: Color(hex: 0x8A3B12), text: Color(hex: 0x2A1400), pattern: .diamonds),
        CoverPalette(background: Color(hex: 0xE4386B), shape: Color(hex: 0xFFE3A3), text: .white, pattern: .lanterns),
        CoverPalette(background: Color(hex: 0x00806D), shape: Color(hex: 0x0B3D3A), text: .white, pattern: .band),
        CoverPalette(background: Color(hex: 0x0A5BD6), shape: Color(hex: 0x7FD3FF), text: .white, pattern: .bubbles),
        CoverPalette(background: Color(hex: 0x6C4BFF), shape: Color(hex: 0x00E0B8), text: .white, pattern: .planet),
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
