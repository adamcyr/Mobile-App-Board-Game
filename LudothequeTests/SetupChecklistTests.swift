import Testing
@testable import Ludotheque

struct SetupChecklistTests {
    private func makeSteps() -> [SetupStep] {
        [SetupStep(text: "A"), SetupStep(text: "B"), SetupStep(text: "C")]
    }

    @Test func togglesOnlyTheMatchingStep() {
        var steps = makeSteps()
        steps.toggleStep(id: steps[1].id)

        #expect(steps.map(\.isDone) == [false, true, false])
        #expect(steps.completedCount == 1)

        steps.toggleStep(id: steps[1].id)
        #expect(steps.completedCount == 0)
    }

    @Test func ignoresUnknownStepID() {
        var steps = makeSteps()
        steps.toggleStep(id: SetupStep(text: "Ailleurs").id)
        #expect(steps.completedCount == 0)
    }

    @Test func isCompleteWhenEveryStepIsDone() {
        var steps = makeSteps()
        #expect(!steps.isComplete)
        for step in steps {
            steps.toggleStep(id: step.id)
        }
        #expect(steps.isComplete)
        #expect(![SetupStep]().isComplete)
    }

    @Test func resetClearsProgressAndKeepsOrder() {
        var steps = makeSteps()
        for step in steps {
            steps.toggleStep(id: step.id)
        }
        steps.resetProgress()

        #expect(steps.completedCount == 0)
        #expect(steps.map(\.text) == ["A", "B", "C"])
    }

    @Test func checklistProgressIsStoredOnTheGame() {
        let game = BoardGame(name: "Test", setupSteps: makeSteps())
        game.setupSteps.toggleStep(id: game.setupSteps[0].id)
        #expect(game.setupSteps.completedCount == 1)

        game.setupSteps.resetProgress()
        #expect(game.setupSteps.completedCount == 0)
    }
}
