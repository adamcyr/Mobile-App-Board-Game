/// A secondary trait of a game shown as a chip on the game sheet:
/// best player count, play styles and mechanics. Key numbers are `GameStat` tiles.
struct GameBadge: Identifiable, Equatable {
    enum Kind {
        case highlight
        case playStyle
        case mechanic
    }

    let id: String
    let text: String
    let systemImage: String?
    let accessibilityLabel: String
    let kind: Kind

    /// Chips for a game, in display order: best player count, play styles, then mechanics.
    static func badges(for game: BoardGame) -> [GameBadge] {
        var badges: [GameBadge] = []

        if let best = game.bestPlayerCount {
            badges.append(GameBadge(
                id: "best",
                text: "Idéal à \(best)",
                systemImage: "star.fill",
                accessibilityLabel: "Idéal à \(best) joueurs",
                kind: .highlight
            ))
        }

        badges += game.playStyles.map { style in
            GameBadge(
                id: "style-\(style.rawValue)",
                text: style.label,
                systemImage: style.systemImage,
                accessibilityLabel: "Style : \(style.label)",
                kind: .playStyle
            )
        }

        badges += game.mechanics.enumerated().map { index, mechanic in
            GameBadge(
                id: "mechanic-\(index)",
                text: mechanic,
                systemImage: nil,
                accessibilityLabel: "Mécanique : \(mechanic)",
                kind: .mechanic
            )
        }

        return badges
    }
}
