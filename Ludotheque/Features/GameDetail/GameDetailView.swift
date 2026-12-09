import SwiftUI
import UIKit

/// The game sheet: a large cover, then a rounded panel with the key numbers,
/// chips, notes, and the rules or the setup checklist.
struct GameDetailView: View {
    let game: BoardGame

    @Environment(\.dismiss) private var dismiss

    @State private var selectedTab: DetailTab = .rules
    @State private var isEditing = false
    /// Set when the game is deleted from the editor: the sheet pops back to the collection,
    /// and the game is deleted once this screen has disappeared (never while it is displayed).
    @State private var isPendingDeletion = false
    @ScaledMetric(relativeTo: .body) private var coverHeight: CGFloat = 340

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
            VStack(spacing: 0) {
                Color.clear
                    .frame(height: coverHeight)
                    .overlay {
                        GameCoverView(game: game)
                    }
                    .clipped()

                content
                    .padding(.horizontal, 20)
                    .padding(.top, 24)
                    .padding(.bottom, 32)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(
                        Color(.systemBackground),
                        in: UnevenRoundedRectangle(
                            topLeadingRadius: DesignTokens.sheetRadius,
                            topTrailingRadius: DesignTokens.sheetRadius,
                            style: .continuous
                        )
                    )
                    .padding(.top, -DesignTokens.sheetRadius)
            }
        }
        .ignoresSafeArea(edges: .top)
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(.hidden, for: .navigationBar)
        .toolbar {
            ToolbarItemGroup(placement: .topBarTrailing) {
                Button {
                    isEditing = true
                } label: {
                    Image(systemName: "pencil")
                }
                .accessibilityLabel("Modifier le jeu")

                FavoriteButton(game: game)
            }
        }
        .sheet(isPresented: $isEditing, onDismiss: {
            if isPendingDeletion {
                dismiss()
            }
        }) {
            GameEditorView(mode: .edit(game)) {
                isPendingDeletion = true
            }
        }
        .onDisappear {
            // Use the game's own context rather than an environment property
            // (a ModelContext stored in the view triggers a Sendable warning).
            if isPendingDeletion, let context = game.modelContext {
                context.delete(game)
                try? context.save()
            }
        }
    }

    private var content: some View {
        VStack(alignment: .leading, spacing: 20) {
            GameHeaderView(game: game)
            GameStatsView(game: game)

            let badges = GameBadge.badges(for: game)
            if !badges.isEmpty {
                GameBadgesView(badges: badges)
            }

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
    }
}

private struct FavoriteButton: View {
    let game: BoardGame

    var body: some View {
        Button {
            game.isFavorite.toggle()
        } label: {
            Image(systemName: game.isFavorite ? "heart.fill" : "heart")
                .foregroundStyle(Color.accentColor)
                .symbolEffect(.bounce, value: game.isFavorite)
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
