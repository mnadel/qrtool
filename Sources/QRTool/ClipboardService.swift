import AppKit
import Foundation

public struct ClipboardImageResult {
    public let image: NSImage
    public let sourceDescription: String
}

public enum ClipboardService {
    /// Reads an image from the system pasteboard, supporting both copied image data
    /// (e.g. screenshots, Copy Image) and copied image file URLs from Finder.
    @MainActor
    public static func readImage(from pasteboard: NSPasteboard = .general) -> ClipboardImageResult? {
        // 1. Check for copied file URLs (e.g. user copied an image file in Finder)
        if let urls = pasteboard.readObjects(
            forClasses: [NSURL.self],
            options: [.urlReadingFileURLsOnly: true]
        ) as? [URL] {
            for url in urls {
                if let image = NSImage(contentsOf: url) {
                    return ClipboardImageResult(
                        image: image,
                        sourceDescription: "Clipboard (\(url.lastPathComponent))"
                    )
                }
            }
        }

        // 2. Check for direct image objects (PNG, TIFF, etc.)
        if let images = pasteboard.readObjects(forClasses: [NSImage.self]) as? [NSImage],
           let image = images.first {
            return ClipboardImageResult(
                image: image,
                sourceDescription: "Clipboard"
            )
        }

        return nil
    }

    /// Writes a plain text string to the system pasteboard.
    @MainActor
    public static func copyText(_ text: String, to pasteboard: NSPasteboard = .general) {
        pasteboard.clearContents()
        pasteboard.setString(text, forType: .string)
    }
}
