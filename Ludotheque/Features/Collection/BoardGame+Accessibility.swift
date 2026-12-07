extension BoardGame {
    /// Spoken summary of a game in the collection, e.g.
    /// "Les Jardiniers de la Lune, Favori, De 1 à 4 joueurs, De 30 à 45 minutes, Complexité : Facile".
    var accessibilitySummary: String {
        var parts = [name]
        if isFavorite {
            parts.append("Favori")
        }
        parts.append(GameFormatter.playerCountAccessibility(min: minPlayers, max: maxPlayers))
        parts.append(GameFormatter.playTimeAccessibility(min: minPlayTime, max: maxPlayTime))
        parts.append("Complexité : \(complexity.label)")
        if status != .owned {
            parts.append(GameFormatter.status(status, loanedTo: loanedTo))
        }
        return parts.joined(separator: ", ")
    }
}
