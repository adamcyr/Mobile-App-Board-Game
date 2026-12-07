import Foundation
import Testing
@testable import Ludotheque

struct CoverPaletteTests {
    @Test func indexIsStableForAKey() {
        let key = "3F2504E0-4F89-11D3-9A0C-0305E82C3301"
        let first = CoverPalette.index(for: key, count: 6)
        #expect(CoverPalette.index(for: key, count: 6) == first)
        // FNV-1a is deterministic across launches, unlike `hashValue`.
        #expect(CoverPalette.index(for: "", count: 6) == Int(UInt64(0xcbf29ce484222325) % 6))
    }

    @Test func indexStaysInRange() {
        for _ in 0..<200 {
            let index = CoverPalette.index(for: UUID().uuidString, count: CoverPalette.all.count)
            #expect((0..<CoverPalette.all.count).contains(index))
        }
    }

    @Test func spreadsGamesOverSeveralPalettes() {
        let indices = Set((0..<60).map { _ in CoverPalette.index(for: UUID().uuidString, count: CoverPalette.all.count) })
        #expect(indices.count > 1)
    }

    @Test func eachPatternIsUsedOnce() {
        let patterns = CoverPalette.all.map(\.pattern)
        #expect(Set(patterns).count == patterns.count)
        #expect(Set(patterns) == Set(CoverPalette.Pattern.allCases))
    }
}
