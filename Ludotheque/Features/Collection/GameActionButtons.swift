import SwiftUI

/// Edit and delete actions for a game, used in the collection's context menus.
struct GameActionButtons: View {
    let game: BoardGame
    let onEdit: (BoardGame) -> Void
    let onDelete: (BoardGame) -> Void

    var body: some View {
        Button {
            onEdit(game)
        } label: {
            Label("Modifier", systemImage: "pencil")
        }
        Button(role: .destructive) {
            onDelete(game)
        } label: {
            Label("Supprimer", systemImage: "trash")
        }
    }
}
