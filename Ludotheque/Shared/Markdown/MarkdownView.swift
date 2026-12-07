import SwiftUI

/// Renders the Markdown subset parsed by `MarkdownParser`, using text styles (Dynamic Type).
struct MarkdownView: View {
    private let blocks: [MarkdownBlock]

    init(_ source: String) {
        blocks = MarkdownParser.parse(source)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            ForEach(Array(blocks.enumerated()), id: \.offset) { _, block in
                MarkdownBlockView(block: block)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

private struct MarkdownBlockView: View {
    let block: MarkdownBlock

    @ScaledMetric(relativeTo: .body) private var indentWidth: CGFloat = 20

    var body: some View {
        switch block {
        case let .heading(level: level, text: text):
            Text(Self.inline(text))
                .font(Self.font(forHeadingLevel: level))
                .padding(.top, 8)
                .accessibilityAddTraits(.isHeader)

        case let .paragraph(text):
            Text(Self.inline(text))

        case let .listItem(marker, level: level, text: text):
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(Self.markerText(marker, level: level))
                    .monospacedDigit()
                    .foregroundStyle(.secondary)
                Text(Self.inline(text))
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.leading, CGFloat(level) * indentWidth)
            .accessibilityElement(children: .combine)
        }
    }

    /// Renders inline Markdown (bold, italic, links, code); falls back to plain text.
    private static func inline(_ text: String) -> AttributedString {
        let options = AttributedString.MarkdownParsingOptions(interpretedSyntax: .inlineOnlyPreservingWhitespace)
        return (try? AttributedString(markdown: text, options: options)) ?? AttributedString(text)
    }

    private static func font(forHeadingLevel level: Int) -> Font {
        switch level {
        case 1: .title2.bold()
        case 2: .title3.bold()
        default: .headline
        }
    }

    private static func markerText(_ marker: ListMarker, level: Int) -> String {
        switch marker {
        case .bullet: level == 0 ? "•" : "◦"
        case let .number(number): "\(number)."
        }
    }
}

#Preview {
    ScrollView {
        MarkdownView("""
        ## But du jeu
        Faire **fleurir** le jardin avant la *marée*.

        ## Tour
        1. Piocher
        2. Jouer :
           - une tuile
           - ou une carte
        """)
        .padding()
    }
}
