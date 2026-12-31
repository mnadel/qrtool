import AppKit
import Foundation
import Observation
import UniformTypeIdentifiers

@MainActor
@Observable
public final class AppModel {
    public var sourceImage: NSImage?
    public var sourceDescription: String?
    public var decodedValues: [String] = []
    public var errorMessage: String?
    public var isTargeted: Bool = false
    public var copiedIndex: Int?

    private var copyResetTask: Task<Void, Never>?

    public init() {}

    public var hasContent: Bool {
        sourceImage != nil || !decodedValues.isEmpty || errorMessage != nil
    }

    public func decodeFromClipboard() {
        guard let result = ClipboardService.readImage() else {
            errorMessage = "No image found on the clipboard."
            return
        }
        decode(image: result.image, source: result.sourceDescription)
    }

    public func decode(url: URL) {
        let accessed = url.startAccessingSecurityScopedResource()
        defer {
            if accessed {
                url.stopAccessingSecurityScopedResource()
            }
        }

        guard let image = NSImage(contentsOf: url) else {
            sourceImage = nil
            sourceDescription = url.lastPathComponent
            decodedValues = []
            errorMessage = QRDecodeError.unreadableImage.localizedDescription
            return
        }

        decode(image: image, source: url.lastPathComponent)
    }

    public func decode(imageData: Data, source: String) {
        guard let image = NSImage(data: imageData) else {
            sourceImage = nil
            sourceDescription = source
            decodedValues = []
            errorMessage = QRDecodeError.unreadableImage.localizedDescription
            return
        }
        decode(image: image, source: source)
    }

    public func decode(image: NSImage, source: String) {
        sourceImage = image
        sourceDescription = source
        copiedIndex = nil

        do {
            let payloads = try QRDecoder.decode(image: image)
            decodedValues = payloads
            errorMessage = nil
        } catch {
            decodedValues = []
            errorMessage = error.localizedDescription
        }
    }

    public func copyValue(at index: Int = 0) {
        guard decodedValues.indices.contains(index) else { return }
        ClipboardService.copyText(decodedValues[index])
        copiedIndex = index

        copyResetTask?.cancel()
        copyResetTask = Task { [weak self] in
            try? await Task.sleep(for: .seconds(1.5))
            guard !Task.isCancelled else { return }
            self?.copiedIndex = nil
        }
    }

    /// Handles ⌘C: if the user has selected text in a text view, delegates to standard copy;
    /// otherwise copies the primary decoded QR value.
    public func handleCopyShortcut() {
        if let textView = NSApp.keyWindow?.firstResponder as? NSTextView,
           textView.selectedRange().length > 0 {
            NSApp.sendAction(#selector(NSText.copy(_:)), to: nil, from: nil)
            return
        }
        copyValue(at: 0)
    }

    public func openFilePanel() {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.image, .pdf]
        panel.allowsMultipleSelection = false
        panel.canChooseDirectories = false
        panel.message = "Select an image containing a QR code"

        if panel.runModal() == .OK, let url = panel.url {
            decode(url: url)
        }
    }

    public func clear() {
        copyResetTask?.cancel()
        sourceImage = nil
        sourceDescription = nil
        decodedValues = []
        errorMessage = nil
        copiedIndex = nil
    }

    public func handleDrop(providers: [NSItemProvider]) -> Bool {
        // Prefer file URLs so we get the filename and full resolution file
        if let fileProvider = providers.first(where: {
            $0.hasItemConformingToTypeIdentifier(UTType.fileURL.identifier)
        }) {
            fileProvider.loadItem(forTypeIdentifier: UTType.fileURL.identifier, options: nil) { [weak self] item, _ in
                let url: URL?
                if let data = item as? Data {
                    url = URL(dataRepresentation: data, relativeTo: nil)
                } else if let directURL = item as? URL {
                    url = directURL
                } else if let nsURL = item as? NSURL {
                    url = nsURL as URL
                } else {
                    url = nil
                }

                guard let resolvedURL = url else { return }
                Task { @MainActor in
                    self?.decode(url: resolvedURL)
                }
            }
            return true
        }

        // Fallback to raw image data (e.g., dragged directly from a browser)
        if let imageProvider = providers.first(where: {
            $0.hasItemConformingToTypeIdentifier(UTType.image.identifier)
        }) {
            imageProvider.loadDataRepresentation(forTypeIdentifier: UTType.image.identifier) { [weak self] data, _ in
                guard let data else { return }
                Task { @MainActor in
                    self?.decode(imageData: data, source: "Dropped Image")
                }
            }
            return true
        }

        return false
    }

    public static func webURL(from string: String) -> URL? {
        let trimmed = string.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let url = URL(string: trimmed),
              let scheme = url.scheme?.lowercased(),
              scheme == "http" || scheme == "https",
              url.host != nil else {
            return nil
        }
        return url
    }
}
