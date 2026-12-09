import SwiftUI

/// The games as square cover cards in two columns (one at accessibility text sizes).
struct CollectionGridView<Header: View>: View {
    let games: [BoardGame]
    let onEdit: (BoardGame) -> Void
    let onDelete: (BoardGame) -> Void
    @ViewBuilder let header: () -> Header

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        let columnCount = dynamicTypeSize.isAccessibilitySize ? 1 : 2
        let columns = Array(repeating: GridItem(.flexible(), spacing: 14, alignment: .top), count: columnCount)

        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                header()

                LazyVGrid(columns: columns, alignment: .leading, spacing: 22) {
                    ForEach(games) { game in
                        NavigationLink(value: game) {
                            GameCardView(game: game)
                        }
                        .buttonStyle(.plain)
                        .contextMenu {
                            GameActionButtons(game: game, onEdit: onEdit, onDelete: onDelete)
                        }
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
    }
}
