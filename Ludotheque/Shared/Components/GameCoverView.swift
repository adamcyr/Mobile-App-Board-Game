import SwiftUI
import UIKit

/// A game's cover: its photo when there is one, otherwise a generated cover.
/// Fills the space it is given; callers set the frame and clip shape. Decorative.
struct GameCoverView: View {
    let game: BoardGame
    var showsTitle = true

    var body: some View {
        if let data = game.coverImageData, let image = UIImage(data: data) {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
                .accessibilityHidden(true)
        } else {
            GeneratedCoverView(title: game.name, palette: game.coverPalette, showsTitle: showsTitle)
        }
    }
}
