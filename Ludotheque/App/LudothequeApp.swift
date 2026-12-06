import SwiftData
import SwiftUI

/// App entry point: builds the SwiftData container and seeds the sample games.
@main
struct LudothequeApp: App {
    private let modelContainer: ModelContainer

    init() {
        do {
            modelContainer = try AppModelContainer.make()
        } catch {
            // Without its store the app cannot work. A failure here means a schema change
            // shipped without a migration stage (see LudothequeMigrationPlan).
            fatalError("Unable to create the model container: \(error)")
        }

        do {
            try SampleDataSeeder.seedIfNeeded(in: modelContainer.mainContext)
        } catch {
            // Not fatal: the app works without the sample games.
            print("Sample data seeding failed: \(error)")
        }
    }

    var body: some Scene {
        WindowGroup {
            RootView()
        }
        .modelContainer(modelContainer)
    }
}
