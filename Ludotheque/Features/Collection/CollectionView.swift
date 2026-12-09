import SwiftData
import SwiftUI

/// The user's board games as a grid of covers, sorted by name.
struct CollectionView: View {
    @Query(sort: \BoardGame.name) private var games: [BoardGame]
    @Environment(\.modelContext) private var modelContext

    @State private var editorMode: GameEditorMode?
    @State private var gamePendingDeletion: BoardGame?
    @State private var isShowingPhotoQueue = false

    var body: some View {
        NavigationStack {
            Group {
                if games.isEmpty {
                    CollectionEmptyStateView {
                        editorMode = .add
                    }
                } else {
                    CollectionGridView(
                        games: games,
                        onEdit: { editorMode = .edit($0) },
                        onDelete: { gamePendingDeletion = $0 }
                    )
                }
            }
            .sheet(isPresented: $isShowingPhotoQueue) {
                CoverPhotoQueueView()
            }
            .navigationTitle("Collection")
            .navigationDestination(for: BoardGame.self) { game in
                GameDetailView(game: game)
            }
            .toolbar {
                if !games.isEmpty {
                    ToolbarItem(placement: .topBarLeading) {
                        Button {
                            isShowingPhotoQueue = true
                        } label: {
                            Label("Photos des boîtes", systemImage: "camera")
                        }
                    }
                }
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        editorMode = .add
                    } label: {
                        Label("Ajouter un jeu", systemImage: "plus")
                    }
                }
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

    private func delete(_ game: BoardGame) {
        modelContext.delete(game)
        try? modelContext.save()
        gamePendingDeletion = nil
    }
}

private struct CollectionGridView: View {
    let games: [BoardGame]
    let onEdit: (BoardGame) -> Void
    let onDelete: (BoardGame) -> Void

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        let columnCount = dynamicTypeSize.isAccessibilitySize ? 1 : 2
        let columns = Array(repeating: GridItem(.flexible(), spacing: 14, alignment: .top), count: columnCount)

        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                Text(games.count == 1 ? "1 jeu" : "\(games.count) jeux")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                LazyVGrid(columns: columns, alignment: .leading, spacing: 22) {
                    ForEach(games) { game in
                        NavigationLink(value: game) {
                            GameCardView(game: game)
                        }
                        .buttonStyle(.plain)
                        .contextMenu {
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
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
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
