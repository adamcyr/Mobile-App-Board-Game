import SwiftUI

/// One game in the collection list: cover, name and key characteristics.
/// Used by the list layout (the grid uses `GameCardView`).
struct GameRowView: View {
    let game: BoardGame

    @ScaledMetric(relativeTo: .body) private var coverSize: CGFloat = 56

    var body: some View {
        HStack(spacing: 12) {
            Color.clear
                .frame(width: coverSize, height: coverSize)
                .overlay {
                    GameCoverView(game: game, showsTitle: false)
                }
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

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
        .accessibilityLabel(game.accessibilitySummary)
    }

    private var summary: String {
        [
            GameFormatter.playerCount(min: game.minPlayers, max: game.maxPlayers),
            GameFormatter.playTime(min: game.minPlayTime, max: game.maxPlayTime),
            game.complexity.label,
        ].joined(separator: " · ")
    }

    private var statusText: String {
        GameFormatter.status(game.status, loanedTo: game.loanedTo)
    }
}

#Preview {
    List {
        GameRowView(game: PreviewSampleData.game)
    }
    .modelContainer(PreviewSampleData.container)
}
