import Foundation
import Testing
@testable import Ludotheque

struct SetupStepTests {
    @Test func roundTripsThroughJSON() throws {
        let step = SetupStep(text: "Mélanger les cartes", isDone: true)
        let data = try JSONEncoder().encode(step)
        let decoded = try JSONDecoder().decode(SetupStep.self, from: data)
        #expect(decoded == step)
    }

    @Test func decodesWithMissingKeys() throws {
        let data = Data(#"{"text":"Distribuer 5 cartes"}"#.utf8)
        let decoded = try JSONDecoder().decode(SetupStep.self, from: data)
        #expect(decoded.text == "Distribuer 5 cartes")
        #expect(decoded.isDone == false)
    }
}
