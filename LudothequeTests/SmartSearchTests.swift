import Testing
@testable import Ludotheque

struct SmartSearchParserTests {
    private func parse(_ text: String) -> SmartSearchInterpretation {
        SmartSearchParser.parse(text)
    }

    @Test func understandsAQuickCoopGameForFive() {
        let result = parse("un jeu coop rapide pour 5")
        #expect(result.filter.playerCount == 5)
        #expect(result.filter.availableTime == 30)
        #expect(result.filter.playStyles == [.cooperative])
        #expect(result.keywords.isEmpty)
        #expect(result.engine == .builtIn)
    }

    @Test func understandsPlayerCounts() {
        #expect(parse("jeu à deux").filter.playerCount == 2)
        #expect(parse("pour 6 joueurs").filter.playerCount == 6)
        #expect(parse("quatre personnes").filter.playerCount == 4)
        #expect(parse("un jeu en duo").filter.playerCount == 2)
        #expect(parse("je joue seul").filter.playerCount == 1)
        #expect(parse("un joueur").filter.playerCount == 1)
        #expect(parse("un jeu").filter.playerCount == nil)
    }

    @Test(arguments: [
        ("moins de 45 minutes", 45),
        ("en 20 min", 20),
        ("30min max", 30),
        ("1h30", 90),
        ("2h", 120),
        ("1 h 15", 75),
        ("une heure", 60),
        ("une heure et demie", 90),
        ("une demi-heure", 30),
        ("pas trop long", 60),
        ("quelque chose de court", 30),
    ])
    func understandsDurations(text: String, minutes: Int) {
        #expect(parse(text).filter.availableTime == minutes)
    }

    @Test func keepsTheShortestDuration() {
        #expect(parse("rapide, 20 minutes").filter.availableTime == 20)
    }

    @Test func understandsComplexity() {
        #expect(parse("jeu facile").filter.complexities == [.veryEasy, .easy])
        #expect(parse("très facile").filter.complexities == [.veryEasy])
        #expect(parse("un gros jeu difficile").filter.complexities == [.hard, .expert])
        #expect(parse("niveau intermédiaire").filter.complexities == [.medium])
        #expect(parse("pour experts").filter.complexities == [.expert])
    }

    @Test func understandsPlayStyles() {
        #expect(parse("semi-coopératif").filter.playStyles == [.semiCooperative])
        #expect(parse("en équipes").filter.playStyles == [.teams])
        #expect(parse("compétitif").filter.playStyles == [.competitive])
        #expect(parse("en solo").filter.playStyles == [.solo])
    }

    @Test func understandsFavoritesAndStatus() {
        let favorites = parse("mes favoris")
        #expect(favorites.filter.favoritesOnly)
        #expect(parse("ma liste de souhaits").filter.statuses == [.wishlist])
        #expect(parse("les jeux prêtés").filter.statuses == [.loaned])
    }

    @Test func keepsOtherWordsAsKeywords() {
        let result = parse("Un jeu de bluff pour 6 joueurs")
        #expect(result.filter.playerCount == 6)
        #expect(result.keywords == ["bluff"])
    }

    @Test func detectsSentences() {
        #expect(SmartSearchParser.isSentence("coop pour 4"))
        #expect(!SmartSearchParser.isSentence("Azul"))
        #expect(!SmartSearchParser.isSentence("   "))
    }
}

struct SmartSearchInterpretationTests {
    @Test func dropsKeywordsThatMatchNoGame() {
        let games = [
            BoardGame(name: "Skull", minPlayers: 3, maxPlayers: 6, mechanics: ["Bluff"]),
            BoardGame(name: "Azul", minPlayers: 2, maxPlayers: 4),
        ]
        var interpretation = SmartSearchInterpretation()
        interpretation.keywords = ["bluff", "ambiance"]

        let resolved = interpretation.resolved(against: games)

        #expect(resolved.keywords == ["bluff"])
        #expect(resolved.ignoredKeywords == ["ambiance"])
    }

    @Test func dropsAllKeywordsWhenTogetherTheyMatchNothing() {
        let games = [
            BoardGame(name: "Skull", mechanics: ["Bluff"]),
            BoardGame(name: "Azul", mechanics: ["Placement de tuiles"]),
        ]
        var interpretation = SmartSearchInterpretation()
        interpretation.keywords = ["bluff", "tuiles"]

        let resolved = interpretation.resolved(against: games)

        #expect(resolved.keywords.isEmpty)
        #expect(resolved.ignoredKeywords == ["bluff", "tuiles"])
    }

    @Test func onlyKeepsKeywordsMatchingWithinTheFilter() {
        let games = [BoardGame(name: "Skull", minPlayers: 3, maxPlayers: 6, mechanics: ["Bluff"])]
        var interpretation = SmartSearchInterpretation()
        interpretation.filter.playerCount = 2
        interpretation.keywords = ["bluff"]

        #expect(interpretation.resolved(against: games).ignoredKeywords == ["bluff"])
    }

    @Test func describesTheCriteria() {
        var interpretation = SmartSearchInterpretation()
        interpretation.filter = CollectionFilter(
            playerCount: 5,
            availableTime: 30,
            complexities: [.easy, .veryEasy],
            playStyles: [.cooperative],
            favoritesOnly: true
        )
        interpretation.keywords = ["pirates"]

        #expect(interpretation.criteria == [
            "5 joueurs", "30 min max", "Très facile ou facile", "Coopératif", "Favoris", "« pirates »",
        ])
        #expect(interpretation.searchText == "pirates")
        #expect(!interpretation.isEmpty)
        #expect(SmartSearchInterpretation().isEmpty)
    }

    @Test func pickerOptionsIncludeAnUnlistedValue() {
        #expect(CollectionFilterSheet.options([15, 30, 45], including: 40) == [15, 30, 40, 45])
        #expect(CollectionFilterSheet.options([15, 30], including: 30) == [15, 30])
        #expect(CollectionFilterSheet.options([15, 30], including: nil) == [15, 30])
    }
}
