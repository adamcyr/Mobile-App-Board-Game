import SwiftUI

/// "Mise en place" section: a checklist to tick off during setup.
/// Progress is stored on the game, so an interrupted setup can be resumed.
struct SetupChecklistView: View {
    let game: BoardGame

    var body: some View {
        if game.setupSteps.isEmpty {
            ContentUnavailableView(
                "Aucune étape de mise en place",
                systemImage: "checklist",
                description: Text("Ajoute les étapes en modifiant le jeu.")
            )
        } else {
            VStack(alignment: .leading, spacing: 12) {
                SetupProgressCard(
                    completed: game.setupSteps.completedCount,
                    total: game.setupSteps.count,
                    palette: game.coverPalette,
                    onReset: { game.setupSteps.resetProgress() }
                )

                VStack(spacing: 0) {
                    ForEach(Array(game.setupSteps.enumerated()), id: \.element.id) { index, step in
                        if index > 0 {
                            Divider()
                        }
                        SetupStepRow(number: index + 1, step: step) {
                            game.setupSteps.toggleStep(id: step.id)
                        }
                    }
                }

                Text("Touche une étape pour la cocher. Ta progression est gardée, même si tu fermes l'app.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            .sensoryFeedback(trigger: game.setupSteps.completedCount) { _, newCount in
                newCount == game.setupSteps.count ? .success : .selection
            }
        }
    }
}

/// Progress summary drawn in the game's own colors.
private struct SetupProgressCard: View {
    let completed: Int
    let total: Int
    let palette: CoverPalette
    let onReset: () -> Void

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 12))
            : AnyLayout(HStackLayout(alignment: .center, spacing: 12))

        VStack(alignment: .leading, spacing: 14) {
            layout {
                VStack(alignment: .leading, spacing: 2) {
                    Text(isComplete ? "Tout est prêt !" : "\(completed) sur \(total) étapes")
                        .font(.title3.weight(.heavy))
                    Text(isComplete ? "Bonne partie !" : "Mise en place en cours")
                        .font(.subheadline)
                        .opacity(0.85)
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                Button(action: onReset) {
                    Label("Réinitialiser", systemImage: "arrow.counterclockwise")
                }
                .buttonStyle(.bordered)
                .tint(palette.text)
                .disabled(completed == 0)
            }

            ProgressView(value: Double(completed), total: Double(total))
                .tint(palette.shape)
                .accessibilityHidden(true)
        }
        .foregroundStyle(palette.text)
        .padding(18)
        .background(palette.background, in: RoundedRectangle(cornerRadius: DesignTokens.cardRadius, style: .continuous))
        .accessibilityElement(children: .contain)
    }

    private var isComplete: Bool {
        completed == total
    }
}

private struct SetupStepRow: View {
    let number: Int
    let step: SetupStep
    let onToggle: () -> Void

    var body: some View {
        Button(action: onToggle) {
            HStack(alignment: .firstTextBaseline, spacing: 14) {
                Image(systemName: symbolName)
                    .font(.title2)
                    .foregroundStyle(step.isDone ? Color.accentColor : Color.secondary)
                    .contentTransition(.symbolEffect(.replace))
                Text(step.text)
                    .strikethrough(step.isDone)
                    .foregroundStyle(step.isDone ? Color.secondary : Color.primary)
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.vertical, 12)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Étape \(number) : \(step.text)")
        .accessibilityValue(step.isDone ? "Faite" : "À faire")
    }

    private var symbolName: String {
        if step.isDone {
            return "checkmark.circle.fill"
        }
        // SF Symbols provide numbered circles up to 50.
        return number <= 50 ? "\(number).circle" : "circle"
    }
}
