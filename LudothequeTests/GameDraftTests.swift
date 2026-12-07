import Foundation
import SwiftData
import Testing
@testable import Ludotheque

struct GameDraftValidationTests {
    private func validDraft() -> GameDraft {
        var draft = GameDraft()
        draft.name = "Jeu test"
        return draft
    }

    @Test func blankDraftNeedsAName() {
        let draft = GameDraft()
        #expect(draft.issues == [.missingName])
        #expect(!draft.isValid)
    }

    @Test func whitespaceNameIsMissing() {
        var draft = validDraft()
        draft.name = "   \n"
        #expect(draft.issues == [.missingName])
    }

    @Test func draftWithNameIsValid() {
        #expect(validDraft().isValid)
    }

    @Test func rejectsInvertedPlayerRange() {
        var draft = validDraft()
        draft.minPlayers = 5
        draft.maxPlayers = 3
        #expect(draft.issues == [.playerRange])
    }

    @Test func rejectsBestPlayerCountOutsideRange() {
        var draft = validDraft()
        draft.minPlayers = 2
        draft.maxPlayers = 4
        draft.hasBestPlayerCount = true
        draft.bestPlayerCount = 6
        #expect(draft.issues == [.bestPlayerCount])

        draft.hasBestPlayerCount = false
        #expect(draft.isValid)
    }

    @Test func rejectsInvertedPlayTime() {
        var draft = validDraft()
        draft.minPlayTime = 90
        draft.maxPlayTime = 60
        #expect(draft.issues == [.playTimeRange])
    }

    @Test(arguments: ["", "  ", "2024", " 1995 "])
    func acceptsEmptyOrValidYear(text: String) {
        var draft = validDraft()
        draft.yearText = text
        #expect(draft.isValid)
    }

    @Test(arguments: ["abc", "1850", "99999", "20 24"])
    func rejectsInvalidYear(text: String) {
        var draft = validDraft()
        draft.yearText = text
        #expect(draft.issues == [.invalidYear])
        #expect(draft.parsedYear == nil)
    }

    @Test func parsesTrimmedYear() {
        var draft = validDraft()
        draft.yearText = " 2021 "
        #expect(draft.parsedYear == 2021)
    }
}

struct GameDraftEditingTests {
    @Test func addsTrimmedMechanic() {
        var draft = GameDraft()
        // Mutating calls cannot go inside #expect: call first, then check the result.
        let added = draft.addMechanic("  Bluff ")
        #expect(added)
        #expect(draft.mechanics == ["Bluff"])
    }

    @Test func ignoresBlankAndDuplicateMechanics() {
        var draft = GameDraft()
        draft.addMechanic("Enchères")
        let results = ["   ", "encheres", "ENCHÈRES"].map { draft.addMechanic($0) }
        #expect(results == [false, false, false])
        #expect(draft.mechanics == ["Enchères"])
    }

    @Test func cleanedSetupStepsDropsEmptyStepsAndKeepsProgress() {
        var draft = GameDraft()
        let done = SetupStep(text: "  Mélanger  ", isDone: true)
        draft.setupSteps = [done, SetupStep(text: "   "), SetupStep(text: "Distribuer")]

        let cleaned = draft.cleanedSetupSteps
        #expect(cleaned.map(\.text) == ["Mélanger", "Distribuer"])
        #expect(cleaned.first?.id == done.id)
        #expect(cleaned.first?.isDone == true)
    }
}

@MainActor
struct GameDraftConversionTests {
    // Model objects are created with a live container, like in the app.
    private let container: ModelContainer

    init() throws {
        container = try AppModelContainer.make(inMemory: true)
    }

    @Test func makeGameKeepsIDAndTrimsText() {
        var draft = GameDraft()
        draft.name = "  Les Jardiniers  "
        draft.publisher = "   "
        draft.yearText = "2024"
        draft.notes = " Super \n"
        draft.playStyles = [.solo, .cooperative]

        let game = draft.makeGame()
        #expect(game.id == draft.id)
        #expect(game.name == "Les Jardiniers")
        #expect(game.publisher == nil)
        #expect(game.year == 2024)
        #expect(game.notes == "Super")
        // Stored in the enum's declaration order, whatever the selection order.
        #expect(game.playStyles == [.cooperative, .solo])
    }

    @Test func bestPlayerCountIsClearedWhenUnknown() {
        var draft = GameDraft()
        draft.name = "Jeu"
        draft.hasBestPlayerCount = false
        draft.bestPlayerCount = 3
        #expect(draft.makeGame().bestPlayerCount == nil)

        draft.hasBestPlayerCount = true
        #expect(draft.makeGame().bestPlayerCount == 3)
    }

    @Test func loanFieldsAreClearedWhenNotLoaned() {
        let game = SampleGames.portBrumeSmugglers()
        container.mainContext.insert(game)
        #expect(game.loanedTo == "Camille")

        var draft = GameDraft(game: game)
        draft.status = .owned
        draft.apply(to: game)

        #expect(game.status == .owned)
        #expect(game.loanedTo == nil)
        #expect(game.loanedSince == nil)
    }

    @Test func loanFieldsAreSavedWhenLoaned() {
        var draft = GameDraft()
        draft.name = "Jeu"
        draft.status = .loaned
        draft.loanedTo = " Alex "
        let date = Date(timeIntervalSince1970: 1_700_000_000)
        draft.loanedSince = date

        let game = draft.makeGame()
        #expect(game.loanedTo == "Alex")
        #expect(game.loanedSince == date)
    }

    @Test func editingASampleGameMakesItTheUsers() {
        let game = SampleGames.moonGardeners()
        container.mainContext.insert(game)
        #expect(game.isSample)

        GameDraft(game: game).apply(to: game)
        #expect(!game.isSample)
    }

    @Test func draftRoundTripsAnExistingGame() {
        let game = SampleGames.aldoriaBuilders()
        container.mainContext.insert(game)
        let draft = GameDraft(game: game)

        #expect(draft.id == game.id)
        #expect(draft.name == game.name)
        #expect(draft.yearText == "2025")
        #expect(draft.hasBestPlayerCount)
        #expect(draft.bestPlayerCount == 3)
        #expect(draft.playStyles == [.competitive])
        #expect(draft.setupSteps == game.setupSteps)
        #expect(draft.isValid)

        // Applying an unchanged draft keeps the game's data.
        let mechanics = game.mechanics
        draft.apply(to: game)
        #expect(game.name == "Les Bâtisseurs d'Aldoria")
        #expect(game.mechanics == mechanics)
        #expect(game.year == 2025)
    }
}
