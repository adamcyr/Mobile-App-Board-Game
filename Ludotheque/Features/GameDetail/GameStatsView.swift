import SwiftUI
import UIKit

/// The key numbers of a game as a row of tiles: players, time, age and complexity.
struct GameStatsView: View {
    let game: BoardGame

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        let columnCount = dynamicTypeSize.isAccessibilitySize ? 2 : 4
        let columns = Array(repeating: GridItem(.flexible(), spacing: 8), count: columnCount)

        LazyVGrid(columns: columns, spacing: 8) {
            ForEach(GameStat.stats(for: game)) { stat in
                StatTile(value: stat.value, unit: stat.unit, accessibilityLabel: stat.accessibilityLabel) {
                    Image(systemName: stat.systemImage)
                        .foregroundStyle(Color.accentColor)
                }
            }

            StatTile(
                value: game.complexity.label,
                unit: "complexité",
                accessibilityLabel: "Complexité : \(game.complexity.label), \(game.complexity.rawValue) sur 5"
            ) {
                ComplexityPipsView(complexity: game.complexity, filledColor: .accentColor)
            }
        }
    }
}

private struct StatTile<Icon: View>: View {
    let value: String
    let unit: String
    let accessibilityLabel: String
    @ViewBuilder let icon: Icon

    @ScaledMetric(relativeTo: .body) private var iconHeight: CGFloat = 22

    var body: some View {
        VStack(spacing: 4) {
            icon
                .frame(height: iconHeight)
            Text(value)
                .font(.headline.weight(.heavy))
                .lineLimit(1)
                .minimumScaleFactor(0.5)
            Text(unit)
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .padding(.horizontal, 4)
        .background(
            Color(.secondarySystemBackground),
            in: RoundedRectangle(cornerRadius: DesignTokens.tileRadius, style: .continuous)
        )
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityLabel)
    }
}

#Preview {
    GameStatsView(game: PreviewSampleData.game)
        .padding()
        .modelContainer(PreviewSampleData.container)
}
