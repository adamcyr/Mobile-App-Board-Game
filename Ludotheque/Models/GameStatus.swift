/// Where the game currently is, from the owner's point of view.
enum GameStatus: String, CaseIterable, Identifiable, Codable {
    case owned
    case wishlist
    case loaned

    var id: String { rawValue }

    var label: String {
        switch self {
        case .owned: "Possédé"
        case .wishlist: "Liste de souhaits"
        case .loaned: "Prêté"
        }
    }

    var systemImage: String {
        switch self {
        case .owned: "checkmark.circle"
        case .wishlist: "gift"
        case .loaned: "arrow.up.right.circle"
        }
    }
}
