import AppKit
import Foundation
import Vision

public enum QRDecodeError: LocalizedError, Equatable {
    case unreadableImage
    case noQRCodeFound
    case visionFailure(String)

    public var errorDescription: String? {
        switch self {
        case .unreadableImage:
            return "Could not read image data from the provided file or clipboard."
        case .noQRCodeFound:
            return "No QR code was detected in this image."
        case .visionFailure(let detail):
            return "Failed to decode QR code: \(detail)"
        }
    }
}

public enum QRDecoder {
    /// Decodes all QR code string payloads found in an `NSImage`.
    public static func decode(image: NSImage) throws -> [String] {
        guard let cgImage = cgImage(from: image) else {
            throw QRDecodeError.unreadableImage
        }
        return try decode(cgImage: cgImage)
    }

    /// Decodes all QR code string payloads found in an image file at `url`.
    public static func decode(url: URL) throws -> (image: NSImage, payloads: [String]) {
        guard let image = NSImage(contentsOf: url) else {
            throw QRDecodeError.unreadableImage
        }
        let payloads = try decode(image: image)
        return (image, payloads)
    }

    /// Decodes all QR code string payloads found in a `CGImage`.
    public static func decode(cgImage: CGImage) throws -> [String] {
        let request = VNDetectBarcodesRequest()
        request.symbologies = [.qr]

        let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])
        do {
            try handler.perform([request])
        } catch {
            throw QRDecodeError.visionFailure(error.localizedDescription)
        }

        let observations = request.results ?? []
        let payloads = observations.compactMap { $0.payloadStringValue }.filter { !$0.isEmpty }

        if payloads.isEmpty {
            throw QRDecodeError.noQRCodeFound
        }

        return payloads
    }

    private static func cgImage(from image: NSImage) -> CGImage? {
        var rect = NSRect(origin: .zero, size: image.size)
        if let cg = image.cgImage(forProposedRect: &rect, context: nil, hints: nil) {
            return cg
        }
        guard let tiffData = image.tiffRepresentation,
              let rep = NSBitmapImageRep(data: tiffData) else {
            return nil
        }
        return rep.cgImage
    }
}
