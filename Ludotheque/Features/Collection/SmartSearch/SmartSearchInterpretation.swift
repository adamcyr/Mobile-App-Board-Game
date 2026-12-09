/// Which engine understood a smart search request.
enum SmartSearchEngine: Equatable {
    /// Apple's on-device language model (Foundation Models, iOS 26+, Apple Intelligence).
    case appleIntelligence
    /// `SmartSearchParser`, the French rules built into the app.
    case builtIn

    var label: String {
        switch self {
        case .appleIntelligence: "Apple Intelligence"
        case .builtIn: "Analyseur intégré"
        }
    }
}

/// A request in plain French ("un jeu coop rapide pour 5") turned into collection criteria.
struct SmartSearchInterpretation: Equatable {
    var filter = CollectionFilter()
    /// Words to match against names, publishers and mechanics, e.g. "bluff".
    var keywords: [String] = []
    /// Keywords dropped because no game matched them.
    var ignoredKeywords: [String] = []
    var engine: SmartSearchEngine = .builtIn

    var isEmpty: Bool {
        !filter.isActive && keywords.isEmpty
    }

    /// The keywords as the collection's search text.
    var searchText: String {
        keywords.joined(separator: " ")
    }

    /// Keeps only the keywords that match at least one game within the filter, and drops them all
    /// if together they match nothing: a word like "ambiance" should not empty the results.
    func resolved(against games: [BoardGame]) -> SmartSearchInterpretation {
        guard !keywords.isEmpty else { return self }
        let candidates = games.filter { filter.matches($0) }
        var kept: [String] = []
        var ignored = ignoredKeywords
        for keyword in keywords {
            let terms = CollectionSearch.terms(in: keyword)
            if candidates.contains(where: { CollectionSearch.matches($0, terms: terms) }) {
                kept.append(keyword)
            } else {
                ignored.append(keyword)
            }
        }
        let allTerms = CollectionSearch.terms(in: kept.joined(separator: " "))
        if !kept.isEmpty, !candidates.contains(where: { CollectionSearch.matches($0, terms: allTerms) }) {
            ignored += kept
            kept = []
        }
        var result = self
        result.keywords = kept
        result.ignoredKeywords = ignored
        return result
    }

    /// Short descriptions of what was understood, e.g. ["5 joueurs", "30 min max", "Coopératif"].
    var criteria: [String] {
        var items: [String] = []
        if let count = filter.playerCount {
            items.append(GameFormatter.playerCount(min: count, max: count))
        }
        if let minutes = filter.availableTime {
            items.append("\(minutes) min max")
        }
        let complexities = Complexity.allCases.filter { filter.complexities.contains($0) }.map(\.label)
        if !complexities.isEmpty {
            items.append(Self.alternatives(complexities))
        }
        let styles = PlayStyle.allCases.filter { filter.playStyles.contains($0) }.map(\.label)
        if !styles.isEmpty {
            items.append(Self.alternatives(styles))
        }
        let statuses = GameStatus.allCases.filter { filter.statuses.contains($0) }.map(\.label)
        if !statuses.isEmpty {
            items.append(Self.alternatives(statuses))
        }
        if filter.favoritesOnly {
            items.append("Favoris")
        }
        items += keywords.map { "« \($0) »" }
        return items
    }

    /// "Très facile ou facile"
    private static func alternatives(_ labels: [String]) -> String {
        labels.enumerated()
            .map { index, label in index == 0 ? label : label.lowercased() }
            .joined(separator: " ou ")
    }
}
