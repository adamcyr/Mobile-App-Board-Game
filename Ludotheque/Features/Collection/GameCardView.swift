import SwiftUI

/// One game in the collection grid: a square cover, then name, key numbers and complexity.
struct GameCardView: View {
    let game: BoardGame

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Color.clear
                .aspectRatio(1, contentMode: .fit)
                .overlay {
                    GameCoverView(game: game)
                }
                .clipShape(RoundedRectangle(cornerRadius: DesignTokens.coverRadius, style: .continuous))
                .overlay(alignment: .topLeading) {
                    CoverMarks(game: game)
                        .padding(8)
                }
                .shadow(color: .black.opacity(0.12), radius: 8, y: 4)

            VStack(alignment: .leading, spacing: 3) {
                Text(game.name)
                    .font(.subheadline.weight(.semibold))
                    .lineLimit(2)
                Text(summary)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                ComplexityPipsView(complexity: game.complexity)
                    .padding(.top, 2)
            }
        }
        .contentShape(Rectangle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(game.accessibilitySummary)
    }

    private var summary: String {
        [
            GameFormatter.playerCount(min: game.minPlayers, max: game.maxPlayers),
            GameFormatter.playTime(min: game.minPlayTime, max: game.maxPlayTime),
        ].joined(separator: " · ")
    }
}

/// Favorite heart and status pill drawn over the cover's top-left corner.
private struct CoverMarks: View {
    let game: BoardGame

    /// Grows with the caption text so the heart stays inside its circle at large sizes.
    @ScaledMetric(relativeTo: .caption) private var markSize: CGFloat = 28

    var body: some View {
        HStack(spacing: 6) {
            if game.isFavorite {
                Image(systemName: "heart.fill")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(Color.accentColor)
                    .frame(width: markSize, height: markSize)
                    .background(.white, in: Circle())
            }
            if let statusText {
                Text(statusText)
                    .font(.caption.weight(.bold))
                    .foregroundStyle(.black)
                    .padding(.horizontal, 10)
                    .frame(minHeight: markSize)
                    .background(.white, in: Capsule())
            }
        }
    }

    private var statusText: String? {
        switch game.status {
        case .owned: nil
        case .wishlist: "Souhait"
        case .loaned: "Prêté"
        }
    }
}

#Preview {
    GameCardView(game: PreviewSampleData.game)
        .frame(width: 170)
        .padding()
        .modelContainer(PreviewSampleData.container)
}
