import Foundation

/// Editable copy of a game used by the editor form.
/// Plain value type: validation and conversion to / from `BoardGame` are unit-tested.
struct GameDraft: Equatable {
    enum Issue: Hashable, CaseIterable {
        case missingName
        case playerRange
        case bestPlayerCount
        case playTimeRange
        case invalidYear

        var message: String {
            switch self {
            case .missingName:
                "Le nom est obligatoire."
            case .playerRange:
                "Le nombre minimum de joueurs doit être inférieur ou égal au maximum."
            case .bestPlayerCount:
                "Le nombre idéal doit être compris entre le minimum et le maximum."
            case .playTimeRange:
                "La durée minimum doit être inférieure ou égale à la durée maximum."
            case .invalidYear:
                "L'année doit être un nombre entre \(GameDraft.minYear) et \(GameDraft.maxYear)."
            }
        }
    }

    static let minYear = 1900
    static var maxYear: Int {
        Calendar.current.component(.year, from: .now) + 1
    }

    var id: UUID
    var name: String
    var publisher: String
    /// Free text so the field can be empty; see `parsedYear`.
    var yearText: String
    var minPlayers: Int
    var maxPlayers: Int
    var hasBestPlayerCount: Bool
    var bestPlayerCount: Int
    var minPlayTime: Int
    var maxPlayTime: Int
    var minAge: Int
    var complexity: Complexity
    var playStyles: Set<PlayStyle>
    var mechanics: [String]
    var coverImageData: Data?
    var rulesOverview: String
    var setupSteps: [SetupStep]
    var notes: String
    var status: GameStatus
    var loanedTo: String
    var loanedSince: Date
    var isFavorite: Bool

    /// A blank draft for a new game.
    init() {
        id = UUID()
        name = ""
        publisher = ""
        yearText = ""
        minPlayers = 2
        maxPlayers = 4
        hasBestPlayerCount = false
        bestPlayerCount = 3
        minPlayTime = 30
        maxPlayTime = 60
        minAge = 8
        complexity = .medium
        playStyles = []
        mechanics = []
        coverImageData = nil
        rulesOverview = ""
        setupSteps = []
        notes = ""
        status = .owned
        loanedTo = ""
        loanedSince = .now
        isFavorite = false
    }

    /// A draft pre-filled with an existing game.
    init(game: BoardGame) {
        id = game.id
        name = game.name
        publisher = game.publisher ?? ""
        yearText = game.year.map { String($0) } ?? ""
        minPlayers = game.minPlayers
        maxPlayers = game.maxPlayers
        hasBestPlayerCount = game.bestPlayerCount != nil
        bestPlayerCount = game.bestPlayerCount ?? game.minPlayers
        minPlayTime = game.minPlayTime
        maxPlayTime = game.maxPlayTime
        minAge = game.minAge
        complexity = game.complexity
        playStyles = Set(game.playStyles)
        mechanics = game.mechanics
        coverImageData = game.coverImageData
        rulesOverview = game.rulesOverview
        setupSteps = game.setupSteps
        notes = game.notes
        status = game.status
        loanedTo = game.loanedTo ?? ""
        loanedSince = game.loanedSince ?? .now
        isFavorite = game.isFavorite
    }

    // MARK: - Validation

    var issues: [Issue] {
        var issues: [Issue] = []
        if Self.trimmed(name).isEmpty {
            issues.append(.missingName)
        }
        if minPlayers > maxPlayers {
            issues.append(.playerRange)
        } else if hasBestPlayerCount, !(minPlayers...maxPlayers).contains(bestPlayerCount) {
            issues.append(.bestPlayerCount)
        }
        if minPlayTime > maxPlayTime {
            issues.append(.playTimeRange)
        }
        if !Self.trimmed(yearText).isEmpty, parsedYear == nil {
            issues.append(.invalidYear)
        }
        return issues
    }

    var isValid: Bool {
        issues.isEmpty
    }

    /// The year, or nil when the field is empty or invalid.
    var parsedYear: Int? {
        guard let year = Int(Self.trimmed(yearText)), (Self.minYear...Self.maxYear).contains(year) else {
            return nil
        }
        return year
    }

    // MARK: - Editing helpers

    /// Adds a mechanic tag, ignoring blanks and case- or accent-insensitive duplicates.
    /// Returns whether the tag was added.
    @discardableResult
    mutating func addMechanic(_ text: String) -> Bool {
        let mechanic = Self.trimmed(text)
        guard !mechanic.isEmpty else { return false }
        let isDuplicate = mechanics.contains {
            $0.compare(mechanic, options: [.caseInsensitive, .diacriticInsensitive]) == .orderedSame
        }
        guard !isDuplicate else { return false }
        mechanics.append(mechanic)
        return true
    }

    /// Setup steps with trimmed text, without empty ones. Ids and progress are kept.
    var cleanedSetupSteps: [SetupStep] {
        setupSteps.compactMap { step in
            let text = Self.trimmed(step.text)
            guard !text.isEmpty else { return nil }
            var cleaned = step
            cleaned.text = text
            return cleaned
        }
    }

    // MARK: - Conversion

    /// Writes the draft into a game. Editing a sample game makes it one of the user's games.
    func apply(to game: BoardGame) {
        game.name = Self.trimmed(name)
        game.publisher = Self.nonEmpty(publisher)
        game.year = parsedYear
        game.minPlayers = minPlayers
        game.maxPlayers = maxPlayers
        game.bestPlayerCount = hasBestPlayerCount ? bestPlayerCount : nil
        game.minPlayTime = minPlayTime
        game.maxPlayTime = maxPlayTime
        game.minAge = minAge
        game.complexity = complexity
        game.playStyles = PlayStyle.allCases.filter { playStyles.contains($0) }
        game.mechanics = mechanics
        game.coverImageData = coverImageData
        game.rulesOverview = rulesOverview.trimmingCharacters(in: .whitespacesAndNewlines)
        game.setupSteps = cleanedSetupSteps
        game.notes = notes.trimmingCharacters(in: .whitespacesAndNewlines)
        game.status = status
        if status == .loaned {
            game.loanedTo = Self.nonEmpty(loanedTo)
            game.loanedSince = loanedSince
        } else {
            game.loanedTo = nil
            game.loanedSince = nil
        }
        game.isFavorite = isFavorite
        game.isSample = false
    }

    /// Creates a new game from the draft. The caller inserts it into a model context.
    func makeGame() -> BoardGame {
        let game = BoardGame(id: id, name: "")
        apply(to: game)
        return game
    }

    private static func trimmed(_ text: String) -> String {
        text.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private static func nonEmpty(_ text: String) -> String? {
        let value = trimmed(text)
        return value.isEmpty ? nil : value
    }
}
