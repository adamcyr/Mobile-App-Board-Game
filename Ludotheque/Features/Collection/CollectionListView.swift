import SwiftUI

/// The games as compact rows: small cover, name and key characteristics.
struct CollectionListView<Header: View>: View {
    let games: [BoardGame]
    let onEdit: (BoardGame) -> Void
    let onDelete: (BoardGame) -> Void
    @ViewBuilder let header: () -> Header

    var body: some View {
        List {
            Section {
                ForEach(games) { game in
                    NavigationLink(value: game) {
                        GameRowView(game: game)
                    }
                    .contextMenu {
                        GameActionButtons(game: game, onEdit: onEdit, onDelete: onDelete)
                    }
                    // No destructive role: the row stays until the deletion is confirmed.
                    .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                        Button {
                            onDelete(game)
                        } label: {
                            Label("Supprimer", systemImage: "trash")
                        }
                        .tint(.red)
                        Button {
                            onEdit(game)
                        } label: {
                            Label("Modifier", systemImage: "pencil")
                        }
                    }
                }
            } header: {
                header()
            }
        }
        .listStyle(.plain)
    }
}
