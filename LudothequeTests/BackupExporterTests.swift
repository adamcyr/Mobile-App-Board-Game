import Foundation
import SwiftData
import Testing
@testable import Ludotheque

@MainActor
struct BackupExporterTests {
    private let reference = Date(timeIntervalSince1970: 1_796_000_000)

    private func fullGame() -> BoardGame {
        BoardGame(
            name: "Cascadia",
            minPlayers: 1,
            maxPlayers: 4,
            bestPlayerCount: 3,
            minPlayTime: 30,
            maxPlayTime: 45,
            minAge: 10,
            complexity: .easy,
            playStyles: [.competitive, .solo],
            mechanics: ["Draft", "Placement de tuiles"],
            publisher: "Flatout Games",
            year: 2021,
            coverImageData: Data([0xFF, 0xD8, 0xFF]),
            rulesOverview: "## But du jeu\nCréer le plus bel écosystème.",
            setupSteps: [SetupStep(text: "Mélanger les tuiles", isDone: true), SetupStep(text: "Distribuer")],
            notes: "Préféré de la famille",
            status: .loaned,
            loanedTo: "Camille",
            loanedSince: reference,
            isFavorite: true,
            dateAdded: reference
        )
    }

    @Test func roundTripKeepsEveryField() throws {
        let original = fullGame()
        let document = BackupExporter.document(for: [original], includesCovers: true, exportedAt: reference)
        let decoded = try BackupDocument.decode(from: document.encoded())

        let container = try AppModelContainer.make(inMemory: true)
        _ = try BackupImporter.importGames(from: decoded, into: container.mainContext)
        let game = try #require(try container.mainContext.fetch(FetchDescriptor<BoardGame>()).first)

        #expect(decoded.exportedAt == reference)
        #expect(game.id == original.id)
        #expect(game.name == original.name)
        #expect(game.minPlayers == 1)
        #expect(game.maxPlayers == 4)
        #expect(game.bestPlayerCount == 3)
        #expect(game.minPlayTime == 30)
        #expect(game.maxPlayTime == 45)
        #expect(game.minAge == 10)
        #expect(game.complexity == .easy)
        #expect(game.playStyles == [.competitive, .solo])
        #expect(game.mechanics == ["Draft", "Placement de tuiles"])
        #expect(game.publisher == "Flatout Games")
        #expect(game.year == 2021)
        #expect(game.coverImageData == Data([0xFF, 0xD8, 0xFF]))
        #expect(game.rulesOverview == original.rulesOverview)
        #expect(game.setupSteps.map(\.text) == ["Mélanger les tuiles", "Distribuer"])
        #expect(game.setupSteps.map(\.isDone) == [true, false])
        #expect(game.notes == "Préféré de la famille")
        #expect(game.status == .loaned)
        #expect(game.loanedTo == "Camille")
        #expect(game.loanedSince == reference)
        #expect(game.isFavorite)
        #expect(game.dateAdded == reference)
    }

    @Test func leavesCoversOutWhenAsked() {
        let document = BackupExporter.document(for: [fullGame()], includesCovers: false)
        #expect(document.games.first?.coverImage == nil)
    }

    @Test func importingAFileWithoutCoversKeepsTheCurrentPhoto() throws {
        let container = try AppModelContainer.make(inMemory: true)
        let game = fullGame()
        container.mainContext.insert(game)

        let document = BackupExporter.document(for: [game], includesCovers: false)
        _ = try BackupImporter.importGames(from: document, into: container.mainContext)

        #expect(game.coverImageData == Data([0xFF, 0xD8, 0xFF]))
    }

    @Test func leavesSampleGamesOutAndSortsByName() {
        let games = [BoardGame(name: "Zombicide"), SampleGames.moonGardeners(), BoardGame(name: "Azul")]
        let document = BackupExporter.document(for: games, includesCovers: true)
        #expect(document.games.map(\.name) == ["Azul", "Zombicide"])
    }

    @Test func namesTheFileWithTheDate() throws {
        let utc = try #require(TimeZone(identifier: "UTC"))
        #expect(BackupExporter.fileName(for: reference, timeZone: utc) == "Ludotheque-2026-11-30.json")
    }

    @Test func writesTheFile() throws {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: directory) }
        let document = BackupExporter.document(for: [fullGame()], includesCovers: true, exportedAt: reference)

        let file = try BackupExporter.write(document, in: directory)

        let data = try Data(contentsOf: file.url)
        #expect(file.byteCount == data.count)
        #expect(file.gameCount == 1)
        #expect(file.url.pathExtension == "json")
        #expect(try BackupDocument.decode(from: data) == document)
    }
}
