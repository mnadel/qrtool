import AppKit
import SwiftUI
import UniformTypeIdentifiers

struct ContentView: View {
    @Bindable var model: AppModel

    var body: some View {
        VStack(spacing: 16) {
            if model.hasContent {
                loadedView
            } else {
                emptyDropZone
            }
        }
        .padding(20)
        .frame(minWidth: 440, minHeight: 340)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(nsColor: .windowBackgroundColor))
        .overlay {
            if model.isTargeted {
                dropHighlightOverlay
            }
        }
        .onDrop(of: [.fileURL, .image], isTargeted: $model.isTargeted) { providers in
            model.handleDrop(providers: providers)
        }
    }

    private var emptyDropZone: some View {
        VStack(spacing: 16) {
            Image(systemName: "qrcode.viewfinder")
                .font(.system(size: 52, weight: .light))
                .foregroundStyle(.secondary)

            VStack(spacing: 6) {
                Text("Drop a QR Code Image Here")
                    .font(.title3.weight(.semibold))

                Text("Drag an image file into this window, or paste from your clipboard.")
                    .font(.callout)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }

            HStack(spacing: 10) {
                Button {
                    model.decodeFromClipboard()
                } label: {
                    Label("Paste from Clipboard", systemImage: "doc.on.clipboard")
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)

                Button {
                    model.openFilePanel()
                } label: {
                    Label("Open File…", systemImage: "folder")
                }
                .buttonStyle(.bordered)
                .controlSize(.large)
            }
            .padding(.top, 4)

            Text("Shortcuts: ⌘V to paste · ⌘O to open · ⌘C to copy result")
                .font(.caption)
                .foregroundStyle(.tertiary)
        }
        .padding(28)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .strokeBorder(
                    style: StrokeStyle(lineWidth: 1.5, dash: [7, 5])
                )
                .foregroundStyle(Color.secondary.opacity(0.35))
        )
    }

    private var loadedView: some View {
        VStack(alignment: .leading, spacing: 14) {
            // Top bar: source image preview + actions
            HStack(spacing: 12) {
                if let image = model.sourceImage {
                    Image(nsImage: image)
                        .resizable()
                        .interpolation(.none)
                        .scaledToFit()
                        .frame(width: 64, height: 64)
                        .background(Color.white)
                        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 8, style: .continuous)
                                .strokeBorder(Color.primary.opacity(0.1), lineWidth: 1)
                        )
                }

                VStack(alignment: .leading, spacing: 3) {
                    Text(model.sourceDescription ?? "Image")
                        .font(.headline)
                        .lineLimit(1)
                        .truncationMode(.middle)

                    if !model.decodedValues.isEmpty {
                        let count = model.decodedValues.count
                        Text(count == 1 ? "1 QR code decoded" : "\(count) QR codes decoded")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    } else if model.errorMessage != nil {
                        Text("No QR code found")
                            .font(.caption)
                            .foregroundStyle(.red)
                    }
                }

                Spacer()

                HStack(spacing: 8) {
                    Button {
                        model.decodeFromClipboard()
                    } label: {
                        Label("Paste", systemImage: "doc.on.clipboard")
                    }
                    .help("Paste image from clipboard (⌘V)")

                    Button {
                        model.openFilePanel()
                    } label: {
                        Image(systemName: "folder")
                    }
                    .help("Open image file (⌘O)")

                    Button {
                        model.clear()
                    } label: {
                        Image(systemName: "xmark")
                    }
                    .help("Clear")
                }
            }

            Divider()

            if let errorMessage = model.errorMessage {
                VStack(spacing: 10) {
                    Image(systemName: "exclamationmark.triangle")
                        .font(.system(size: 28))
                        .foregroundStyle(.orange)
                    Text(errorMessage)
                        .font(.body)
                        .multilineTextAlignment(.center)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ScrollView {
                    VStack(alignment: .leading, spacing: 12) {
                        ForEach(Array(model.decodedValues.enumerated()), id: \.offset) { index, value in
                            decodedCard(value: value, index: index)
                        }
                    }
                }
            }

            Text("Drop another image anywhere in the window or press ⌘V to decode again.")
                .font(.caption)
                .foregroundStyle(.tertiary)
                .frame(maxWidth: .infinity, alignment: .center)
        }
    }

    private func decodedCard(value: String, index: Int) -> some View {
        let isCopied = model.copiedIndex == index
        let url = AppModel.webURL(from: value)

        return VStack(alignment: .leading, spacing: 10) {
            if model.decodedValues.count > 1 {
                Text("QR Code #\(index + 1)")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
            }

            Text(value)
                .font(.system(.body, design: .monospaced))
                .textSelection(.enabled)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(12)
                .background(
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .fill(Color(nsColor: .textBackgroundColor))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .strokeBorder(Color.primary.opacity(0.1), lineWidth: 1)
                )

            HStack(spacing: 10) {
                Button {
                    model.copyValue(at: index)
                } label: {
                    Label(
                        isCopied ? "Copied!" : "Copy Value",
                        systemImage: isCopied ? "checkmark" : "doc.on.doc"
                    )
                    .frame(minWidth: 108)
                }
                .buttonStyle(.borderedProminent)
                .tint(isCopied ? .green : .accentColor)

                if let url {
                    Button {
                        NSWorkspace.shared.open(url)
                    } label: {
                        Label("Open Link", systemImage: "safari")
                    }
                    .buttonStyle(.bordered)
                }

                Spacer()

                Text("\(value.count) chars")
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(Color(nsColor: .controlBackgroundColor))
        )
    }

    private var dropHighlightOverlay: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(Color.accentColor.opacity(0.12))
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .strokeBorder(Color.accentColor, lineWidth: 3)
            VStack(spacing: 8) {
                Image(systemName: "arrow.down.doc")
                    .font(.system(size: 36, weight: .medium))
                Text("Drop to Decode QR Code")
                    .font(.headline)
            }
            .foregroundStyle(Color.accentColor)
        }
        .padding(10)
        .allowsHitTesting(false)
    }
}
