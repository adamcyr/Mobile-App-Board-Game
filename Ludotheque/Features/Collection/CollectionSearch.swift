import Foundation

/// Free-text search over a game's name, publisher, mechanics and play styles.
/// Case, accents and apostrophe style are ignored; every word typed must match.
enum CollectionSearch {
    static func normalized(_ text: String) -> String {
        text
            .replacingOccurrences(of: "\u{2019}", with: "'")
            .folding(options: [.caseInsensitive, .diacriticInsensitive, .widthInsensitive], locale: Locale(identifier: "fr_FR"))
    }

    /// The normalized words of a query; empty when the query is blank.
    static func terms(in query: String) -> [String] {
        normalized(query)
            .split(whereSeparator: \.isWhitespace)
            .map(String.init)
    }

    static func matches(_ game: BoardGame, terms: [String]) -> Bool {
        guard !terms.isEmpty else { return true }
        let fields = [game.name, game.publisher ?? ""] + game.mechanics + game.playStyles.map(\.label)
        let haystack = normalized(fields.joined(separator: " "))
        return terms.allSatisfy { haystack.contains($0) }
    }
}
