/// Game complexity on a 1...5 scale.
enum Complexity: Int, CaseIterable, Identifiable, Codable {
    case veryEasy = 1
    case easy
    case medium
    case hard
    case expert

    var id: Int { rawValue }

    /// Creates a complexity, clamping out-of-range values to 1...5.
    init(clamping value: Int) {
        let clamped = Swift.min(Swift.max(value, Complexity.veryEasy.rawValue), Complexity.expert.rawValue)
        self = Complexity(rawValue: clamped) ?? .medium
    }

    var label: String {
        switch self {
        case .veryEasy: "Très facile"
        case .easy: "Facile"
        case .medium: "Intermédiaire"
        case .hard: "Difficile"
        case .expert: "Expert"
        }
    }
}
