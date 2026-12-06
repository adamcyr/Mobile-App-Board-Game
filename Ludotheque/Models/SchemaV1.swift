import Foundation
import SwiftData

/// First shipped version of the persistent schema.
///
/// Never modify this schema once shipped: copy it into `SchemaV2`, change the copy,
/// add a migration stage to `LudothequeMigrationPlan` and repoint the `BoardGame` typealias.
///
/// CloudKit compatibility: no unique constraints, every property has a default or is optional.
enum SchemaV1: VersionedSchema {
    static let versionIdentifier = Schema.Version(1, 0, 0)

    static var models: [any PersistentModel.Type] {
        [BoardGame.self]
    }

    @Model
    final class BoardGame {
        /// Stable identifier, used to match games during import / export.
        var id: UUID = UUID()
        var name: String = ""

        var minPlayers: Int = 1
        var maxPlayers: Int = 4
        var bestPlayerCount: Int?

        /// Play time bounds, in minutes.
        var minPlayTime: Int = 30
        var maxPlayTime: Int = 60
        var minAge: Int = 8

        /// Raw value of `Complexity` (1...5). Use the `complexity` accessor.
        var complexityRaw: Int = Complexity.medium.rawValue
        /// Raw values of `PlayStyle`. Use the `playStyles` accessor.
        var playStylesRaw: [String] = []
        /// Free-form mechanic tags (e.g. "Deck-building").
        var mechanics: [String] = []

        var publisher: String?
        var year: Int?

        @Attribute(.externalStorage)
        var coverImageData: Data?

        /// Rules overview, written in Markdown.
        var rulesOverview: String = ""
        /// Ordered setup steps. The `isDone` flag persists the checklist progress.
        var setupSteps: [SetupStep] = []
        var notes: String = ""

        /// Raw value of `GameStatus`. Use the `status` accessor.
        var statusRaw: String = GameStatus.owned.rawValue
        var loanedTo: String?
        var loanedSince: Date?

        var isFavorite: Bool = false
        var dateAdded: Date = Date.now
        /// True for the example games inserted on first launch.
        var isSample: Bool = false

        init(
            id: UUID = UUID(),
            name: String,
            minPlayers: Int = 1,
            maxPlayers: Int = 4,
            bestPlayerCount: Int? = nil,
            minPlayTime: Int = 30,
            maxPlayTime: Int = 60,
            minAge: Int = 8,
            complexity: Complexity = .medium,
            playStyles: [PlayStyle] = [],
            mechanics: [String] = [],
            publisher: String? = nil,
            year: Int? = nil,
            coverImageData: Data? = nil,
            rulesOverview: String = "",
            setupSteps: [SetupStep] = [],
            notes: String = "",
            status: GameStatus = .owned,
            loanedTo: String? = nil,
            loanedSince: Date? = nil,
            isFavorite: Bool = false,
            dateAdded: Date = .now,
            isSample: Bool = false
        ) {
            self.id = id
            self.name = name
            self.minPlayers = minPlayers
            self.maxPlayers = maxPlayers
            self.bestPlayerCount = bestPlayerCount
            self.minPlayTime = minPlayTime
            self.maxPlayTime = maxPlayTime
            self.minAge = minAge
            self.complexityRaw = complexity.rawValue
            self.playStylesRaw = playStyles.map(\.rawValue)
            self.mechanics = mechanics
            self.publisher = publisher
            self.year = year
            self.coverImageData = coverImageData
            self.rulesOverview = rulesOverview
            self.setupSteps = setupSteps
            self.notes = notes
            self.statusRaw = status.rawValue
            self.loanedTo = loanedTo
            self.loanedSince = loanedSince
            self.isFavorite = isFavorite
            self.dateAdded = dateAdded
            self.isSample = isSample
        }
    }
}
