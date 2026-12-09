import Foundation

/// Sort orders for the collection. Ties are broken by name.
enum CollectionSort: String, CaseIterable, Identifiable {
    case name
    case recentlyAdded
    case playTime
    case complexity

    var id: String { rawValue }

    var label: String {
        switch self {
        case .name: "Nom"
        case .recentlyAdded: "Ajout récent"
        case .playTime: "Durée"
        case .complexity: "Complexité"
        }
    }

    var systemImage: String {
        switch self {
        case .name: "textformat"
        case .recentlyAdded: "calendar"
        case .playTime: "clock"
        case .complexity: "brain"
        }
    }

    /// Name A–Z, most recently added first, shortest first, or simplest first.
    func sorted(_ games: [BoardGame]) -> [BoardGame] {
        games.sorted { lhs, rhs in
            switch self {
            case .name:
                break
            case .recentlyAdded:
                if lhs.dateAdded != rhs.dateAdded {
                    return lhs.dateAdded > rhs.dateAdded
                }
            case .playTime:
                if lhs.minPlayTime != rhs.minPlayTime {
                    return lhs.minPlayTime < rhs.minPlayTime
                }
                if lhs.maxPlayTime != rhs.maxPlayTime {
                    return lhs.maxPlayTime < rhs.maxPlayTime
                }
            case .complexity:
                if lhs.complexity != rhs.complexity {
                    return lhs.complexity.rawValue < rhs.complexity.rawValue
                }
            }
            return lhs.name.localizedStandardCompare(rhs.name) == .orderedAscending
        }
    }
}
