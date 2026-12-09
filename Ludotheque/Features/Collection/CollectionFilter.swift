/// The characteristics the collection can be narrowed by. An empty selection keeps every game.
/// Plain value type so it can be reused by the planned "What do we play tonight?" suggestion.
struct CollectionFilter: Equatable {
    static let playerCountOptions = Array(1...10)
    static let availableTimeOptions = [15, 30, 45, 60, 90, 120]

    /// Keeps games playable with exactly this many players.
    var playerCount: Int?
    /// Keeps games whose minimum play time fits in this many minutes.
    var availableTime: Int?
    var complexities: Set<Complexity> = []
    /// Keeps games having at least one of these styles.
    var playStyles: Set<PlayStyle> = []
    var statuses: Set<GameStatus> = []
    var favoritesOnly = false

    /// Number of criteria currently narrowing the collection.
    var activeCount: Int {
        [
            playerCount != nil,
            availableTime != nil,
            !complexities.isEmpty,
            !playStyles.isEmpty,
            !statuses.isEmpty,
            favoritesOnly,
        ].filter { $0 }.count
    }

    var isActive: Bool { activeCount > 0 }

    func matches(_ game: BoardGame) -> Bool {
        if let playerCount, playerCount < game.minPlayers || playerCount > game.maxPlayers {
            return false
        }
        if let availableTime, game.minPlayTime > availableTime {
            return false
        }
        if !complexities.isEmpty, !complexities.contains(game.complexity) {
            return false
        }
        if !playStyles.isEmpty, playStyles.isDisjoint(with: game.playStyles) {
            return false
        }
        if !statuses.isEmpty, !statuses.contains(game.status) {
            return false
        }
        if favoritesOnly, !game.isFavorite {
            return false
        }
        return true
    }
}
