import SwiftUI

/// Shown above the results after a smart search: what was understood, by which engine,
/// with buttons to adjust the filters or clear everything.
struct SmartSearchBanner: View {
    let interpretation: SmartSearchInterpretation
    let onEdit: () -> Void
    let onClear: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("Compris", systemImage: "sparkles")
                .font(.subheadline.weight(.bold))
                .foregroundStyle(Color.accentColor)

            if interpretation.criteria.isEmpty {
                Text("Aucun critère reconnu. Essaie par exemple « coop pour 4 en 30 min ».")
                    .font(.subheadline)
            } else {
                FlowLayout(spacing: 6, lineSpacing: 6) {
                    ForEach(interpretation.criteria, id: \.self) { criterion in
                        Text(criterion)
                            .font(.subheadline.weight(.semibold))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .background(Color.accentColor.opacity(0.12), in: Capsule())
                    }
                }
            }

            if !interpretation.ignoredKeywords.isEmpty {
                Text("Ignoré : \(interpretation.ignoredKeywords.joined(separator: ", "))")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }

            HStack(spacing: 16) {
                Button("Ajuster les filtres", action: onEdit)
                Button("Effacer", role: .destructive, action: onClear)
                Spacer(minLength: 0)
                Text(interpretation.engine.label)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .font(.subheadline.weight(.semibold))
            .buttonStyle(.borderless)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: DesignTokens.tileRadius, style: .continuous))
        .textCase(nil)
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Recherche intelligente")
    }
}

#Preview {
    SmartSearchBanner(
        interpretation: SmartSearchParser.parse("un jeu coop rapide pour 5 avec du bluff et une ambiance pirate"),
        onEdit: {},
        onClear: {}
    )
    .padding()
}
