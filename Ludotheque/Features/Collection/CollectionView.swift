import SwiftUI

/// Lists the user's board games. For now it only shows the empty state.
struct CollectionView: View {
    var body: some View {
        NavigationStack {
            CollectionEmptyStateView()
                .navigationTitle("Collection")
        }
    }
}

#Preview {
    CollectionView()
}
