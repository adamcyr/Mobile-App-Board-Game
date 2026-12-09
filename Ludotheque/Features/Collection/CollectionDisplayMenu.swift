import SwiftUI

/// Toolbar menu choosing the sort order and the grid / list layout.
struct CollectionDisplayMenu: View {
    @Binding var sort: CollectionSort
    @Binding var layout: CollectionLayout

    var body: some View {
        Menu {
            Section("Trier par") {
                Picker("Trier par", selection: $sort) {
                    ForEach(CollectionSort.allCases) { option in
                        Label(option.label, systemImage: option.systemImage)
                            .tag(option)
                    }
                }
                .pickerStyle(.inline)
            }
            Section("Affichage") {
                Picker("Affichage", selection: $layout) {
                    ForEach(CollectionLayout.allCases) { option in
                        Label(option.label, systemImage: option.systemImage)
                            .tag(option)
                    }
                }
                .pickerStyle(.inline)
            }
        } label: {
            Label("Tri et affichage", systemImage: "arrow.up.arrow.down.circle")
        }
        .accessibilityValue("Tri par \(sort.label.lowercased()), \(layout.label.lowercased())")
    }
}
