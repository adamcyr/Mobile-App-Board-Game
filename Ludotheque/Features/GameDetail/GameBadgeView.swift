import SwiftUI

/// A single rounded badge. Read by VoiceOver as one element with a spoken label.
struct GameBadgeView: View {
    let badge: GameBadge

    var body: some View {
        HStack(spacing: 6) {
            if let systemImage = badge.systemImage {
                Image(systemName: systemImage)
                    .foregroundStyle(tint)
            }
            Text(badge.text)
        }
        .font(.subheadline.weight(.medium))
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(tint.opacity(0.15), in: RoundedRectangle(cornerRadius: 10))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(badge.accessibilityLabel)
    }

    private var tint: Color {
        switch badge.kind {
        case .characteristic: .accentColor
        case .playStyle: .indigo
        case .mechanic: .gray
        }
    }
}

/// All the badges of a game, wrapping over several lines.
struct GameBadgesView: View {
    let badges: [GameBadge]

    var body: some View {
        FlowLayout(spacing: 8, lineSpacing: 8) {
            ForEach(badges) { badge in
                GameBadgeView(badge: badge)
            }
        }
    }
}

#Preview {
    GameBadgesView(badges: GameBadge.badges(for: PreviewSampleData.game))
        .padding()
        .modelContainer(PreviewSampleData.container)
}
