import SwiftUI
import UIKit

/// The owner's personal notes about a game.
struct GameNotesView: View {
    let notes: String

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Label("Notes", systemImage: "note.text")
                .font(.headline)
                .accessibilityAddTraits(.isHeader)
            Text(notes)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 12))
    }
}
