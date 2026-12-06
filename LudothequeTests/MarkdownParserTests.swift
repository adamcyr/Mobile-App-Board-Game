import Testing
@testable import Ludotheque

struct MarkdownParserTests {
    @Test func parsesHeadingsOfEachLevel() {
        let blocks = MarkdownParser.parse("# Titre\n## Sous-titre\n###### Petit")
        #expect(blocks == [
            .heading(level: 1, text: "Titre"),
            .heading(level: 2, text: "Sous-titre"),
            .heading(level: 6, text: "Petit"),
        ])
    }

    @Test func requiresASpaceAfterHashes() {
        #expect(MarkdownParser.parse("#hashtag") == [.paragraph("#hashtag")])
    }

    @Test func joinsParagraphLinesAndSplitsOnBlankLines() {
        let blocks = MarkdownParser.parse("Première ligne\nsuite du paragraphe.\n\nDeuxième paragraphe.")
        #expect(blocks == [
            .paragraph("Première ligne suite du paragraphe."),
            .paragraph("Deuxième paragraphe."),
        ])
    }

    @Test func parsesBulletAndNumberedItems() {
        let blocks = MarkdownParser.parse("- un\n* deux\n+ trois\n1. premier\n2) second")
        #expect(blocks == [
            .listItem(.bullet, level: 0, text: "un"),
            .listItem(.bullet, level: 0, text: "deux"),
            .listItem(.bullet, level: 0, text: "trois"),
            .listItem(.number(1), level: 0, text: "premier"),
            .listItem(.number(2), level: 0, text: "second"),
        ])
    }

    @Test func nestsListItemsByIndentation() {
        let blocks = MarkdownParser.parse("1. Fouiller :\n   - si mensonge\n    - très profond\n          - trop profond")
        #expect(blocks == [
            .listItem(.number(1), level: 0, text: "Fouiller :"),
            .listItem(.bullet, level: 1, text: "si mensonge"),
            .listItem(.bullet, level: 2, text: "très profond"),
            .listItem(.bullet, level: MarkdownParser.maxListLevel, text: "trop profond"),
        ])
    }

    @Test func appendsIndentedContinuationLinesToTheListItem() {
        let blocks = MarkdownParser.parse("- Placer le plateau\n  au centre de la table\nNouveau paragraphe")
        #expect(blocks == [
            .listItem(.bullet, level: 0, text: "Placer le plateau au centre de la table"),
            .paragraph("Nouveau paragraphe"),
        ])
    }

    @Test func keepsInlineMarkupAndDoesNotTreatBoldAsABullet() {
        #expect(MarkdownParser.parse("**Gras** au début") == [.paragraph("**Gras** au début")])
        #expect(MarkdownParser.parse("- **Victoire** immédiate") == [.listItem(.bullet, level: 0, text: "**Victoire** immédiate")])
    }

    @Test func ignoresEmptyInput() {
        #expect(MarkdownParser.parse("").isEmpty)
        #expect(MarkdownParser.parse("\n\n   \n").isEmpty)
    }

    @Test func parsesEverySampleGameIntoHeadingsAndContent() {
        for game in SampleGames.makeAll() {
            let blocks = MarkdownParser.parse(game.rulesOverview)
            let headings = blocks.filter {
                if case .heading = $0 { return true }
                return false
            }
            #expect(headings.count == 3, "\(game.name)")
            #expect(blocks.count > headings.count, "\(game.name)")
        }
    }
}
