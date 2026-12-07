import Testing
@testable import Ludotheque

struct GameBadgeTests {
    @Test func listsBestPlayerCountThenStylesThenMechanics() {
        let game = BoardGame(
            name: "Test",
            bestPlayerCount: 3,
            playStyles: [.solo, .cooperative],
            mechanics: ["Draft", "Bluff"]
        )

        let badges = GameBadge.badges(for: game)

        #expect(badges.map(\.id) == ["best", "style-cooperative", "style-solo", "mechanic-0", "mechanic-1"])
        #expect(badges.map(\.text) == ["Idéal à 3", "Coopératif", "Solo", "Draft", "Bluff"])
        #expect(badges.map(\.kind) == [.highlight, .playStyle, .playStyle, .mechanic, .mechanic])
    }

    @Test func isEmptyWithoutBestCountStylesOrMechanics() {
        #expect(GameBadge.badges(for: BoardGame(name: "Test")).isEmpty)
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
