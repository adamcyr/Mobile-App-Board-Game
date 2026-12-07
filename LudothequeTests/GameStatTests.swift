import Testing
@testable import Ludotheque

struct GameStatTests {
    @Test func showsPlayersTimeAndAge() {
        let game = BoardGame(name: "Test", minPlayers: 2, maxPlayers: 4, minPlayTime: 30, maxPlayTime: 45, minAge: 10)

        let stats = GameStat.stats(for: game)

        #expect(stats.map(\.id) == ["players", "time", "age"])
        #expect(stats.map(\.value) == ["2–4", "30–45", "10+"])
        #expect(stats.map(\.unit) == ["joueurs", "minutes", "ans"])
        #expect(stats.map(\.accessibilityLabel) == ["De 2 à 4 joueurs", "De 30 à 45 minutes", "À partir de 10 ans"])
    }

    @Test func collapsesEqualBoundsAndUsesSingularForOnePlayer() {
        let game = BoardGame(name: "Test", minPlayers: 1, maxPlayers: 1, minPlayTime: 20, maxPlayTime: 20)

        let stats = GameStat.stats(for: game)

        #expect(stats[0].value == "1")
        #expect(stats[0].unit == "joueur")
        #expect(stats[1].value == "20")
    }
}
