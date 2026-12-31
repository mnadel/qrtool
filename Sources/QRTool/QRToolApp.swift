import AppKit
import SwiftUI

@main
struct QRToolApp: App {
    @State private var model = AppModel()

    init() {
        NSApplication.shared.setActivationPolicy(.regular)
    }

    var body: some Scene {
        WindowGroup("QR Decoder") {
            ContentView(model: model)
                .onAppear {
                    NSApplication.shared.activate(ignoringOtherApps: true)
                }
        }
        .defaultSize(width: 500, height: 400)
        .commands {
            CommandGroup(after: .newItem) {
                Button("Open Image…") {
                    model.openFilePanel()
                }
                .keyboardShortcut("o", modifiers: .command)
            }

            CommandGroup(replacing: .pasteboard) {
                Button("Paste Image from Clipboard") {
                    model.decodeFromClipboard()
                }
                .keyboardShortcut("v", modifiers: .command)

                Button("Copy Decoded Value") {
                    model.handleCopyShortcut()
                }
                .keyboardShortcut("c", modifiers: .command)
                .disabled(model.decodedValues.isEmpty)

                Divider()

                Button("Clear") {
                    model.clear()
                }
                .keyboardShortcut(.delete, modifiers: .command)
                .disabled(!model.hasContent)
            }
        }
    }
}
