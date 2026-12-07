import SwiftUI

/// Shown when the collection contains no game at all.
struct CollectionEmptyStateView: View {
    var body: some View {
        ContentUnavailableView {
            Label("Aucun jeu pour l'instant", systemImage: "dice")
        } description: {
            Text("Ajoute ton premier jeu pour commencer ta ludothèque.")
        }
    }
}

#Preview {
    CollectionEmptyStateView()
}
