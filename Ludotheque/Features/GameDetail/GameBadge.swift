/// A characteristic of a game shown as a visual badge on the game sheet.
struct GameBadge: Identifiable, Equatable {
    enum Kind {
        case characteristic
        case playStyle
        case mechanic
    }

    let id: String
    let text: String
    let systemImage: String?
    let accessibilityLabel: String
    let kind: Kind

    /// Badges for a game, in display order: characteristics, play styles, then mechanics.
    static func badges(for game: BoardGame) -> [GameBadge] {
        var badges: [GameBadge] = [
            GameBadge(
                id: "players",
                text: GameFormatter.playerCount(min: game.minPlayers, max: game.maxPlayers),
                systemImage: "person.2.fill",
                accessibilityLabel: GameFormatter.playerCountAccessibility(min: game.minPlayers, max: game.maxPlayers),
                kind: .characteristic
            ),
        ]

        if let best = game.bestPlayerCount {
            badges.append(GameBadge(
                id: "best",
                text: "Idéal à \(best)",
                systemImage: "star.fill",
                accessibilityLabel: "Idéal à \(best) joueurs",
                kind: .characteristic
            ))
        }

        badges += [
            GameBadge(
                id: "time",
                text: GameFormatter.playTime(min: game.minPlayTime, max: game.maxPlayTime),
                systemImage: "clock.fill",
                accessibilityLabel: GameFormatter.playTimeAccessibility(min: game.minPlayTime, max: game.maxPlayTime),
                kind: .characteristic
            ),
            GameBadge(
                id: "age",
                text: GameFormatter.minimumAge(game.minAge),
                systemImage: "birthday.cake.fill",
                accessibilityLabel: GameFormatter.minimumAgeAccessibility(game.minAge),
                kind: .characteristic
            ),
            GameBadge(
                id: "complexity",
                text: game.complexity.label,
                systemImage: "brain.head.profile",
                accessibilityLabel: "Complexité : \(game.complexity.label)",
                kind: .characteristic
            ),
        ]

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
