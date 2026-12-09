import SwiftData
import SwiftUI

/// Prepares the JSON backup of the collection and offers to share it or save it to Files.
struct BackupExportView: View {
    @Query private var games: [BoardGame]
    @AppStorage("backup.includesCovers") private var includesCovers = true

    @State private var state: ExportState = .preparing

    private enum ExportState {
        case preparing
        case empty
        case ready(BackupExporter.ExportedFile)
        case failed(String)
    }

    var body: some View {
        Form {
            Section {
                Toggle("Inclure les photos des boîtes", isOn: $includesCovers)
            } footer: {
                Text("Les photos alourdissent beaucoup le fichier. Sans elles, un import plus tard garde les photos déjà présentes dans l'app.")
            }

            Section {
                fileContent
            } footer: {
                Text("Choisis « Enregistrer dans Fichiers » pour garder la sauvegarde sur iCloud Drive. Les jeux d'exemple ne sont pas exportés.")
            }
        }
        .navigationTitle("Exporter")
        .navigationBarTitleDisplayMode(.inline)
        .task(id: includesCovers) {
            await prepareFile()
        }
    }

    @ViewBuilder
    private var fileContent: some View {
        switch state {
        case .preparing:
            HStack(spacing: 12) {
                ProgressView()
                Text("Préparation du fichier…")
                    .foregroundStyle(.secondary)
            }
        case .empty:
            Text("Aucun jeu à exporter.")
                .foregroundStyle(.secondary)
        case let .ready(file):
            LabeledContent("Contenu", value: GameFormatter.gameCount(file.gameCount))
            LabeledContent("Taille", value: Int64(file.byteCount).formatted(.byteCount(style: .file)))
            ShareLink(item: file.url) {
                Label("Partager ou enregistrer", systemImage: "square.and.arrow.up")
            }
        case let .failed(message):
            Label(message, systemImage: "exclamationmark.triangle")
                .foregroundStyle(.red)
        }
    }

    private func prepareFile() async {
        state = .preparing
        let document = BackupExporter.document(for: games, includesCovers: includesCovers)
        guard !document.games.isEmpty else {
            state = .empty
            return
        }
        do {
            // Encoding the photos can take a moment: keep it off the main thread.
            let file = try await Task.detached(priority: .userInitiated) {
                try BackupExporter.write(document)
            }.value
            guard !Task.isCancelled else { return }
            state = .ready(file)
        } catch {
            guard !Task.isCancelled else { return }
            state = .failed("Le fichier n'a pas pu être créé.")
        }
    }
}

#Preview {
    NavigationStack {
        BackupExportView()
    }
    .modelContainer(PreviewSampleData.container)
}
