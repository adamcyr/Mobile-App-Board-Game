import Foundation
import SwiftData
import Testing
@testable import Ludotheque

@MainActor
struct SampleDataSeederTests {
    // Keep the container alive for the whole test: the context does not retain it reliably.
    private let container: ModelContainer
    private let context: ModelContext
    private let defaults: UserDefaults

    init() throws {
        container = try AppModelContainer.make(inMemory: true)
        context = container.mainContext
        defaults = try #require(UserDefaults(suiteName: "SampleDataSeederTests-\(UUID().uuidString)"))
    }

    private func gameCount() throws -> Int {
        try context.fetchCount(FetchDescriptor<BoardGame>())
    }

    @Test func seedsSampleGamesOnlyOnce() throws {
        try SampleDataSeeder.seedIfNeeded(in: context, defaults: defaults)
        try SampleDataSeeder.seedIfNeeded(in: context, defaults: defaults)

        #expect(try gameCount() == SampleGames.makeAll().count)
    }

    @Test func doesNotSeedAgainAfterSamplesWereDeleted() throws {
        try SampleDataSeeder.seedIfNeeded(in: context, defaults: defaults)
        try SampleDataSeeder.removeSampleGames(from: context)
        try SampleDataSeeder.seedIfNeeded(in: context, defaults: defaults)

        #expect(try gameCount() == 0)
    }

    @Test func doesNotSeedIntoANonEmptyCollection() throws {
        context.insert(BoardGame(name: "Mon jeu"))
        try context.save()

        try SampleDataSeeder.seedIfNeeded(in: context, defaults: defaults)

        #expect(try gameCount() == 1)
    }

    @Test func removingSamplesKeepsUserGames() throws {
        try SampleDataSeeder.seedIfNeeded(in: context, defaults: defaults)
        context.insert(BoardGame(name: "Mon jeu"))
        try context.save()

        try SampleDataSeeder.removeSampleGames(from: context)

        let remaining = try context.fetch(FetchDescriptor<BoardGame>())
        #expect(remaining.map(\.name) == ["Mon jeu"])
    }

    @Test func sampleGamesAreValid() {
        for game in SampleGames.makeAll() {
            #expect(game.isSample)
            #expect(!game.name.isEmpty)
            #expect(game.minPlayers <= game.maxPlayers)
            #expect(game.minPlayTime <= game.maxPlayTime)
            #expect(!game.setupSteps.isEmpty)
            #expect(!game.rulesOverview.isEmpty)
        }
    }
}
