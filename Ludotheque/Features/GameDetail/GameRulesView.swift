import SwiftUI

/// "Règles" section: the rules overview rendered from Markdown.
struct GameRulesView: View {
    let markdown: String

    var body: some View {
        if markdown.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            ContentUnavailableView(
                "Pas encore de règles",
                systemImage: "book.closed",
                description: Text("Ajoute un survol des règles en modifiant le jeu.")
            )
        } else {
            MarkdownView(markdown)
        }
    }
}
