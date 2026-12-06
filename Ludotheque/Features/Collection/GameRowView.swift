import SwiftUI

/// One game in the collection list: cover, name and key characteristics.
struct GameRowView: View {
    let game: BoardGame

    @ScaledMetric(relativeTo: .body) private var coverSize: CGFloat = 56

    var body: some View {
        HStack(spacing: 12) {
            CoverImageView(imageData: game.coverImageData)
                .frame(width: coverSize, height: coverSize)
                .clipShape(RoundedRectangle(cornerRadius: 10))

            VStack(alignment: .leading, spacing: 4) {
                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    Text(game.name)
                        .font(.headline)
                    if game.isFavorite {
                        Image(systemName: "heart.fill")
                            .font(.subheadline)
                            .foregroundStyle(.pink)
                    }
                }

                Text(summary)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                if game.status != .owned {
                    Label(statusText, systemImage: game.status.systemImage)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding(.vertical, 4)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityText)
    }

    private var summary: String {
        [
            GameFormatter.playerCount(min: game.minPlayers, max: game.maxPlayers),
            GameFormatter.playTime(min: game.minPlayTime, max: game.maxPlayTime),
            game.complexity.label,
        ].joined(separator: " · ")
    }

    private var statusText: String {
        if game.status == .loaned, let borrower = game.loanedTo, !borrower.isEmpty {
            return "Prêté à \(borrower)"
        }
        return game.status.label
    }

    private var accessibilityText: String {
        var parts = [game.name]
        if game.isFavorite {
            parts.append("Favori")
        }
        parts.append(GameFormatter.playerCountAccessibility(min: game.minPlayers, max: game.maxPlayers))
        parts.append(GameFormatter.playTimeAccessibility(min: game.minPlayTime, max: game.maxPlayTime))
        parts.append("Complexité : \(game.complexity.label)")
        if game.status != .owned {
            parts.append(statusText)
        }
        return parts.joined(separator: ", ")
    }
}

#Preview {
    List {
        GameRowView(game: PreviewSampleData.game)
    }
    .modelContainer(PreviewSampleData.container)
}
