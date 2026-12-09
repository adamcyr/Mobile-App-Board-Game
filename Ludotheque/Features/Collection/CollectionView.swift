import SwiftData
import SwiftUI

/// The user's board games, searchable, filterable and sortable, as a grid of covers or a list.
struct CollectionView: View {
    @Query private var games: [BoardGame]
    @Environment(\.modelContext) private var modelContext

    @AppStorage("collection.sort") private var sort: CollectionSort = .name
    @AppStorage("collection.layout") private var layout: CollectionLayout = .grid
    @State private var searchText = ""
    @State private var filter = CollectionFilter()

    @State private var editorMode: GameEditorMode?
    @State private var gamePendingDeletion: BoardGame?
    @State private var isShowingPhotoQueue = false
    @State private var isShowingFilters = false
    @State private var path: [BoardGame] = []

    var body: some View {
        NavigationStack(path: $path) {
            Group {
                if games.isEmpty {
                    CollectionEmptyStateView {
                        editorMode = .add
                    }
                } else {
                    results
                        .searchable(text: $searchText, prompt: "Nom, éditeur, mécanique…")
                }
            }
            .navigationTitle("Collection")
            .navigationDestination(for: BoardGame.self) { game in
                GameDetailView(game: game)
            }
            .toolbar { toolbarContent }
            .onChange(of: games) {
                // A game can be deleted from Settings (replace import, sample games) while its
                // sheet is open in this tab: pop it rather than keep showing a deleted model.
                path.removeAll { $0.modelContext == nil || $0.isDeleted }
            }
            .sheet(isPresented: $isShowingPhotoQueue) {
                CoverPhotoQueueView()
            }
            .sheet(isPresented: $isShowingFilters) {
                CollectionFilterSheet(filter: $filter, resultCount: filteredGames.count)
            }
            .sheet(item: $editorMode) { mode in
                GameEditorView(mode: mode)
            }
            .confirmationDialog(
                "Supprimer ce jeu ?",
                isPresented: isConfirmingDeletion,
                titleVisibility: .visible,
                presenting: gamePendingDeletion
            ) { game in
                Button("Supprimer « \(game.name) »", role: .destructive) {
                    delete(game)
                }
            } message: { _ in
                Text("Cette action est irréversible.")
            }
        }
    }

    private var query: CollectionQuery {
        CollectionQuery(searchText: searchText, filter: filter, sort: sort)
    }

    private var filteredGames: [BoardGame] {
        query.apply(to: games)
    }

    @ViewBuilder
    private var results: some View {
        let shown = filteredGames
        if shown.isEmpty {
            CollectionNoResultsView(searchText: searchText, isFiltered: filter.isActive) {
                clearFilters()
            }
        } else {
            let header = CollectionResultsHeader(
                count: shown.count,
                total: games.count,
                isFiltered: filter.isActive,
                onClearFilters: clearFilters
            )
            switch layout {
            case .grid:
                CollectionGridView(games: shown, onEdit: edit, onDelete: confirmDeletion) { header }
            case .list:
                CollectionListView(games: shown, onEdit: edit, onDelete: confirmDeletion) { header }
            }
        }
    }

    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
        if !games.isEmpty {
            ToolbarItem(placement: .topBarLeading) {
                Button {
                    isShowingPhotoQueue = true
                } label: {
                    Label("Photos des boîtes", systemImage: "camera")
                }
            }
        }
        ToolbarItemGroup(placement: .topBarTrailing) {
            if !games.isEmpty {
                Button {
                    isShowingFilters = true
                } label: {
                    Label(
                        "Filtres",
                        systemImage: filter.isActive
                            ? "line.3.horizontal.decrease.circle.fill"
                            : "line.3.horizontal.decrease.circle"
                    )
                }
                .accessibilityValue(filterAccessibilityValue)

                CollectionDisplayMenu(sort: $sort, layout: $layout)
            }
            Button {
                editorMode = .add
            } label: {
                Label("Ajouter un jeu", systemImage: "plus")
            }
        }
    }

    private var filterAccessibilityValue: String {
        switch filter.activeCount {
        case 0: "Aucun filtre"
        case 1: "1 filtre actif"
        default: "\(filter.activeCount) filtres actifs"
        }
    }

    private var isConfirmingDeletion: Binding<Bool> {
        Binding(
            get: { gamePendingDeletion != nil },
            set: { isPresented in
                if !isPresented {
                    gamePendingDeletion = nil
                }
            }
        )
    }

    private func edit(_ game: BoardGame) {
        editorMode = .edit(game)
    }

    private func confirmDeletion(of game: BoardGame) {
        gamePendingDeletion = game
    }

    private func clearFilters() {
        filter = CollectionFilter()
    }

    private func delete(_ game: BoardGame) {
        modelContext.delete(game)
        try? modelContext.save()
        gamePendingDeletion = nil
    }
}

#Preview("With games") {
    CollectionView()
        .modelContainer(PreviewSampleData.container)
}

#Preview("Empty") {
    CollectionView()
        .modelContainer(for: BoardGame.self, inMemory: true)
}
