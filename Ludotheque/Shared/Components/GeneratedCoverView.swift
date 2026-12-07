import SwiftUI

/// Box-art-like cover drawn from a palette: flat color, a few geometric shapes and the title.
/// Decorative, hidden from VoiceOver. Shapes stay in the top part so the title remains readable.
struct GeneratedCoverView: View {
    let title: String
    let palette: CoverPalette
    var showsTitle = true

    var body: some View {
        GeometryReader { proxy in
            let side = min(proxy.size.width, proxy.size.height)
            ZStack(alignment: .bottomLeading) {
                palette.background
                CoverPatternView(pattern: palette.pattern, color: palette.shape, size: proxy.size)
                if showsTitle {
                    Text(title.uppercased())
                        .font(.system(size: max(side * 0.1, 9), weight: .heavy))
                        .foregroundStyle(palette.text)
                        .lineLimit(3)
                        .minimumScaleFactor(0.6)
                        .padding(side * 0.08)
                }
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
        }
        .accessibilityHidden(true)
    }
}

private struct CoverPatternView: View {
    let pattern: CoverPalette.Pattern
    let color: Color
    let size: CGSize

    var body: some View {
        let width = size.width
        let height = size.height
        let side = min(width, height)

        ZStack {
            switch pattern {
            case .moon:
                dot(side * 0.62, at: CGPoint(x: width * 0.86, y: height * 0.18))
                dot(side * 0.1, at: CGPoint(x: width * 0.2, y: height * 0.36), opacity: 0.6)
                dot(side * 0.06, at: CGPoint(x: width * 0.45, y: height * 0.52), opacity: 0.4)

            case .diamonds:
                diamond(side * 0.5, at: CGPoint(x: width * 0.66, y: 0))
                diamond(side * 0.32, at: CGPoint(x: width * 0.28, y: height * 0.06), opacity: 0.75)

            case .lanterns:
                lantern(side, at: CGPoint(x: width * 0.22, y: height * 0.3))
                lantern(side, at: CGPoint(x: width * 0.48, y: height * 0.22), opacity: 0.75)
                lantern(side, at: CGPoint(x: width * 0.74, y: height * 0.36), opacity: 0.55)

            case .band:
                Rectangle()
                    .fill(color)
                    .frame(width: width * 1.6, height: side * 0.2)
                    .rotationEffect(.degrees(-14))
                    .position(x: width / 2, y: height * 0.38)

            case .bubbles:
                ring(side * 0.3, lineWidth: side * 0.03, at: CGPoint(x: width * 0.72, y: height * 0.26))
                ring(side * 0.14, lineWidth: side * 0.02, at: CGPoint(x: width * 0.42, y: height * 0.42))

            case .planet:
                dot(side * 0.42, at: CGPoint(x: width * 0.5, y: height * 0.34))
                Capsule()
                    .stroke(color.opacity(0.6), lineWidth: side * 0.025)
                    .frame(width: side * 0.75, height: side * 0.16)
                    .rotationEffect(.degrees(-12))
                    .position(x: width * 0.5, y: height * 0.34)
            }
        }
        .frame(width: width, height: height)
    }

    private func dot(_ diameter: CGFloat, at point: CGPoint, opacity: Double = 1) -> some View {
        Circle()
            .fill(color.opacity(opacity))
            .frame(width: diameter, height: diameter)
            .position(point)
    }

    private func diamond(_ side: CGFloat, at point: CGPoint, opacity: Double = 1) -> some View {
        Rectangle()
            .fill(color.opacity(opacity))
            .frame(width: side, height: side)
            .rotationEffect(.degrees(45))
            .position(point)
    }

    private func lantern(_ side: CGFloat, at point: CGPoint, opacity: Double = 1) -> some View {
        RoundedRectangle(cornerRadius: side * 0.06, style: .continuous)
            .fill(color.opacity(opacity))
            .frame(width: side * 0.16, height: side * 0.21)
            .position(point)
    }

    private func ring(_ diameter: CGFloat, lineWidth: CGFloat, at point: CGPoint) -> some View {
        Circle()
            .stroke(color, lineWidth: lineWidth)
            .frame(width: diameter, height: diameter)
            .position(point)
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
