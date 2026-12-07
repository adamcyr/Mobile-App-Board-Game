import SwiftUI

/// Title block of the game sheet, under the cover: name, publisher and year, status.
struct GameHeaderView: View {
    let game: BoardGame

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(game.name)
                .font(.title.weight(.heavy))
                .accessibilityAddTraits(.isHeader)

            if let publisherLine {
                Text(publisherLine)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            if game.status != .owned {
                Label(
                    GameFormatter.status(game.status, loanedTo: game.loanedTo, since: game.loanedSince),
                    systemImage: game.status.systemImage
                )
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Color.accentColor)
                .padding(.top, 2)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var publisherLine: String? {
        let parts = [game.publisher, game.year.map { String($0) }]
            .compactMap { $0 }
            .filter { !$0.isEmpty }
        return parts.isEmpty ? nil : parts.joined(separator: " · ")
    }
}
