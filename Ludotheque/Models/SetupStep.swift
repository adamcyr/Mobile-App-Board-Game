import Foundation

/// One step of a game's setup checklist.
struct SetupStep: Codable, Hashable, Identifiable {
    var id: UUID
    var text: String
    /// Checklist progress, kept so an interrupted setup can be resumed.
    var isDone: Bool

    init(id: UUID = UUID(), text: String, isDone: Bool = false) {
        self.id = id
        self.text = text
        self.isDone = isDone
    }

    private enum CodingKeys: String, CodingKey {
        case id, text, isDone
    }

    /// Tolerant decoding: missing keys fall back to defaults so that the stored
    /// format can gain fields later without breaking existing data.
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decodeIfPresent(UUID.self, forKey: .id) ?? UUID()
        text = try container.decodeIfPresent(String.self, forKey: .text) ?? ""
        isDone = try container.decodeIfPresent(Bool.self, forKey: .isDone) ?? false
    }
}

/// Checklist operations on a game's ordered setup steps.
extension Array where Element == SetupStep {
    var completedCount: Int {
        filter(\.isDone).count
    }

    var isComplete: Bool {
        !isEmpty && allSatisfy(\.isDone)
    }

    mutating func toggleStep(id: SetupStep.ID) {
        guard let index = firstIndex(where: { $0.id == id }) else { return }
        self[index].isDone.toggle()
    }

    mutating func resetProgress() {
        for index in indices {
            self[index].isDone = false
        }
    }
}
