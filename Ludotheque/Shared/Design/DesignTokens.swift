import CoreGraphics

/// Shared layout constants of the "Vitrine" visual style.
/// Colors come from the asset catalog (AccentColor) and from `CoverPalette`.
enum DesignTokens {
    static let coverRadius: CGFloat = 16
    static let tileRadius: CGFloat = 14
    static let cardRadius: CGFloat = 20
    static let sheetRadius: CGFloat = 28

    /// Cover heights are images, not text: they do not grow with Dynamic Type,
    /// so the content stays reachable at accessibility text sizes.
    static let detailCoverHeight: CGFloat = 340
    static let editorCoverHeight: CGFloat = 200
}
