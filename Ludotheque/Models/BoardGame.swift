import Foundation

/// The current version of the board game model. Repoint when a new schema version ships.
typealias BoardGame = SchemaV1.BoardGame

/// Typed accessors over the raw stored values.
extension BoardGame {
    var complexity: Complexity {
        get { Complexity(clamping: complexityRaw) }
        set { complexityRaw = newValue.rawValue }
    }

    /// Play styles in canonical order. Unknown raw values are ignored.
    var playStyles: [PlayStyle] {
        get { PlayStyle.decode(playStylesRaw) }
        set { playStylesRaw = newValue.map(\.rawValue) }
    }

    var status: GameStatus {
        get { GameStatus(rawValue: statusRaw) ?? .owned }
        set { statusRaw = newValue.rawValue }
    }
}
