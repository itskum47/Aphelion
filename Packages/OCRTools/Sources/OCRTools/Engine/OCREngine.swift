// OCRTools/Engine/OCREngine.swift
import Foundation
@preconcurrency import Vision
import CoreGraphics
import AppKit

public final class OCREngine: Sendable {

    public init() {}

    public func extractText(from image: CGImage) async throws -> String {
        return try await withCheckedThrowingContinuation { continuation in
            let request = VNRecognizeTextRequest { request, error in
                if let error = error {
                    continuation.resume(throwing: error)
                    return
                }

                guard let observations = request.results as? [VNRecognizedTextObservation] else {
                    continuation.resume(returning: "")
                    return
                }

                let text = observations.compactMap { observation in
                    observation.topCandidates(1).first?.string
                }.joined(separator: "\n")

                continuation.resume(returning: text)
            }

            request.recognitionLevel = .accurate
            request.usesLanguageCorrection = true

            let handler = VNImageRequestHandler(cgImage: image, options: [:])
            DispatchQueue.global(qos: .userInitiated).async {
                do {
                    try handler.perform([request])
                } catch {
                    continuation.resume(throwing: error)
                }
            }
        }
    }
}

public final class ScreenCapture: @unchecked Sendable {

    public static let shared = ScreenCapture()
    private init() {}

    public func capture(rect: CGRect, displayID: CGDirectDisplayID) async -> CGImage? {
        return await withCheckedContinuation { continuation in
            let tempURL = URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent(UUID().uuidString).appendingPathExtension("png")
            let process = Process()
            process.executableURL = URL(fileURLWithPath: "/usr/sbin/screencapture")
            let rectString = "\(Int(rect.minX)),\(Int(rect.minY)),\(Int(rect.width)),\(Int(rect.height))"
            process.arguments = ["-x", "-R\(rectString)", tempURL.path]

            process.terminationHandler = { p in
                guard let imageSource = CGImageSourceCreateWithURL(tempURL as CFURL, nil),
                      let image = CGImageSourceCreateImageAtIndex(imageSource, 0, nil) else {
                    continuation.resume(returning: nil)
                    return
                }
                try? FileManager.default.removeItem(at: tempURL)
                continuation.resume(returning: image)
            }

            do {
                try process.run()
            } catch {
                continuation.resume(returning: nil)
            }
        }
    }
}
