import SwiftData
import SwiftUI
import UIKit

/// Quick way to photograph many boxes: tap a game, the box scanner opens at once,
/// the photo is saved and the game leaves the "to do" list.
struct CoverPhotoQueueView: View {
    enum Filter: String, CaseIterable, Identifiable {
        case missing
        case all

        var id: String { rawValue }

        var label: String {
            switch self {
            case .missing: "Sans photo"
            case .all: "Tous les jeux"
            }
        }
    }

    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \BoardGame.name) private var games: [BoardGame]

    @State private var filter: Filter = .missing
    /// Games without photo, computed once on appear: reading every stored photo on each
    /// update would be slow. Updated when a photo is taken.
    @State private var missingIDs: Set<UUID> = []
    @State private var gameBeingPhotographed: BoardGame?
    @State private var photoCount = 0

    var body: some View {
        NavigationStack {
            content
                .navigationTitle("Photos des boîtes")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Terminé") {
                            dismiss()
                        }
                    }
                }
        }
        .onAppear {
            missingIDs = Set(games.filter { $0.coverImageData == nil }.map(\.id))
        }
        .fullScreenCover(item: $gameBeingPhotographed) { game in
            DocumentScannerView { image in
                save(image, for: game)
            } onCancel: {
                gameBeingPhotographed = nil
            }
            .ignoresSafeArea()
        }
        .sensoryFeedback(.success, trigger: photoCount)
    }

    @ViewBuilder
    private var content: some View {
        if !DocumentScannerView.isSupported {
            ContentUnavailableView(
                "Appareil photo indisponible",
                systemImage: "camera",
                description: Text("Le scanner de boîtes fonctionne seulement sur un iPhone, pas dans le simulateur.")
            )
        } else {
            List {
                Section {
                    Picker("Afficher", selection: $filter) {
                        ForEach(Filter.allCases) { filter in
                            Text(filter.label).tag(filter)
                        }
                    }
                    .pickerStyle(.segmented)
                } footer: {
                    Text(footer)
                }

                if visibleGames.isEmpty {
                    ContentUnavailableView(
                        "Toutes les boîtes ont une photo",
                        systemImage: "checkmark.circle",
                        description: Text("Choisis « Tous les jeux » pour remplacer une photo.")
                    )
                } else {
                    ForEach(visibleGames) { game in
                        Button {
                            gameBeingPhotographed = game
                        } label: {
                            CoverPhotoRow(game: game, hasPhoto: !missingIDs.contains(game.id))
                        }
                        .tint(.primary)
                    }
                }
            }
        }
    }

    private var visibleGames: [BoardGame] {
        switch filter {
        case .missing: games.filter { missingIDs.contains($0.id) }
        case .all: games
        }
    }

    private var footer: String {
        let count = missingIDs.count
        let status = switch count {
        case 0: "Tous les jeux ont une photo."
        case 1: "1 jeu sans photo."
        default: "\(count) jeux sans photo."
        }
        return status + " Touche un jeu, cadre le dessus de sa boîte, puis « Enregistrer »."
    }

    private func save(_ image: UIImage, for game: BoardGame) {
        if let data = CoverImageProcessor.preparedJPEGData(from: image) {
            game.coverImageData = data
            try? modelContext.save()
            missingIDs.remove(game.id)
            photoCount += 1
        }
        gameBeingPhotographed = nil
    }
}

private struct CoverPhotoRow: View {
    let game: BoardGame
    let hasPhoto: Bool

    @ScaledMetric(relativeTo: .body) private var thumbnailSide: CGFloat = 52

    var body: some View {
        HStack(spacing: 14) {
            Color.clear
                .frame(width: thumbnailSide, height: thumbnailSide)
                .overlay {
                    GameCoverView(game: game, showsTitle: false)
                }
                .clipShape(RoundedRectangle(cornerRadius: DesignTokens.tileRadius / 2, style: .continuous))

            VStack(alignment: .leading, spacing: 2) {
                Text(game.name)
                    .font(.body.weight(.semibold))
                Text(hasPhoto ? "Touche pour remplacer la photo" : "Photo à prendre")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }

            Spacer(minLength: 8)

            Image(systemName: hasPhoto ? "checkmark.circle.fill" : "camera.viewfinder")
                .font(.title3)
                .foregroundStyle(hasPhoto ? Color.accentColor : .secondary)
        }
        .frame(minHeight: 44)
        .contentShape(Rectangle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(game.name)
        .accessibilityValue(hasPhoto ? "Photo enregistrée" : "Sans photo")
        .accessibilityHint("Ouvre l'appareil photo pour photographier la boîte.")
    }
}

#Preview {
    CoverPhotoQueueView()
        .modelContainer(PreviewSampleData.container)
}
