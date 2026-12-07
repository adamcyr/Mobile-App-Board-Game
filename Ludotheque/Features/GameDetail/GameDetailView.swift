import SwiftUI

/// The game sheet: characteristics as badges, then the rules or the setup checklist.
struct GameDetailView: View {
    let game: BoardGame

    @State private var selectedTab: DetailTab = .rules

    enum DetailTab: String, CaseIterable, Identifiable {
        case rules
        case setup

        var id: String { rawValue }

        var label: String {
            switch self {
            case .rules: "Règles"
            case .setup: "Mise en place"
            }
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                GameHeaderView(game: game)
                GameBadgesView(badges: GameBadge.badges(for: game))

                if !game.notes.isEmpty {
                    GameNotesView(notes: game.notes)
                }

                Picker("Affichage", selection: $selectedTab) {
                    ForEach(DetailTab.allCases) { tab in
                        Text(tab.label).tag(tab)
                    }
                }
                .pickerStyle(.segmented)

                switch selectedTab {
                case .rules:
                    GameRulesView(markdown: game.rulesOverview)
                case .setup:
                    SetupChecklistView(game: game)
                }
            }
            .padding()
        }
        .navigationTitle(game.name)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                FavoriteButton(game: game)
            }
        }
    }
}

private struct FavoriteButton: View {
    let game: BoardGame

    var body: some View {
        Button {
            game.isFavorite.toggle()
        } label: {
            Image(systemName: game.isFavorite ? "heart.fill" : "heart")
                .foregroundStyle(.pink)
        }
        .accessibilityLabel(game.isFavorite ? "Retirer des favoris" : "Ajouter aux favoris")
        .sensoryFeedback(.selection, trigger: game.isFavorite)
    }
}

#Preview {
    NavigationStack {
        GameDetailView(game: PreviewSampleData.game)
    }
    .modelContainer(PreviewSampleData.container)
}
