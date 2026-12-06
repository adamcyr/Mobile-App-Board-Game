/// How players interact with each other. A game can have several styles.
enum PlayStyle: String, CaseIterable, Identifiable, Codable {
    case cooperative
    case competitive
    case semiCooperative
    case teams
    case solo

    var id: String { rawValue }

    var label: String {
        switch self {
        case .cooperative: "Coopératif"
        case .competitive: "Compétitif"
        case .semiCooperative: "Semi-coopératif"
        case .teams: "En équipes"
        case .solo: "Solo"
        }
    }

    var systemImage: String {
        switch self {
        case .cooperative: "person.2.fill"
        case .competitive: "trophy.fill"
        case .semiCooperative: "theatermasks.fill"
        case .teams: "person.3.fill"
        case .solo: "person.fill"
        }
    }

    /// Decodes stored raw values into canonical order, dropping unknown and duplicate values.
    static func decode(_ rawValues: [String]) -> [PlayStyle] {
        let known = Set(rawValues)
        return allCases.filter { known.contains($0.rawValue) }
    }
}
