import SwiftUI

/// Favorite, edit and delete actions for a game, used in the collection's context menus
/// and as VoiceOver actions.
struct GameActionButtons: View {
    let game: BoardGame
    let onEdit: (BoardGame) -> Void
    let onDelete: (BoardGame) -> Void

    var body: some View {
        Button {
            game.isFavorite.toggle()
        } label: {
            Label(
                game.isFavorite ? "Retirer des favoris" : "Ajouter aux favoris",
                systemImage: game.isFavorite ? "heart.slash" : "heart"
            )
        }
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

extension View {
    /// The context menu actions, also offered as VoiceOver actions (a long press is hard to
    /// discover with VoiceOver: actions are read with a swipe up or down).
    func gameActions(
        for game: BoardGame,
        onEdit: @escaping (BoardGame) -> Void,
        onDelete: @escaping (BoardGame) -> Void
    ) -> some View {
        contextMenu {
            GameActionButtons(game: game, onEdit: onEdit, onDelete: onDelete)
        }
        .accessibilityActions {
            GameActionButtons(game: game, onEdit: onEdit, onDelete: onDelete)
        }
    }
}
