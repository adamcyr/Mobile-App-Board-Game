import SwiftUI
import UIKit

/// Complexity as five dots, the first `complexity` ones filled.
struct ComplexityPipsView: View {
    let complexity: Complexity
    var filledColor: Color = .primary

    @ScaledMetric(relativeTo: .caption) private var diameter: CGFloat = 7

    var body: some View {
        HStack(spacing: diameter * 0.45) {
            ForEach(Complexity.allCases) { level in
                Circle()
                    .fill(level.rawValue <= complexity.rawValue ? filledColor : Color(.systemGray4))
                    .frame(width: diameter, height: diameter)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Complexité : \(complexity.label), \(complexity.rawValue) sur 5")
    }
}

#Preview {
    VStack(alignment: .leading) {
        ForEach(Complexity.allCases) { level in
            ComplexityPipsView(complexity: level)
        }
    }
}
