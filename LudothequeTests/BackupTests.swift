import Foundation
import SwiftData
import Testing
@testable import Ludotheque

struct BackupDocumentTests {
    private func decode(_ json: String) throws -> BackupDocument {
        try BackupDocument.decode(from: Data(json.utf8))
    }

    @Test func decodesAMinimalFile() throws {
        let document = try decode(#"{ "games": [ { "name": "Azul" } ] }"#)
        #expect(document.formatVersion == BackupDocument.currentFormatVersion)
        #expect(document.games.count == 1)
        #expect(document.games.first?.name == "Azul")
        #expect(document.games.first?.id == nil)
        #expect(document.games.first?.minPlayers == nil)
    }

    @Test func decodesAllFields() throws {
        let document = try decode(#"""
        {
          "formatVersion": 1,
          "exportedAt": "2026-12-09T10:00:00Z",
          "games": [{
            "id": "6B1C7F0E-3A5D-4C5E-9F7A-1D2B3C4D5E6F",
            "name": "Cascadia",
            "minPlayers": 1, "maxPlayers": 4, "bestPlayerCount": 3,
            "minPlayTime": 30, "maxPlayTime": 45, "minAge": 10,
            "complexity": 2,
            "playStyles": ["competitive", "solo"],
            "mechanics": ["Draft", "Placement de tuiles"],
            "publisher": "Flatout Games", "year": 2021,
            "setupSteps": [{ "text": "Mélanger les tuiles" }],
            "status": "owned", "isFavorite": true,
            "unknownField": "ignored"
          }]
        }
        """#)
        let game = try #require(document.games.first)
        #expect(game.id == UUID(uuidString: "6B1C7F0E-3A5D-4C5E-9F7A-1D2B3C4D5E6F"))
        #expect(game.bestPlayerCount == 3)
        #expect(game.playStyles == ["competitive", "solo"])
        #expect(game.setupSteps == [BackupGame.Step(text: "Mélanger les tuiles", isDone: nil)])
        #expect(game.isFavorite == true)
        #expect(document.exportedAt != nil)
    }

    @Test func rejectsANewerFormat() {
        #expect(throws: BackupError.unsupportedVersion(99)) {
            try decode(#"{ "formatVersion": 99, "games": [] }"#)
        }
    }

    @Test(arguments: ["", "not json", #"{ "games": [ { "minPlayers": 2 } ] }"#, "[]"])
    func rejectsUnreadableFiles(json: String) {
        #expect(throws: BackupError.unreadableFile) {
            try decode(json)
        }
    }
}

@MainActor
struct BackupImporterTests {
    private let container: ModelContainer
    private let context: ModelContext

    init() throws {
        container = try AppModelContainer.make(inMemory: true)
        context = container.mainContext
    }

    private func allGames() throws -> [BoardGame] {
        try context.fetch(FetchDescriptor<BoardGame>(sortBy: [SortDescriptor(\.name)]))
    }

    @Test func addsNewGamesWithTheirFields() throws {
        let id = UUID()
        var entry = BackupGame(id: id, name: "  Cascadia ")
        entry.minPlayers = 1
        entry.maxPlayers = 4
        entry.bestPlayerCount = 3
        entry.complexity = 2
        entry.playStyles = ["solo", "competitive", "unknown"]
        entry.mechanics = ["Draft", " draft ", ""]
        entry.publisher = "Flatout Games"

        let summary = try BackupImporter.importGames(from: BackupDocument(games: [entry]), into: context)

        #expect(summary == BackupImporter.Summary(added: 1, updated: 0, skipped: 0))
        let game = try #require(try allGames().first)
        #expect(game.id == id)
        #expect(game.name == "Cascadia")
        #expect(game.bestPlayerCount == 3)
        #expect(game.complexity == .easy)
        #expect(game.playStyles == [.competitive, .solo])
        #expect(game.mechanics == ["Draft"])
        #expect(game.publisher == "Flatout Games")
        #expect(!game.isSample)
    }

    @Test func updatesGamesWithTheSameIDAndKeepsMissingFields() throws {
        let game = SampleGames.moonGardeners()
        context.insert(game)
        let rules = game.rulesOverview

        var entry = BackupGame(id: game.id, name: "Jardiniers (édition 2)")
        entry.maxPlayers = 5
        _ = try BackupImporter.importGames(from: BackupDocument(games: [entry]), into: context)

        let games = try allGames()
        #expect(games.count == 1)
        #expect(games.first?.name == "Jardiniers (édition 2)")
        #expect(games.first?.maxPlayers == 5)
        #expect(games.first?.minPlayers == 1)
        #expect(games.first?.rulesOverview == rules)
        #expect(games.first?.isFavorite == true)
    }

    @Test func importingTwiceDoesNotDuplicate() throws {
        let document = BackupDocument(games: [BackupGame(id: UUID(), name: "Azul")])
        _ = try BackupImporter.importGames(from: document, into: context)
        let summary = try BackupImporter.importGames(from: document, into: context)

        #expect(summary == BackupImporter.Summary(added: 0, updated: 1, skipped: 0))
        #expect(try allGames().count == 1)
    }

    @Test func gamesWithoutIDAreAlwaysAdded() throws {
        let document = BackupDocument(games: [BackupGame(name: "Azul"), BackupGame(name: "Azul")])
        let summary = try BackupImporter.importGames(from: document, into: context)
        #expect(summary.added == 2)
    }

    @Test func skipsEntriesWithoutName() throws {
        let document = BackupDocument(games: [BackupGame(name: "   "), BackupGame(name: "Root")])
        let summary = try BackupImporter.importGames(from: document, into: context)
        #expect(summary == BackupImporter.Summary(added: 1, updated: 0, skipped: 1))
    }

    @Test func correctsInconsistentValues() throws {
        var entry = BackupGame(name: "Jeu bancal")
        entry.minPlayers = 0
        entry.maxPlayers = -3
        entry.bestPlayerCount = 6
        entry.minPlayTime = 90
        entry.maxPlayTime = 30
        entry.complexity = 9
        entry.status = "lost"
        entry.loanedTo = "Alex"
        _ = try BackupImporter.importGames(from: BackupDocument(games: [entry]), into: context)

        let game = try #require(try allGames().first)
        #expect(game.minPlayers == 1)
        #expect(game.maxPlayers == 1)
        #expect(game.bestPlayerCount == nil)
        #expect(game.maxPlayTime == 90)
        #expect(game.complexity == .expert)
        #expect(game.status == .owned)
        #expect(game.loanedTo == nil)
    }

    @Test func describesTheSummaryInFrench() {
        let text = BackupSection.describe(BackupImporter.Summary(added: 3, updated: 1, skipped: 0))
        #expect(text == "3 jeux ajoutés, 1 jeu mis à jour.")
        let withDeletion = BackupSection.describe(BackupImporter.Summary(added: 0, updated: 2, skipped: 1, deleted: 5))
        #expect(withDeletion == "0 jeux ajoutés, 2 jeux mis à jour, 5 jeux supprimés, 1 entrée sans nom ignorée.")
    }

    @Test func mergeNeverDeletes() throws {
        context.insert(BoardGame(name: "Absent du fichier"))
        let summary = try BackupImporter.importGames(from: BackupDocument(games: [BackupGame(name: "Azul")]), into: context)

        #expect(summary.deleted == 0)
        #expect(try allGames().map(\.name) == ["Absent du fichier", "Azul"])
    }

    @Test func replaceDeletesGamesAbsentFromTheFileAndUpdatesTheOthers() throws {
        let kept = BoardGame(name: "Azul", isFavorite: true)
        context.insert(kept)
        context.insert(BoardGame(name: "Absent du fichier"))
        try context.save()

        var entry = BackupGame(id: kept.id, name: "Azul")
        entry.maxPlayers = 3
        let document = BackupDocument(games: [entry, BackupGame(name: "Cascadia")])
        let summary = try BackupImporter.importGames(from: document, into: context, mode: .replace)

        #expect(summary == BackupImporter.Summary(added: 1, updated: 1, skipped: 0, deleted: 1))
        let games = try allGames()
        #expect(games.map(\.name) == ["Azul", "Cascadia"])
        #expect(games.first?.maxPlayers == 3)
        #expect(games.first?.isFavorite == true)
    }

    @Test(arguments: [BackupImporter.Mode.merge, .replace])
    func previewMatchesTheActualImport(mode: BackupImporter.Mode) throws {
        let present = BoardGame(name: "Azul")
        context.insert(present)
        context.insert(BoardGame(name: "Absent du fichier"))
        try context.save()

        let newID = UUID()
        let document = BackupDocument(games: [
            BackupGame(id: present.id, name: "Azul"),
            BackupGame(id: newID, name: "Cascadia"),
            BackupGame(id: newID, name: "Cascadia (doublon)"),
            BackupGame(name: "Sans id"),
            BackupGame(name: "  "),
        ])
        let existingIDs = Set(try allGames().map(\.id))
        let preview = BackupImporter.summary(of: document, existingIDs: existingIDs, mode: mode)

        let summary = try BackupImporter.importGames(from: document, into: context, mode: mode)

        #expect(preview == summary)
        #expect(summary.deleted == (mode == .replace ? 1 : 0))
    }
}
