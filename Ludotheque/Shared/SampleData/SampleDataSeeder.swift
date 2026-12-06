import Foundation
import SwiftData

/// Inserts the example games on first launch and removes them on request.
enum SampleDataSeeder {
    static let didSeedKey = "didSeedSampleGames"

    /// Inserts the sample games once per installation, and only into an empty collection.
    static func seedIfNeeded(in context: ModelContext, defaults: UserDefaults = .standard) throws {
        guard !defaults.bool(forKey: didSeedKey) else { return }

        let existingCount = try context.fetchCount(FetchDescriptor<BoardGame>())
        if existingCount == 0 {
            for game in SampleGames.makeAll() {
                context.insert(game)
            }
            try context.save()
        }
        defaults.set(true, forKey: didSeedKey)
    }

    /// Deletes every sample game, leaving the user's own games untouched.
    static func removeSampleGames(from context: ModelContext) throws {
        let descriptor = FetchDescriptor<BoardGame>(predicate: #Predicate<BoardGame> { $0.isSample })
        for game in try context.fetch(descriptor) {
            context.delete(game)
        }
        try context.save()
    }
}
