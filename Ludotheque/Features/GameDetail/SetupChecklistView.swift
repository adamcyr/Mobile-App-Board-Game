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
                SetupProgressHeader(
                    completed: game.setupSteps.completedCount,
                    total: game.setupSteps.count,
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
            }
            .sensoryFeedback(trigger: game.setupSteps.completedCount) { _, newCount in
                newCount == game.setupSteps.count ? .success : .selection
            }
        }
    }
}

private struct SetupProgressHeader: View {
    let completed: Int
    let total: Int
    let onReset: () -> Void

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 8))
            : AnyLayout(HStackLayout(alignment: .center, spacing: 12))

        layout {
            VStack(alignment: .leading, spacing: 6) {
                Text(completed == total ? "Tout est prêt !" : "\(completed) sur \(total) étapes")
                    .font(.subheadline.weight(.semibold))
                ProgressView(value: Double(completed), total: Double(total))
                    .accessibilityHidden(true)
            }

            Button(action: onReset) {
                Label("Réinitialiser", systemImage: "arrow.counterclockwise")
            }
            .buttonStyle(.bordered)
            .disabled(completed == 0)
        }
    }
}

private struct SetupStepRow: View {
    let number: Int
    let step: SetupStep
    let onToggle: () -> Void

    var body: some View {
        Button(action: onToggle) {
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                Image(systemName: step.isDone ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundStyle(step.isDone ? Color.green : Color.secondary)
                Text(step.text)
                    .strikethrough(step.isDone)
                    .foregroundStyle(step.isDone ? Color.secondary : Color.primary)
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.vertical, 10)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Étape \(number) : \(step.text)")
        .accessibilityValue(step.isDone ? "Faite" : "À faire")
    }
}
