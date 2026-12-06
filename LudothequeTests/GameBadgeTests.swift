import Testing
@testable import Ludotheque

struct GameBadgeTests {
    @Test func listsCharacteristicsThenStylesThenMechanics() {
        let game = BoardGame(
            name: "Test",
            minPlayers: 2,
            maxPlayers: 4,
            bestPlayerCount: 3,
            minPlayTime: 30,
            maxPlayTime: 45,
            minAge: 10,
            complexity: .hard,
            playStyles: [.solo, .cooperative],
            mechanics: ["Draft", "Bluff"]
        )

        let badges = GameBadge.badges(for: game)

        #expect(badges.map(\.id) == [
            "players", "best", "time", "age", "complexity",
            "style-cooperative", "style-solo",
            "mechanic-0", "mechanic-1",
        ])
        #expect(badges.map(\.text) == [
            "2–4 joueurs", "Idéal à 3", "30–45 min", "10 ans et +", "Difficile",
            "Coopératif", "Solo",
            "Draft", "Bluff",
        ])
    }

    @Test func omitsBestPlayerCountWhenUnknown() {
        let badges = GameBadge.badges(for: BoardGame(name: "Test"))
        #expect(!badges.contains { $0.id == "best" })
    }

    @Test func everyBadgeHasASpokenLabel() {
        for game in SampleGames.makeAll() {
            for badge in GameBadge.badges(for: game) {
                #expect(!badge.accessibilityLabel.isEmpty)
            }
        }
    }

    @Test func duplicateMechanicsKeepUniqueIDs() {
        let badges = GameBadge.badges(for: BoardGame(name: "Test", mechanics: ["Draft", "Draft"]))
        #expect(Set(badges.map(\.id)).count == badges.count)
    }
}
