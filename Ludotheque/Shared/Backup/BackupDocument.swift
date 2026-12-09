import Foundation

/// The JSON backup / import file.
///
/// A DTO layer decoupled from the SwiftData models: adding a model field does not change the
/// file format. Every game field except the name is optional, so a partial file (for example
/// characteristics only) can be imported; a missing field keeps the game's current value.
struct BackupDocument: Codable, Equatable {
    static let currentFormatVersion = 1

    var formatVersion: Int
    var exportedAt: Date?
    var games: [BackupGame]

    init(formatVersion: Int = currentFormatVersion, exportedAt: Date? = nil, games: [BackupGame]) {
        self.formatVersion = formatVersion
        self.exportedAt = exportedAt
        self.games = games
    }

    private enum CodingKeys: String, CodingKey {
        case formatVersion, exportedAt, games
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        formatVersion = try container.decodeIfPresent(Int.self, forKey: .formatVersion) ?? Self.currentFormatVersion
        exportedAt = try container.decodeIfPresent(Date.self, forKey: .exportedAt)
        games = try container.decodeIfPresent([BackupGame].self, forKey: .games) ?? []
    }

    /// Reads a backup file. Dates are ISO 8601, the cover image is Base64.
    static func decode(from data: Data) throws -> BackupDocument {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        let document: BackupDocument
        do {
            document = try decoder.decode(BackupDocument.self, from: data)
        } catch {
            throw BackupError.unreadableFile
        }
        guard document.formatVersion <= currentFormatVersion else {
            throw BackupError.unsupportedVersion(document.formatVersion)
        }
        return document
    }
}

/// One game in a backup file.
struct BackupGame: Codable, Equatable {
    struct Step: Codable, Equatable {
        var text: String
        var isDone: Bool?
    }

    /// Matches an existing game on import. A game without id is always added.
    var id: UUID?
    var name: String
    var minPlayers: Int?
    var maxPlayers: Int?
    var bestPlayerCount: Int?
    var minPlayTime: Int?
    var maxPlayTime: Int?
    var minAge: Int?
    /// 1...5, see `Complexity`.
    var complexity: Int?
    /// Raw values of `PlayStyle` (cooperative, competitive, semiCooperative, teams, solo).
    var playStyles: [String]?
    var mechanics: [String]?
    var publisher: String?
    var year: Int?
    var coverImage: Data?
    /// Markdown.
    var rulesOverview: String?
    var setupSteps: [Step]?
    var notes: String?
    /// Raw value of `GameStatus` (owned, wishlist, loaned).
    var status: String?
    var loanedTo: String?
    var loanedSince: Date?
    var isFavorite: Bool?
    var dateAdded: Date?

    init(id: UUID? = nil, name: String) {
        self.id = id
        self.name = name
    }

    var trimmedName: String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}

enum BackupError: LocalizedError, Equatable {
    case unreadableFile
    case unsupportedVersion(Int)

    var errorDescription: String? {
        switch self {
        case .unreadableFile:
            "Ce fichier n'est pas une sauvegarde Ludothèque valide."
        case let .unsupportedVersion(version):
            "Ce fichier a été créé par une version plus récente de l'app (format \(version)). Mets l'app à jour."
        }
    }
}
