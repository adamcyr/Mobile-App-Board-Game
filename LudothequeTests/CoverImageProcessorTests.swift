import Testing
import UIKit
@testable import Ludotheque

struct CoverImageProcessorTests {
    private func makeImage(width: CGFloat, height: CGFloat) -> UIImage {
        let format = UIGraphicsImageRendererFormat.default()
        format.scale = 1
        return UIGraphicsImageRenderer(size: CGSize(width: width, height: height), format: format).image { context in
            UIColor.systemGreen.setFill()
            context.fill(CGRect(x: 0, y: 0, width: width, height: height))
        }
    }

    private func pixelSize(of data: Data?) throws -> CGSize {
        let data = try #require(data)
        let image = try #require(UIImage(data: data))
        return CGSize(width: image.size.width * image.scale, height: image.size.height * image.scale)
    }

    @Test func scalesDownLargePhotosKeepingAspectRatio() throws {
        let data = CoverImageProcessor.preparedJPEGData(from: makeImage(width: 4000, height: 3000))
        #expect(try pixelSize(of: data) == CGSize(width: 1600, height: 1200))
    }

    @Test func scalesDownPortraitPhotos() throws {
        let data = CoverImageProcessor.preparedJPEGData(from: makeImage(width: 1000, height: 3200))
        #expect(try pixelSize(of: data) == CGSize(width: 500, height: 1600))
    }

    @Test func keepsSmallImagesAtTheirSize() throws {
        let data = CoverImageProcessor.preparedJPEGData(from: makeImage(width: 800, height: 600))
        #expect(try pixelSize(of: data) == CGSize(width: 800, height: 600))
    }
}
