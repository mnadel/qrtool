import AppKit
import CoreImage
import CoreImage.CIFilterBuiltins
import Foundation
import Testing
@testable import QRTool

@Suite("QRDecoder Tests")
struct QRDecoderTests {
    private func makeQRCodeImage(payload: String, scale: CGFloat = 10) throws -> CGImage {
        let filter = CIFilter.qrCodeGenerator()
        filter.message = Data(payload.utf8)
        filter.correctionLevel = "M"

        let ciImage = try #require(filter.outputImage)
        // Add a white quiet zone around the QR code for reliable Vision detection
        let scaled = ciImage.transformed(by: CGAffineTransform(scaleX: scale, y: scale))
        let padding: CGFloat = 40
        let paddedExtent = scaled.extent.insetBy(dx: -padding, dy: -padding)
        let background = CIImage(color: .white).cropped(to: paddedExtent)
        let composed = scaled.composited(over: background)

        let context = CIContext(options: [.useSoftwareRenderer: true])
        return try #require(context.createCGImage(composed, from: paddedExtent))
    }

    @Test("Decodes a generated QR code from CGImage and NSImage")
    func decodesGeneratedQRCode() throws {
        let expected = "https://example.com/qrtool?test=123"
        let cgImage = try makeQRCodeImage(payload: expected)

        let fromCG = try QRDecoder.decode(cgImage: cgImage)
        #expect(fromCG == [expected])

        let nsImage = NSImage(cgImage: cgImage, size: NSSize(width: cgImage.width, height: cgImage.height))
        let fromNS = try QRDecoder.decode(image: nsImage)
        #expect(fromNS == [expected])
    }

    @Test("Decodes a QR code from a PNG file on disk")
    func decodesQRCodeFromFile() throws {
        let expected = "Hello from QRTool!"
        let cgImage = try makeQRCodeImage(payload: expected)

        let bitmap = NSBitmapImageRep(cgImage: cgImage)
        let pngData = try #require(bitmap.representation(using: .png, properties: [:]))

        let tempURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("qrtool-test-\(UUID().uuidString).png")
        try pngData.write(to: tempURL)
        defer { try? FileManager.default.removeItem(at: tempURL) }

        let result = try QRDecoder.decode(url: tempURL)
        #expect(result.payloads == [expected])
    }

    @Test("Throws noQRCodeFound for a blank image")
    func throwsForBlankImage() throws {
        let blankExtent = CGRect(x: 0, y: 0, width: 200, height: 200)
        let blankCI = CIImage(color: .white).cropped(to: blankExtent)
        let context = CIContext(options: [.useSoftwareRenderer: true])
        let cgImage = try #require(context.createCGImage(blankCI, from: blankExtent))

        #expect(throws: QRDecodeError.noQRCodeFound) {
            _ = try QRDecoder.decode(cgImage: cgImage)
        }
    }

    @Test("Detects valid web URLs")
    @MainActor
    func detectsWebURLs() {
        #expect(AppModel.webURL(from: "https://apple.com") != nil)
        #expect(AppModel.webURL(from: "http://localhost:8080/test") != nil)
        #expect(AppModel.webURL(from: "not a url") == nil)
        #expect(AppModel.webURL(from: "mailto:test@example.com") == nil)
    }
}
