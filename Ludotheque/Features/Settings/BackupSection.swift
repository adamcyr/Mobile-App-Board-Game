import SwiftData
import SwiftUI
import UniformTypeIdentifiers

/// Import games from a JSON backup file (Files app, iCloud Drive, AirDrop…).
struct BackupSection: View {
    @Environment(\.modelContext) private var modelContext

    @State private var isPickingFile = false
    @State private var pendingDocument: BackupDocument?
    @State private var message: Message?

    struct Message: Identifiable {
        let id = UUID()
        let title: String
        let text: String
    }

    var body: some View {
        Section {
            Button {
                isPickingFile = true
            } label: {
                Label("Importer des jeux (JSON)", systemImage: "square.and.arrow.down")
            }
            // Any file can be picked: a JSON file received by AirDrop or saved from another app is not
            // always typed as JSON. The content is validated when decoding.
            .fileImporter(isPresented: $isPickingFile, allowedContentTypes: [.json, .plainText, .data]) { result in
                readFile(result)
            }
            .confirmationDialog(
                "Importer ces jeux ?",
                isPresented: isConfirmingImport,
                titleVisibility: .visible,
                presenting: pendingDocument
            ) { document in
                Button(document.games.count == 1 ? "Importer 1 jeu" : "Importer \(document.games.count) jeux") {
                    importGames(document)
                }
            } message: { _ in
                Text("Les jeux déjà présents dans l'app seront mis à jour, les autres seront ajoutés.")
            }
            .alert(message?.title ?? "", isPresented: isShowingMessage, presenting: message) { _ in
                Button("OK") {}
            } message: { message in
                Text(message.text)
            }
        } header: {
            Text("Sauvegarde")
        } footer: {
            Text("Rien n'est supprimé pendant un import.")
        }
    }

    private var isConfirmingImport: Binding<Bool> {
        Binding(
            get: { pendingDocument != nil },
            set: { isPresented in
                if !isPresented {
                    pendingDocument = nil
                }
            }
        )
    }

    private var isShowingMessage: Binding<Bool> {
        Binding(
            get: { message != nil },
            set: { isPresented in
                if !isPresented {
                    message = nil
                }
            }
        )
    }

    private func readFile(_ result: Result<URL, Error>) {
        do {
            let url = try result.get()
            let isAccessing = url.startAccessingSecurityScopedResource()
            defer {
                if isAccessing {
                    url.stopAccessingSecurityScopedResource()
                }
            }
            let document = try BackupDocument.decode(from: Data(contentsOf: url))
            if document.games.isEmpty {
                message = Message(title: "Aucun jeu", text: "Ce fichier ne contient aucun jeu.")
            } else {
                pendingDocument = document
            }
        } catch {
            showError(error)
        }
    }

    private func importGames(_ document: BackupDocument) {
        pendingDocument = nil
        do {
            let summary = try BackupImporter.importGames(from: document, into: modelContext)
            message = Message(title: "Import terminé", text: Self.describe(summary))
        } catch {
            showError(error)
        }
    }

    private func showError(_ error: Error) {
        let text = (error as? LocalizedError)?.errorDescription ?? error.localizedDescription
        message = Message(title: "Import impossible", text: text)
    }

    static func describe(_ summary: BackupImporter.Summary) -> String {
        var parts = [
            summary.added == 1 ? "1 jeu ajouté" : "\(summary.added) jeux ajoutés",
            summary.updated == 1 ? "1 jeu mis à jour" : "\(summary.updated) jeux mis à jour",
        ]
        if summary.skipped > 0 {
            parts.append(summary.skipped == 1 ? "1 entrée sans nom ignorée" : "\(summary.skipped) entrées sans nom ignorées")
        }
        return parts.joined(separator: ", ") + "."
    }
}
