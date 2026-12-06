import SwiftUI
import UIKit

/// A game's cover photo, or a neutral placeholder when there is none.
/// Callers set the frame and clip shape. Decorative: hidden from VoiceOver.
struct CoverImageView: View {
    let imageData: Data?

    var body: some View {
        Group {
            if let imageData, let image = UIImage(data: imageData) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
            } else {
                ZStack {
                    Color.accentColor.opacity(0.15)
                    Image(systemName: "dice.fill")
                        .font(.title2)
                        .foregroundStyle(Color.accentColor)
                }
            }
        }
        .accessibilityHidden(true)
    }
}

#Preview {
    CoverImageView(imageData: nil)
        .frame(width: 80, height: 80)
        .clipShape(RoundedRectangle(cornerRadius: 12))
}
