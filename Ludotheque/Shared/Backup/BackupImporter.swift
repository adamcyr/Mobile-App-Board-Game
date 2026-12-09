import Foundation
import SwiftData

extension BackupGame {
    /// Writes the fields present in the file into a game, keeping the current value of the
    /// missing ones. Out-of-range values are corrected so the game always stays valid.
    func apply(to game: BoardGame) {
        game.name = trimmedName

        if let minPlayers { game.minPlayers = max(1, minPlayers) }
        if let maxPlayers { game.maxPlayers = maxPlayers }
        game.maxPlayers = max(game.maxPlayers, game.minPlayers)
        if let bestPlayerCount { game.bestPlayerCount = bestPlayerCount }
        if let best = game.bestPlayerCount, !(game.minPlayers...game.maxPlayers).contains(best) {
            game.bestPlayerCount = nil
        }

        if let minPlayTime { game.minPlayTime = max(1, minPlayTime) }
        if let maxPlayTime { game.maxPlayTime = maxPlayTime }
        game.maxPlayTime = max(game.maxPlayTime, game.minPlayTime)
        if let minAge { game.minAge = max(0, minAge) }

        if let complexity { game.complexity = Complexity(clamping: complexity) }
        if let playStyles { game.playStyles = PlayStyle.decode(playStyles) }
        if let mechanics { game.mechanics = Self.cleanedTags(mechanics) }
        if let publisher { game.publisher = Self.nonEmpty(publisher) }
        if let year { game.year = year }
        if let coverImage { game.coverImageData = coverImage }
        if let rulesOverview { game.rulesOverview = rulesOverview }
        if let setupSteps {
            game.setupSteps = setupSteps.compactMap { step in
                Self.nonEmpty(step.text).map { SetupStep(text: $0, isDone: step.isDone ?? false) }
            }
        }
        if let notes { game.notes = notes }

        if let status { game.status = GameStatus(rawValue: status) ?? .owned }
        if let loanedTo { game.loanedTo = Self.nonEmpty(loanedTo) }
        if let loanedSince { game.loanedSince = loanedSince }
        if game.status != .loaned {
            game.loanedTo = nil
            game.loanedSince = nil
        }

        if let isFavorite { game.isFavorite = isFavorite }
        if let dateAdded { game.dateAdded = dateAdded }
        game.isSample = false
    }

    private static func nonEmpty(_ text: String) -> String? {
        let value = text.trimmingCharacters(in: .whitespacesAndNewlines)
        return value.isEmpty ? nil : value
    }

    /// Trimmed, non-empty tags without case- or accent-insensitive duplicates.
    private static func cleanedTags(_ tags: [String]) -> [String] {
        var result: [String] = []
        for tag in tags.compactMap(nonEmpty) {
            let isDuplicate = result.contains {
                $0.compare(tag, options: [.caseInsensitive, .diacriticInsensitive]) == .orderedSame
            }
            if !isDuplicate {
                result.append(tag)
            }
        }
        return result
    }
}

/// Imports a backup into the store, matching games by id: games already present are updated
/// (a field missing from the file keeps its current value), the others are added.
/// `merge` never deletes anything; `replace` also deletes the games that are not in the file.
@MainActor
enum BackupImporter {
    enum Mode {
        case merge
        case replace
    }

    struct Summary: Equatable {
        var added = 0
        var updated = 0
        /// Entries without a name.
        var skipped = 0
        /// Games absent from the file, deleted by `replace`.
        var deleted = 0
    }

    /// What an import would do, without touching the store (shown before confirming).
    nonisolated static func summary(of document: BackupDocument, existingIDs: Set<UUID>, mode: Mode) -> Summary {
        var summary = Summary()
        var knownIDs = existingIDs
        if mode == .replace {
            let fileIDs = fileIDs(in: document)
            summary.deleted = existingIDs.subtracting(fileIDs).count
            knownIDs = existingIDs.intersection(fileIDs)
        }
        for entry in document.games {
            if entry.trimmedName.isEmpty {
                summary.skipped += 1
            } else if let id = entry.id, knownIDs.contains(id) {
                summary.updated += 1
            } else {
                summary.added += 1
                if let id = entry.id {
                    knownIDs.insert(id)
                }
            }
        }
        return summary
    }

    static func importGames(
        from document: BackupDocument,
        into context: ModelContext,
        mode: Mode = .merge
    ) throws -> Summary {
        var existing = try context.fetch(FetchDescriptor<BoardGame>())
        var summary = Summary()

        if mode == .replace {
            let fileIDs = fileIDs(in: document)
            for game in existing where !fileIDs.contains(game.id) {
                context.delete(game)
                summary.deleted += 1
            }
            existing.removeAll { !fileIDs.contains($0.id) }
        }

        var gamesByID = Dictionary(existing.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        for entry in document.games {
            guard !entry.trimmedName.isEmpty else {
                summary.skipped += 1
                continue
            }
            if let id = entry.id, let game = gamesByID[id] {
                entry.apply(to: game)
                summary.updated += 1
            } else {
                let game = BoardGame(id: entry.id ?? UUID(), name: entry.trimmedName)
                entry.apply(to: game)
                context.insert(game)
                gamesByID[game.id] = game
                summary.added += 1
            }
        }

        try context.save()
        return summary
    }

    /// Ids of the named entries of the file.
    private nonisolated static func fileIDs(in document: BackupDocument) -> Set<UUID> {
        Set(document.games.filter { !$0.trimmedName.isEmpty }.compactMap(\.id))
    }
}
