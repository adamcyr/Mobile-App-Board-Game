import SwiftData
import SwiftUI

/// The user's board games as a grid of covers, sorted by name.
struct CollectionView: View {
    @Query(sort: \BoardGame.name) private var games: [BoardGame]

    var body: some View {
        NavigationStack {
            Group {
                if games.isEmpty {
                    CollectionEmptyStateView()
                } else {
                    CollectionGridView(games: games)
                }
            }
            .navigationTitle("Collection")
            .navigationDestination(for: BoardGame.self) { game in
                GameDetailView(game: game)
            }
        }
    }
}

private struct CollectionGridView: View {
    let games: [BoardGame]

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        let columnCount = dynamicTypeSize.isAccessibilitySize ? 1 : 2
        let columns = Array(repeating: GridItem(.flexible(), spacing: 14, alignment: .top), count: columnCount)

        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                Text(games.count == 1 ? "1 jeu" : "\(games.count) jeux")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                LazyVGrid(columns: columns, alignment: .leading, spacing: 22) {
                    ForEach(games) { game in
                        NavigationLink(value: game) {
                            GameCardView(game: game)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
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
