import Testing
@testable import Ludotheque

struct GameFormatterTests {
    @Test func formatsPlayerCount() {
        #expect(GameFormatter.playerCount(min: 1, max: 1) == "1 joueur")
        #expect(GameFormatter.playerCount(min: 2, max: 2) == "2 joueurs")
        #expect(GameFormatter.playerCount(min: 2, max: 4) == "2–4 joueurs")
        #expect(GameFormatter.playerCountAccessibility(min: 2, max: 4) == "De 2 à 4 joueurs")
    }

    @Test func formatsPlayTime() {
        #expect(GameFormatter.playTime(min: 30, max: 30) == "30 min")
        #expect(GameFormatter.playTime(min: 30, max: 45) == "30–45 min")
        #expect(GameFormatter.playTimeAccessibility(min: 30, max: 45) == "De 30 à 45 minutes")
    }

    @Test func formatsBareRanges() {
        #expect(GameFormatter.range(min: 2, max: 4) == "2–4")
        #expect(GameFormatter.range(min: 30, max: 30) == "30")
    }

    @Test func formatsAge() {
        #expect(GameFormatter.minimumAge(8) == "8 ans et +")
    }
}

struct GameStatusFormatterTests {
    @Test func describesOwnedAndWishlistByTheirLabel() {
        #expect(GameFormatter.status(.owned, loanedTo: "Camille") == "Possédé")
        #expect(GameFormatter.status(.wishlist, loanedTo: nil) == "Liste de souhaits")
    }

    @Test func describesLoanWithBorrower() {
        #expect(GameFormatter.status(.loaned, loanedTo: "Camille") == "Prêté à Camille")
        #expect(GameFormatter.status(.loaned, loanedTo: "  ") == "Prêté")
        #expect(GameFormatter.status(.loaned, loanedTo: nil) == "Prêté")
    }
}
