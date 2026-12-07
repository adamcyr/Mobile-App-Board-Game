import SwiftUI
import UIKit

/// A single capsule chip. Read by VoiceOver as one element with a spoken label.
struct GameBadgeView: View {
    let badge: GameBadge

    var body: some View {
        HStack(spacing: 6) {
            if let systemImage = badge.systemImage {
                Image(systemName: systemImage)
                    .foregroundStyle(Color.accentColor)
            }
            Text(badge.text)
        }
        .font(.subheadline.weight(badge.kind == .mechanic ? .medium : .semibold))
        .foregroundStyle(badge.kind == .mechanic ? Color.secondary : Color.primary)
        .padding(.horizontal, 12)
        .padding(.vertical, 7)
        .background { background }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(badge.accessibilityLabel)
    }

    @ViewBuilder
    private var background: some View {
        switch badge.kind {
        case .highlight:
            Capsule().fill(Color.accentColor.opacity(0.18))
        case .playStyle:
            Capsule().fill(Color.accentColor.opacity(0.1))
        case .mechanic:
            Capsule().strokeBorder(Color(.separator), lineWidth: 1)
        }
    }
}

/// All the chips of a game, wrapping over several lines.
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
