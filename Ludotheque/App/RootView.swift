import SwiftUI

/// Top-level navigation: one tab per major area of the app.
/// Future areas (play history, "what do we play tonight?") become new tabs here.
struct RootView: View {
    var body: some View {
        TabView {
            CollectionView()
                .tabItem {
                    Label("Collection", systemImage: "square.grid.2x2")
                }

            SettingsView()
                .tabItem {
                    Label("Réglages", systemImage: "gearshape")
                }
        }
    }
}

#Preview {
    RootView()
        .modelContainer(PreviewSampleData.container)
}
