/// How the collection is displayed. Stored in `@AppStorage` by raw value.
enum CollectionLayout: String, CaseIterable, Identifiable {
    case grid
    case list

    var id: String { rawValue }

    var label: String {
        switch self {
        case .grid: "Grille"
        case .list: "Liste"
        }
    }

    var systemImage: String {
        switch self {
        case .grid: "square.grid.2x2"
        case .list: "list.bullet"
        }
    }
}
