import SwiftUI

/// Filters for the collection. Changes apply live; the bottom button shows how many games remain.
struct CollectionFilterSheet: View {
    @Binding var filter: CollectionFilter
    let resultCount: Int

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Picker("Nombre de joueurs", selection: $filter.playerCount) {
                        Text("Peu importe").tag(Int?.none)
                        ForEach(Self.options(CollectionFilter.playerCountOptions, including: filter.playerCount), id: \.self) { count in
                            Text(GameFormatter.playerCount(min: count, max: count)).tag(Int?.some(count))
                        }
                    }
                    Picker("Temps disponible", selection: $filter.availableTime) {
                        Text("Peu importe").tag(Int?.none)
                        ForEach(Self.options(CollectionFilter.availableTimeOptions, including: filter.availableTime), id: \.self) { minutes in
                            Text(GameFormatter.playTime(min: minutes, max: minutes)).tag(Int?.some(minutes))
                        }
                    }
                    Toggle("Favoris uniquement", isOn: $filter.favoritesOnly)
                } footer: {
                    Text("Le temps disponible garde les jeux dont la durée minimale y tient.")
                }

                Section {
                    ForEach(Complexity.allCases) { level in
                        FilterOptionRow(isSelected: filter.complexities.contains(level)) {
                            filter.complexities.formSymmetricDifference([level])
                        } label: {
                            HStack(spacing: 12) {
                                ComplexityPipsView(complexity: level)
                                    .accessibilityHidden(true)
                                Text(level.label)
                            }
                        }
                    }
                } header: {
                    Text("Complexité")
                } footer: {
                    Text("Sans sélection, tous les niveaux sont gardés.")
                }

                Section {
                    ForEach(PlayStyle.allCases) { style in
                        FilterOptionRow(isSelected: filter.playStyles.contains(style)) {
                            filter.playStyles.formSymmetricDifference([style])
                        } label: {
                            Label(style.label, systemImage: style.systemImage)
                        }
                    }
                } header: {
                    Text("Style de jeu")
                } footer: {
                    Text("Garde les jeux qui ont au moins un des styles cochés.")
                }

                Section("Statut") {
                    ForEach(GameStatus.allCases) { status in
                        FilterOptionRow(isSelected: filter.statuses.contains(status)) {
                            filter.statuses.formSymmetricDifference([status])
                        } label: {
                            Label(status.label, systemImage: status.systemImage)
                        }
                    }
                }
            }
            .navigationTitle("Filtres")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Réinitialiser") {
                        filter = CollectionFilter()
                    }
                    .disabled(!filter.isActive)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("OK") {
                        dismiss()
                    }
                }
            }
            .safeAreaInset(edge: .bottom) {
                Button {
                    dismiss()
                } label: {
                    Text(resultButtonTitle)
                        .fontWeight(.semibold)
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
                .background(.bar)
            }
        }
    }

    /// The picker choices, plus the current value when a smart search set one that is not listed
    /// (e.g. 40 minutes), so the picker can show it.
    nonisolated static func options(_ options: [Int], including value: Int?) -> [Int] {
        guard let value, !options.contains(value) else { return options }
        return (options + [value]).sorted()
    }

    private var resultButtonTitle: String {
        resultCount == 0 ? "Aucun jeu ne correspond" : "Afficher \(GameFormatter.gameCount(resultCount))"
    }
}

/// A multi-select row: the label, then a checkmark when selected.
private struct FilterOptionRow<RowLabel: View>: View {
    let isSelected: Bool
    let action: () -> Void
    @ViewBuilder let label: () -> RowLabel

    var body: some View {
        Button(action: action) {
            HStack {
                label()
                    .foregroundStyle(.primary)
                Spacer(minLength: 8)
                Image(systemName: "checkmark")
                    .fontWeight(.semibold)
                    .foregroundStyle(.tint)
                    .opacity(isSelected ? 1 : 0)
                    .accessibilityHidden(true)
            }
            .contentShape(Rectangle())
        }
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

#Preview {
    CollectionFilterSheet(filter: .constant(CollectionFilter(playerCount: 4, complexities: [.easy])), resultCount: 12)
}
