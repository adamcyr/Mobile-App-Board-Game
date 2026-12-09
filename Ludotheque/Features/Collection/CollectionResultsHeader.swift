import SwiftUI

/// "12 jeux sur 118" above the results, with a button to clear the filters when some are active.
struct CollectionResultsHeader: View {
    let count: Int
    let total: Int
    let isFiltered: Bool
    let onClearFilters: () -> Void

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            Text(GameFormatter.gameCount(count, of: total))
                .foregroundStyle(.secondary)
            Spacer(minLength: 0)
            if isFiltered {
                Button("Effacer les filtres", action: onClearFilters)
                    .fontWeight(.semibold)
            }
        }
        .font(.subheadline)
        .textCase(nil)
    }
}

#Preview {
    VStack(spacing: 20) {
        CollectionResultsHeader(count: 118, total: 118, isFiltered: false) {}
        CollectionResultsHeader(count: 12, total: 118, isFiltered: true) {}
    }
    .padding()
}
