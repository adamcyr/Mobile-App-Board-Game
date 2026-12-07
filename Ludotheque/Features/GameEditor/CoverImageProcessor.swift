import UIKit

/// Prepares a cover photo for storage: scaled down and JPEG-compressed,
/// so a 12-megapixel photo does not bloat the database or the JSON backup.
enum CoverImageProcessor {
    static let maxDimension: CGFloat = 1600
    static let compressionQuality: CGFloat = 0.8

    static func preparedJPEGData(
        from image: UIImage,
        maxDimension: CGFloat = maxDimension,
        compressionQuality: CGFloat = compressionQuality
    ) -> Data? {
        let size = image.size
        guard size.width > 0, size.height > 0 else { return nil }

        let scale = min(1, maxDimension / max(size.width, size.height))
        let targetSize = CGSize(width: (size.width * scale).rounded(), height: (size.height * scale).rounded())

        let format = UIGraphicsImageRendererFormat.default()
        format.scale = 1
        format.opaque = true
        // Drawing also bakes the photo's orientation into the pixels.
        let resized = UIGraphicsImageRenderer(size: targetSize, format: format).image { _ in
            image.draw(in: CGRect(origin: .zero, size: targetSize))
        }
        return resized.jpegData(compressionQuality: compressionQuality)
    }
}
