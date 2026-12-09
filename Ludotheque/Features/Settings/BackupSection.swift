import SwiftData
import SwiftUI
import UniformTypeIdentifiers

/// Export the collection to a JSON file, or import games from one (Files app, iCloud Drive, AirDrop…).
struct BackupSection: View {
    @Environment(\.modelContext) private var modelContext

    @State private var isPickingFile = false
    @State private var pendingImport: PendingImport?
    @State private var message: Message?

    struct Message: Identifiable {
        let id = UUID()
        let title: String
        let text: String
    }

    /// A decoded file waiting for the user to choose how to import it.
    struct PendingImport {
        let document: BackupDocument
        let merge: BackupImporter.Summary
        let replace: BackupImporter.Summary
    }

    var body: some View {
        Section {
            NavigationLink {
                BackupExportView()
            } label: {
                Label("Exporter la collection", systemImage: "square.and.arrow.up")
            }

            Button {
                isPickingFile = true
            } label: {
                Label("Importer un fichier JSON", systemImage: "square.and.arrow.down")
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
                presenting: pendingImport
            ) { pending in
                Button("Fusionner avec ma collection") {
                    importGames(pending.document, mode: .merge)
                }
                if pending.replace.deleted > 0 {
                    Button("Remplacer ma collection", role: .destructive) {
                        importGames(pending.document, mode: .replace)
                    }
                }
            } message: { pending in
                Text(Self.importChoiceMessage(pending))
            }
            .alert(message?.title ?? "", isPresented: isShowingMessage, presenting: message) { _ in
                Button("OK") {}
            } message: { message in
                Text(message.text)
            }
        } header: {
            Text("Sauvegarde")
        } footer: {
            Text("Exporte régulièrement ta collection. Un import fusionne par défaut : il ne supprime rien.")
        }
    }

    private var isConfirmingImport: Binding<Bool> {
        Binding(
            get: { pendingImport != nil },
            set: { isPresented in
                if !isPresented {
                    pendingImport = nil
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
                return
            }
            let existingIDs = Set(try modelContext.fetch(FetchDescriptor<BoardGame>()).map(\.id))
            pendingImport = PendingImport(
                document: document,
                merge: BackupImporter.summary(of: document, existingIDs: existingIDs, mode: .merge),
                replace: BackupImporter.summary(of: document, existingIDs: existingIDs, mode: .replace)
            )
        } catch {
            showError(error)
        }
    }

    private func importGames(_ document: BackupDocument, mode: BackupImporter.Mode) {
        pendingImport = nil
        do {
            let summary = try BackupImporter.importGames(from: document, into: modelContext, mode: mode)
            message = Message(title: "Import terminé", text: Self.describe(summary))
        } catch {
            showError(error)
        }
    }

    private func showError(_ error: Error) {
        let text = (error as? LocalizedError)?.errorDescription ?? error.localizedDescription
        message = Message(title: "Import impossible", text: text)
    }

    static func importChoiceMessage(_ pending: PendingImport) -> String {
        var text = "Fusionner : \(describe(pending.merge, includesSkipped: false)) Rien n'est supprimé."
        if pending.replace.deleted > 0 {
            let deleted = pending.replace.deleted == 1
                ? "1 jeu absent du fichier sera supprimé"
                : "\(pending.replace.deleted) jeux absents du fichier seront supprimés"
            text += "\n\nRemplacer : en plus, \(deleted). Pense à exporter ta collection avant."
        }
        return text
    }

    static func describe(_ summary: BackupImporter.Summary, includesSkipped: Bool = true) -> String {
        var parts = [
            summary.added == 1 ? "1 jeu ajouté" : "\(summary.added) jeux ajoutés",
            summary.updated == 1 ? "1 jeu mis à jour" : "\(summary.updated) jeux mis à jour",
        ]
        if summary.deleted > 0 {
            parts.append(summary.deleted == 1 ? "1 jeu supprimé" : "\(summary.deleted) jeux supprimés")
        }
        if includesSkipped, summary.skipped > 0 {
            parts.append(summary.skipped == 1 ? "1 entrée sans nom ignorée" : "\(summary.skipped) entrées sans nom ignorées")
        }
        return parts.joined(separator: ", ") + "."
    }
}
