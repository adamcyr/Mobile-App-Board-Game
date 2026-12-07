import Testing
@testable import Ludotheque

struct ComplexityTests {
    @Test func clampsOutOfRangeValues() {
        #expect(Complexity(clamping: 0) == .veryEasy)
        #expect(Complexity(clamping: -3) == .veryEasy)
        #expect(Complexity(clamping: 9) == .expert)
        #expect(Complexity(clamping: 3) == .medium)
    }

    @Test func labelsGoFromVeryEasyToExpert() {
        #expect(Complexity.allCases.map(\.label) == ["Très facile", "Facile", "Intermédiaire", "Difficile", "Expert"])
    }
}

struct PlayStyleTests {
    @Test func decodesInCanonicalOrderAndDropsUnknownValues() {
        let decoded = PlayStyle.decode(["solo", "futureStyle", "cooperative", "solo"])
        #expect(decoded == [.cooperative, .solo])
    }
}

struct BoardGameAccessorTests {
    @Test func unknownStatusFallsBackToOwned() {
        let game = BoardGame(name: "Test")
        game.statusRaw = "lostInTheAttic"
        #expect(game.status == .owned)
    }

    @Test func typedAccessorsWriteRawValues() {
        let game = BoardGame(name: "Test")
        game.status = .wishlist
        game.complexity = .expert
        game.playStyles = [.teams, .cooperative]

        #expect(game.statusRaw == "wishlist")
        #expect(game.complexityRaw == 5)
        #expect(game.playStyles == [.cooperative, .teams])
    }
}
