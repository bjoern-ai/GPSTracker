import Foundation
import ImageIO
import UniformTypeIdentifiers

/// Converts photos (e.g. HEIC) to JPEG while keeping only the EXIF date and GPS
/// metadata, which the Fotospur plugin needs to place photos on the track.
enum PhotoConverter {
    static func jpegData(from data: Data, maxPixelSize: Int = 2560, quality: Double = 0.85) -> Data? {
        guard let source = CGImageSourceCreateWithData(data as CFData, nil),
              var metadata = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any] else { return nil }

        let thumbnailOptions: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceThumbnailMaxPixelSize: maxPixelSize,
        ]
        guard let image = CGImageSourceCreateThumbnailAtIndex(source, 0, thumbnailOptions as CFDictionary) else { return nil }

        // Keeps only what the Fotospur plugin needs (time and place). Everything
        // else, such as camera and lens serial numbers, the device model or
        // Apple's maker notes, would be public once uploaded.
        var exif: [CFString: Any] = [
            kCGImagePropertyExifPixelXDimension: image.width,
            kCGImagePropertyExifPixelYDimension: image.height,
        ]
        if let original = metadata[kCGImagePropertyExifDictionary] as? [CFString: Any] {
            for key in [kCGImagePropertyExifDateTimeOriginal, kCGImagePropertyExifOffsetTimeOriginal,
                        kCGImagePropertyExifSubsecTimeOriginal] {
                exif[key] = original[key]
            }
        }
        var cleaned: [CFString: Any] = [
            kCGImagePropertyExifDictionary: exif,
            // The rotation is already applied to the pixels.
            kCGImagePropertyOrientation: 1,
            kCGImageDestinationLossyCompressionQuality: quality,
        ]
        if let gps = metadata[kCGImagePropertyGPSDictionary] {
            cleaned[kCGImagePropertyGPSDictionary] = gps
        }
        metadata = cleaned

        let output = NSMutableData()
        guard let destination = CGImageDestinationCreateWithData(output, UTType.jpeg.identifier as CFString, 1, nil) else { return nil }
        CGImageDestinationAddImage(destination, image, metadata as CFDictionary)
        guard CGImageDestinationFinalize(destination) else { return nil }
        return output as Data
    }
}
