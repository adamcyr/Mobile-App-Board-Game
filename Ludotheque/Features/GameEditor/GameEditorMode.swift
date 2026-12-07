/// What the editor sheet does: create a game or edit an existing one.
/// Identifiable so it can drive `.sheet(item:)`.
enum GameEditorMode: Identifiable {
    case add
    case edit(BoardGame)

    var id: String {
        switch self {
        case .add: "add"
        case let .edit(game): game.id.uuidString
        }
    }

    var isEditing: Bool {
        if case .edit = self {
            return true
        }
        return false
    }
}
