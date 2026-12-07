import Foundation

/// A block-level element of the small Markdown subset supported by the app.
enum MarkdownBlock: Equatable {
    case heading(level: Int, text: String)
    case paragraph(String)
    case listItem(ListMarker, level: Int, text: String)
}

enum ListMarker: Equatable {
    case bullet
    case number(Int)
}

/// Parses block-level Markdown: ATX headings (`#` to `######`), paragraphs, and bullet
/// (`-`, `*`, `+`) or numbered (`1.`, `1)`) list items, nested by indentation (2 spaces per level).
/// Inline styles (bold, italic, links, code) are left in the text, to be rendered by
/// `AttributedString(markdown:)`.
enum MarkdownParser {
    static let maxListLevel = 3

    static func parse(_ source: String) -> [MarkdownBlock] {
        var blocks: [MarkdownBlock] = []
        var paragraphLines: [String] = []
        var isInListItem = false

        func flushParagraph() {
            guard !paragraphLines.isEmpty else { return }
            blocks.append(.paragraph(paragraphLines.joined(separator: " ")))
            paragraphLines.removeAll()
        }

        for rawLine in source.components(separatedBy: .newlines) {
            let indent = indentation(of: rawLine)
            let line = rawLine.trimmingCharacters(in: .whitespaces)

            if line.isEmpty {
                flushParagraph()
                isInListItem = false
                continue
            }

            if let heading = heading(from: line) {
                flushParagraph()
                blocks.append(heading)
                isInListItem = false
                continue
            }

            if let item = listItem(from: line) {
                flushParagraph()
                let level = min(indent / 2, maxListLevel)
                blocks.append(.listItem(item.marker, level: level, text: item.text))
                isInListItem = true
                continue
            }

            // An indented line right after a list item continues that item.
            if isInListItem, indent > 0, case let .listItem(marker, level: level, text: text)? = blocks.last {
                blocks[blocks.count - 1] = .listItem(marker, level: level, text: text + " " + line)
                continue
            }

            isInListItem = false
            paragraphLines.append(line)
        }

        flushParagraph()
        return blocks
    }

    /// Number of leading spaces, counting a tab as 4 spaces.
    private static func indentation(of line: String) -> Int {
        var count = 0
        for character in line {
            if character == " " {
                count += 1
            } else if character == "\t" {
                count += 4
            } else {
                break
            }
        }
        return count
    }

    private static func heading(from line: String) -> MarkdownBlock? {
        let hashes = line.prefix(while: { $0 == "#" }).count
        guard (1...6).contains(hashes) else { return nil }
        let rest = line.dropFirst(hashes)
        guard rest.first == " " else { return nil }
        let text = rest.trimmingCharacters(in: .whitespaces)
        guard !text.isEmpty else { return nil }
        return .heading(level: hashes, text: text)
    }

    private static func listItem(from line: String) -> (marker: ListMarker, text: String)? {
        if let first = line.first, "-*+".contains(first), line.dropFirst().first == " " {
            let text = line.dropFirst(2).trimmingCharacters(in: .whitespaces)
            guard !text.isEmpty else { return nil }
            return (marker: ListMarker.bullet, text: text)
        }

        let digits = line.prefix(while: { $0.isASCII && $0.isNumber })
        guard (1...9).contains(digits.count), let number = Int(digits) else { return nil }
        let rest = line.dropFirst(digits.count)
        guard let delimiter = rest.first, delimiter == "." || delimiter == ")",
              rest.dropFirst().first == " " else { return nil }
        let text = rest.dropFirst(2).trimmingCharacters(in: .whitespaces)
        guard !text.isEmpty else { return nil }
        return (marker: ListMarker.number(number), text: text)
    }
}
