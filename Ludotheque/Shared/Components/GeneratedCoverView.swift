import SwiftUI

/// Sober cover drawn when a game has no photo: a deep color, a thin inset frame,
/// a small die and the title. Decorative, hidden from VoiceOver.
struct GeneratedCoverView: View {
    let title: String
    let palette: CoverPalette
    var showsTitle = true

    var body: some View {
        GeometryReader { proxy in
            let side = min(proxy.size.width, proxy.size.height)

            ZStack(alignment: .bottomLeading) {
                palette.background
                // Soft light from the top, like a printed box.
                LinearGradient(colors: [.white.opacity(0.14), .clear], startPoint: .top, endPoint: .center)

                RoundedRectangle(cornerRadius: side * 0.04, style: .continuous)
                    .strokeBorder(palette.shape.opacity(0.55), lineWidth: max(1, side * 0.008))
                    .padding(side * 0.05)

                VStack(alignment: .leading, spacing: side * 0.045) {
                    Image(systemName: "die.face.5")
                        .font(.system(size: max(side * 0.09, 8), weight: .regular))
                        .foregroundStyle(palette.shape)
                    Spacer(minLength: 0)
                    if showsTitle {
                        Capsule()
                            .fill(palette.shape)
                            .frame(width: side * 0.14, height: max(1.5, side * 0.014))
                        Text(title)
                            .font(.system(size: max(side * 0.11, 9), weight: .bold, design: .serif))
                            .foregroundStyle(palette.text)
                            .lineLimit(3)
                            .minimumScaleFactor(0.55)
                    }
                }
                .padding(side * 0.12)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
        }
        .accessibilityHidden(true)
    }
}

#Preview {
    ScrollView {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())]) {
            ForEach(Array(CoverPalette.all.enumerated()), id: \.offset) { _, palette in
                GeneratedCoverView(title: "Les Jardiniers de la Lune", palette: palette)
                    .aspectRatio(1, contentMode: .fit)
                    .clipShape(RoundedRectangle(cornerRadius: DesignTokens.coverRadius, style: .continuous))
            }
        }
        .padding()
    }
}
