// ImageTools/Engine/ImageEngine.swift
import Foundation
import CoreImage
import CoreGraphics
import UniformTypeIdentifiers

public enum ImageFormat: String, CaseIterable, Identifiable, Sendable {
    case heic
    case jpeg
    case png
    case tiff

    public var id: String { rawValue }

    var utType: UTType {
        switch self {
        case .heic: return .heic
        case .jpeg: return .jpeg
        case .png: return .png
        case .tiff: return .tiff
        }
    }
}

public struct ImageConversionOptions: Sendable {
    public var format: ImageFormat
    public var compressionQuality: Double
    public var scale: Double

    public init(format: ImageFormat = .jpeg, compressionQuality: Double = 0.8, scale: Double = 1.0) {
        self.format = format
        self.compressionQuality = compressionQuality
        self.scale = scale
    }
}

public final class ImageEngine: Sendable {

    public init() {}

    public func convertImage(at sourceURL: URL, to destURL: URL, options: ImageConversionOptions) async throws {
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            DispatchQueue.global(qos: .userInitiated).async {
                do {
                    guard let imageSource = CGImageSourceCreateWithURL(sourceURL as CFURL, nil) else {
                        throw NSError(domain: "ImageEngine", code: 1, userInfo: [NSLocalizedDescriptionKey: "Could not read image source"])
                    }

                    guard let properties = CGImageSourceCopyPropertiesAtIndex(imageSource, 0, nil) as? [CFString: Any],
                          let width = properties[kCGImagePropertyPixelWidth] as? Double,
                          let height = properties[kCGImagePropertyPixelHeight] as? Double else {
                        throw NSError(domain: "ImageEngine", code: 2, userInfo: [NSLocalizedDescriptionKey: "Could not read image properties"])
                    }

                    let maxPixelSize = max(width, height) * options.scale

                    let thumbnailOptions: [CFString: Any] = [
                        kCGImageSourceCreateThumbnailFromImageAlways: true,
                        kCGImageSourceCreateThumbnailWithTransform: true,
                        kCGImageSourceThumbnailMaxPixelSize: maxPixelSize
                    ]

                    guard let finalImage = CGImageSourceCreateThumbnailAtIndex(imageSource, 0, thumbnailOptions as CFDictionary) else {
                        throw NSError(domain: "ImageEngine", code: 2, userInfo: [NSLocalizedDescriptionKey: "Could not create scaled image"])
                    }

                    var destProperties = [CFString: Any]()
                    if options.format == .jpeg || options.format == .heic {
                        destProperties[kCGImageDestinationLossyCompressionQuality] = options.compressionQuality
                    }

                    guard let destination = CGImageDestinationCreateWithURL(destURL as CFURL, options.format.utType.identifier as CFString, 1, nil) else {
                        throw NSError(domain: "ImageEngine", code: 3, userInfo: [NSLocalizedDescriptionKey: "Could not create destination"])
                    }

                    CGImageDestinationAddImage(destination, finalImage, destProperties as CFDictionary)

                    guard CGImageDestinationFinalize(destination) else {
                        throw NSError(domain: "ImageEngine", code: 4, userInfo: [NSLocalizedDescriptionKey: "Could not finalize destination"])
                    }

                    continuation.resume()
                } catch {
                    continuation.resume(throwing: error)
                }
            }
        }
    }
}
