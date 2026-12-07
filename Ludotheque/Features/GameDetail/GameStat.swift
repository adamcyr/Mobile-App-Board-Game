/// A key number of a game, shown as a tile on the game sheet (players, time, age).
/// Complexity has its own tile, drawn with pips.
struct GameStat: Identifiable, Equatable {
    let id: String
    let value: String
    let unit: String
    let systemImage: String
    let accessibilityLabel: String

    static func stats(for game: BoardGame) -> [GameStat] {
        [
            GameStat(
                id: "players",
                value: GameFormatter.range(min: game.minPlayers, max: game.maxPlayers),
                unit: GameFormatter.playerUnit(max: game.maxPlayers),
                systemImage: "person.2.fill",
                accessibilityLabel: GameFormatter.playerCountAccessibility(min: game.minPlayers, max: game.maxPlayers)
            ),
            GameStat(
                id: "time",
                value: GameFormatter.range(min: game.minPlayTime, max: game.maxPlayTime),
                unit: "minutes",
                systemImage: "clock.fill",
                accessibilityLabel: GameFormatter.playTimeAccessibility(min: game.minPlayTime, max: game.maxPlayTime)
            ),
            GameStat(
                id: "age",
                value: "\(game.minAge)+",
                unit: "ans",
                systemImage: "birthday.cake.fill",
                accessibilityLabel: GameFormatter.minimumAgeAccessibility(game.minAge)
            ),
        ]
    }
}
