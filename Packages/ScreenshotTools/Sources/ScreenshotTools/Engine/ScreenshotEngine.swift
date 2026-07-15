// ScreenshotTools/Engine/ScreenshotEngine.swift
import Foundation
import CoreGraphics
import AppKit

public struct ScreenshotOptions: Sendable {
    public var padding: CGFloat = 40.0
    public var cornerRadius: CGFloat = 12.0
    public var hasShadow: Bool = true
    public var backgroundColor: NSColor = .systemBlue

    public init() {}
}

public final class ScreenshotEngine: Sendable {

    public init() {}

    public func applyBeautification(to image: CGImage, options: ScreenshotOptions) -> CGImage? {
        let padding = options.padding
        let width = CGFloat(image.width) + (padding * 2)
        let height = CGFloat(image.height) + (padding * 2)

        let colorSpace = CGColorSpaceCreateDeviceRGB()
        let bitmapInfo = CGBitmapInfo.byteOrder32Big.rawValue | CGImageAlphaInfo.premultipliedLast.rawValue

        guard let context = CGContext(
            data: nil,
            width: Int(width),
            height: Int(height),
            bitsPerComponent: 8,
            bytesPerRow: 0,
            space: colorSpace,
            bitmapInfo: bitmapInfo
        ) else { return nil }

        // Draw background
        context.setFillColor(options.backgroundColor.cgColor)
        context.fill(CGRect(x: 0, y: 0, width: width, height: height))

        let imageRect = CGRect(x: padding, y: padding, width: CGFloat(image.width), height: CGFloat(image.height))

        context.saveGState()

        if options.hasShadow {
            context.setShadow(offset: CGSize(width: 0, height: -10), blur: 20, color: NSColor.black.withAlphaComponent(0.4).cgColor)
        }

        let path = CGPath(roundedRect: imageRect, cornerWidth: options.cornerRadius, cornerHeight: options.cornerRadius, transform: nil)
        context.addPath(path)
        context.clip()

        // Flip coordinate system to draw image correctly
        context.translateBy(x: 0, y: height)
        context.scaleBy(x: 1.0, y: -1.0)

        // y needs to be adjusted after flip
        let flippedImageRect = CGRect(x: padding, y: padding, width: CGFloat(image.width), height: CGFloat(image.height))

        context.draw(image, in: flippedImageRect)
        context.restoreGState()

        return context.makeImage()
    }
}
