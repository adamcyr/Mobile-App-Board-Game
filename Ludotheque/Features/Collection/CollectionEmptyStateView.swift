import SwiftUI

/// Shown when the collection contains no game at all.
struct CollectionEmptyStateView: View {
    let onAdd: () -> Void

    var body: some View {
        ContentUnavailableView {
            Label("Aucun jeu pour l'instant", systemImage: "dice")
        } description: {
            Text("Ajoute ton premier jeu pour commencer ta ludothèque.")
        } actions: {
            Button(action: onAdd) {
                Label("Ajouter un jeu", systemImage: "plus")
                    .fontWeight(.semibold)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
        }
    }
}

#Preview {
    CollectionEmptyStateView {}
}
