import Foundation

extension BackupGame {
    /// A complete copy of a game for a backup file. Without `includesCover` the photo is left out,
    /// so importing the file later keeps the photos already in the app.
    init(game: BoardGame, includesCover: Bool) {
        self.init(id: game.id, name: game.name)
        minPlayers = game.minPlayers
        maxPlayers = game.maxPlayers
        bestPlayerCount = game.bestPlayerCount
        minPlayTime = game.minPlayTime
        maxPlayTime = game.maxPlayTime
        minAge = game.minAge
        complexity = game.complexity.rawValue
        playStyles = game.playStyles.map(\.rawValue)
        mechanics = game.mechanics
        publisher = game.publisher
        year = game.year
        coverImage = includesCover ? game.coverImageData : nil
        rulesOverview = game.rulesOverview
        setupSteps = game.setupSteps.map { Step(text: $0.text, isDone: $0.isDone) }
        notes = game.notes
        status = game.status.rawValue
        loanedTo = game.loanedTo
        loanedSince = game.loanedSince
        isFavorite = game.isFavorite
        dateAdded = game.dateAdded
    }
}

extension BackupDocument {
    /// Pretty-printed JSON with sorted keys, ISO 8601 dates and Base64 images.
    func encoded() throws -> Data {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes]
        encoder.dateEncodingStrategy = .iso8601
        return try encoder.encode(self)
    }
}

/// Builds and writes the backup file of the collection.
enum BackupExporter {
    struct ExportedFile: Equatable {
        let url: URL
        let byteCount: Int
        let gameCount: Int
    }

    /// The user's games sorted by name. Sample games are left out.
    static func document(for games: [BoardGame], includesCovers: Bool, exportedAt: Date = .now) -> BackupDocument {
        let entries = games
            .filter { !$0.isSample }
            .sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
            .map { BackupGame(game: $0, includesCover: includesCovers) }
        return BackupDocument(exportedAt: exportedAt, games: entries)
    }

    /// "Ludotheque-2026-12-09.json"
    static func fileName(for date: Date, timeZone: TimeZone = .current) -> String {
        let formatter = DateFormatter()
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = timeZone
        formatter.dateFormat = "yyyy-MM-dd"
        return "Ludotheque-\(formatter.string(from: date)).json"
    }

    /// Writes the document to a temporary folder, ready to be shared or saved to Files.
    static func write(
        _ document: BackupDocument,
        in directory: URL = FileManager.default.temporaryDirectory
    ) throws -> ExportedFile {
        let folder = directory.appendingPathComponent("Export", isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let url = folder.appendingPathComponent(fileName(for: document.exportedAt ?? .now))
        let data = try document.encoded()
        try data.write(to: url, options: .atomic)
        return ExportedFile(url: url, byteCount: data.count, gameCount: document.games.count)
    }
}
