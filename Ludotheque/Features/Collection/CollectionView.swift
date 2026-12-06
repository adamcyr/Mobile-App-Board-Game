import SwiftData
import SwiftUI

/// Lists the user's board games, sorted by name.
struct CollectionView: View {
    @Query(sort: \BoardGame.name) private var games: [BoardGame]

    var body: some View {
        NavigationStack {
            Group {
                if games.isEmpty {
                    CollectionEmptyStateView()
                } else {
                    List(games) { game in
                        GameRowView(game: game)
                    }
                }
            }
            .navigationTitle("Collection")
        }
    }
}

#Preview("With games") {
    CollectionView()
        .modelContainer(PreviewSampleData.container)
}

#Preview("Empty") {
    CollectionView()
        .modelContainer(for: BoardGame.self, inMemory: true)
}
