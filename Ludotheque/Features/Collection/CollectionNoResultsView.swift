import SwiftUI

/// Shown when the collection has games but none matches the search and filters.
struct CollectionNoResultsView: View {
    let searchText: String
    let isFiltered: Bool
    let onClearFilters: () -> Void

    var body: some View {
        if isFiltered {
            ContentUnavailableView {
                Label("Aucun jeu ne correspond", systemImage: "line.3.horizontal.decrease.circle")
            } description: {
                Text(description)
            } actions: {
                Button("Effacer les filtres", action: onClearFilters)
                    .buttonStyle(.borderedProminent)
            }
        } else {
            ContentUnavailableView.search(text: searchText)
        }
    }

    private var description: String {
        let trimmed = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty {
            return "Essaie d'assouplir les filtres."
        }
        return "Aucun résultat pour « \(trimmed) » avec ces filtres."
    }
}

#Preview("Filtered") {
    CollectionNoResultsView(searchText: "", isFiltered: true) {}
}

#Preview("Search") {
    CollectionNoResultsView(searchText: "Zombies", isFiltered: false) {}
}
