/// What the collection screen shows: search text, filter and sort applied to the fetched games.
/// Filtering is done in memory (a personal collection is small).
struct CollectionQuery: Equatable {
    var searchText = ""
    var filter = CollectionFilter()
    var sort: CollectionSort = .name

    /// True when the search or the filter can hide games.
    var isNarrowing: Bool {
        filter.isActive || !CollectionSearch.terms(in: searchText).isEmpty
    }

    func apply(to games: [BoardGame]) -> [BoardGame] {
        let terms = CollectionSearch.terms(in: searchText)
        let kept = games.filter { game in
            filter.matches(game) && CollectionSearch.matches(game, terms: terms)
        }
        return sort.sorted(kept)
    }
}
