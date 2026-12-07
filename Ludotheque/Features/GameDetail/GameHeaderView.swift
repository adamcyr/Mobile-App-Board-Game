import SwiftUI

/// Top of the game sheet: cover photo, publisher and year, status.
struct GameHeaderView: View {
    let game: BoardGame

    @ScaledMetric(relativeTo: .body) private var coverHeight: CGFloat = 220

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if game.coverImageData != nil {
                Color.clear
                    .frame(height: coverHeight)
                    .overlay {
                        CoverImageView(imageData: game.coverImageData)
                    }
                    .clipShape(RoundedRectangle(cornerRadius: 16))
            }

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
                .font(.subheadline.weight(.medium))
                .foregroundStyle(.orange)
            }
        }
    }

    private var publisherLine: String? {
        let parts = [game.publisher, game.year.map { String($0) }]
            .compactMap { $0 }
            .filter { !$0.isEmpty }
        return parts.isEmpty ? nil : parts.joined(separator: " · ")
    }
}
