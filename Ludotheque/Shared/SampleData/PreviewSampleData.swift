#if DEBUG
import Foundation
import SwiftData

/// In-memory container filled with the sample games, for SwiftUI previews.
@MainActor
enum PreviewSampleData {
    static let container: ModelContainer = {
        do {
            let container = try AppModelContainer.make(inMemory: true)
            for game in SampleGames.makeAll() {
                container.mainContext.insert(game)
            }
            return container
        } catch {
            fatalError("Unable to create the preview container: \(error)")
        }
    }()

    static var game: BoardGame {
        let descriptor = FetchDescriptor<BoardGame>(sortBy: [SortDescriptor(\.name)])
        guard let game = try? container.mainContext.fetch(descriptor).first else {
            fatalError("Preview container has no game")
        }
        return game
    }
}
#endif
