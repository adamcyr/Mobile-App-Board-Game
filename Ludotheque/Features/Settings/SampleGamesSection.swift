import SwiftData
import SwiftUI

/// Lets the user delete the example games inserted on first launch.
/// Hidden once no sample game remains.
struct SampleGamesSection: View {
    @Environment(\.modelContext) private var modelContext
    @Query(filter: #Predicate<BoardGame> { $0.isSample }) private var sampleGames: [BoardGame]

    @State private var isConfirmingDeletion = false
    @State private var deletionError: String?

    var body: some View {
        if !sampleGames.isEmpty {
            Section {
                Button("Supprimer les jeux d'exemple", role: .destructive) {
                    isConfirmingDeletion = true
                }
                .confirmationDialog(
                    "Supprimer les jeux d'exemple ?",
                    isPresented: $isConfirmingDeletion,
                    titleVisibility: .visible
                ) {
                    Button("Supprimer", role: .destructive, action: deleteSampleGames)
                } message: {
                    Text("Tes propres jeux ne seront pas touchés.")
                }
            } header: {
                Text("Jeux d'exemple")
            } footer: {
                Text("Jeux inventés ajoutés au premier lancement pour découvrir l'app (\(sampleGames.count)).")
            }
            .alert(
                "Suppression impossible",
                isPresented: Binding(
                    get: { deletionError != nil },
                    set: { if !$0 { deletionError = nil } }
                )
            ) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(deletionError ?? "")
            }
        }
    }

    private func deleteSampleGames() {
        do {
            try SampleDataSeeder.removeSampleGames(from: modelContext)
        } catch {
            deletionError = error.localizedDescription
        }
    }
}
