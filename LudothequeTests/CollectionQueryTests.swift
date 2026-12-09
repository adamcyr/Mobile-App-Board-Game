import Foundation
import Testing
@testable import Ludotheque

struct CollectionSearchTests {
    @Test func ignoresCaseAccentsAndApostropheStyle() {
        let game = BoardGame(name: "L\u{2019}Île des Mots Dits")
        #expect(CollectionSearch.matches(game, terms: CollectionSearch.terms(in: "l'ile")))
        #expect(CollectionSearch.matches(game, terms: CollectionSearch.terms(in: "MOTS")))
    }

    @Test func searchesPublisherMechanicsAndPlayStyles() {
        let game = BoardGame(name: "Azul", playStyles: [.cooperative], mechanics: ["Placement de tuiles"], publisher: "Plan B")
        #expect(CollectionSearch.matches(game, terms: CollectionSearch.terms(in: "plan b")))
        #expect(CollectionSearch.matches(game, terms: CollectionSearch.terms(in: "tuiles")))
        #expect(CollectionSearch.matches(game, terms: CollectionSearch.terms(in: "cooperatif")))
    }

    @Test func requiresEveryWord() {
        let game = BoardGame(name: "Les Aventuriers du Rail")
        #expect(CollectionSearch.matches(game, terms: CollectionSearch.terms(in: "rail aventuriers")))
        #expect(!CollectionSearch.matches(game, terms: CollectionSearch.terms(in: "rail europe")))
    }

    @Test func blankQueryHasNoTermsAndMatchesEverything() {
        #expect(CollectionSearch.terms(in: "   ").isEmpty)
        #expect(CollectionSearch.matches(BoardGame(name: "Azul"), terms: []))
    }
}

struct CollectionFilterTests {
    @Test func emptyFilterIsInactiveAndKeepsEverything() {
        let filter = CollectionFilter()
        #expect(!filter.isActive)
        #expect(filter.activeCount == 0)
        #expect(filter.matches(BoardGame(name: "Azul")))
    }

    @Test func countsActiveCriteria() {
        let filter = CollectionFilter(playerCount: 2, complexities: [.easy, .medium], favoritesOnly: true)
        #expect(filter.activeCount == 3)
        #expect(filter.isActive)
    }

    @Test func playerCountMustBeWithinTheGameRange() {
        let game = BoardGame(name: "Test", minPlayers: 2, maxPlayers: 4)
        #expect(CollectionFilter(playerCount: 2).matches(game))
        #expect(CollectionFilter(playerCount: 4).matches(game))
        #expect(!CollectionFilter(playerCount: 1).matches(game))
        #expect(!CollectionFilter(playerCount: 5).matches(game))
    }

    @Test func availableTimeKeepsGamesWhoseMinimumFits() {
        let game = BoardGame(name: "Test", minPlayTime: 30, maxPlayTime: 60)
        #expect(CollectionFilter(availableTime: 30).matches(game))
        #expect(!CollectionFilter(availableTime: 15).matches(game))
    }

    @Test func complexityStatusAndFavorites() {
        let game = BoardGame(name: "Test", complexity: .hard, status: .wishlist, isFavorite: false)
        #expect(CollectionFilter(complexities: [.hard, .expert]).matches(game))
        #expect(!CollectionFilter(complexities: [.easy]).matches(game))
        #expect(CollectionFilter(statuses: [.wishlist]).matches(game))
        #expect(!CollectionFilter(statuses: [.owned, .loaned]).matches(game))
        #expect(!CollectionFilter(favoritesOnly: true).matches(game))
    }

    @Test func playStylesMatchAnySelectedStyle() {
        let game = BoardGame(name: "Test", playStyles: [.cooperative, .solo])
        #expect(CollectionFilter(playStyles: [.solo, .teams]).matches(game))
        #expect(!CollectionFilter(playStyles: [.competitive]).matches(game))
        #expect(!CollectionFilter(playStyles: [.solo]).matches(BoardGame(name: "Sans style")))
    }
}

struct CollectionSortTests {
    private let reference = Date(timeIntervalSinceReferenceDate: 800_000_000)

    @Test func sortsByNameIgnoringCaseAndAccents() {
        let games = ["zombicide", "Écho", "azul", "Dune"].map { BoardGame(name: $0) }
        #expect(CollectionSort.name.sorted(games).map(\.name) == ["azul", "Dune", "Écho", "zombicide"])
    }

    @Test func sortsMostRecentlyAddedFirst() {
        let games = [
            BoardGame(name: "Ancien", dateAdded: reference),
            BoardGame(name: "Récent", dateAdded: reference.addingTimeInterval(3600)),
        ]
        #expect(CollectionSort.recentlyAdded.sorted(games).map(\.name) == ["Récent", "Ancien"])
    }

    @Test func sortsShortestFirstThenByName() {
        let games = [
            BoardGame(name: "Long", minPlayTime: 60, maxPlayTime: 120),
            BoardGame(name: "B court", minPlayTime: 15, maxPlayTime: 30),
            BoardGame(name: "Moyen", minPlayTime: 15, maxPlayTime: 45),
            BoardGame(name: "A court", minPlayTime: 15, maxPlayTime: 30),
        ]
        #expect(CollectionSort.playTime.sorted(games).map(\.name) == ["A court", "B court", "Moyen", "Long"])
    }

    @Test func sortsSimplestFirst() {
        let games = [
            BoardGame(name: "Expert", complexity: .expert),
            BoardGame(name: "Facile", complexity: .easy),
            BoardGame(name: "Moyen", complexity: .medium),
        ]
        #expect(CollectionSort.complexity.sorted(games).map(\.name) == ["Facile", "Moyen", "Expert"])
    }
}

struct CollectionQueryTests {
    @Test func appliesSearchFilterAndSortTogether() {
        let games = [
            BoardGame(name: "Zoo coop", minPlayers: 1, maxPlayers: 4, playStyles: [.cooperative]),
            BoardGame(name: "Arche coop", minPlayers: 2, maxPlayers: 5, playStyles: [.cooperative]),
            BoardGame(name: "Duel coop", minPlayers: 2, maxPlayers: 2, playStyles: [.cooperative]),
            BoardGame(name: "Bataille", minPlayers: 2, maxPlayers: 4, playStyles: [.competitive]),
        ]
        let query = CollectionQuery(searchText: "coop", filter: CollectionFilter(playerCount: 4), sort: .name)

        #expect(query.apply(to: games).map(\.name) == ["Arche coop", "Zoo coop"])
        #expect(query.isNarrowing)
    }

    @Test func defaultQueryKeepsEverythingSortedByName() {
        let games = ["Cascadia", "Azul", "Brass"].map { BoardGame(name: $0) }
        let query = CollectionQuery()

        #expect(query.apply(to: games).map(\.name) == ["Azul", "Brass", "Cascadia"])
        #expect(!query.isNarrowing)
    }
}
