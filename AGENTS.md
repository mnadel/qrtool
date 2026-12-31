# Repository Guidelines

## Project Structure

QRTool is a macOS SwiftUI application built as a Swift package. Application code lives in `Sources/QRTool/`: `ContentView.swift` defines the interface, `AppModel.swift` manages state and actions, and `QRDecoder.swift` and `ClipboardService.swift` handle decoding and clipboard access. Tests are in `Tests/QRToolTests/`. The app icon is in `Resources/`, and `scripts/build-app.sh` packages the application.

## Build, Test, and Development

- `swift run QRTool` builds and runs the application locally.
- `swift build` compiles the debug executable; `swift build -c release` builds an optimized executable.
- `swift test` runs the test suite.
- `./scripts/build-app.sh` builds and ad-hoc signs `dist/QRTool.app`. It replaces any existing bundle at that path.

Use macOS 14 or later and Swift 6.0 or later. Generated `.build/` and `dist/` files are ignored by Git.

## Coding Style and Naming

Follow the existing Swift style: four-space indentation, `UpperCamelCase` for types, and `lowerCamelCase` for properties and functions. Name files after their primary type. Keep UI state and actions in `AppModel`, UI presentation in `ContentView`, and focused platform operations in their existing services. No formatter or linter is configured in the package.

## Testing Guidelines

Tests use Swift Testing (`@Suite`, `@Test`, and `#expect`). Place tests in `Tests/QRToolTests/`, name test files and suites after the subject, and use descriptive test names. The decoder tests generate QR images with Core Image and cover successful decoding, missing codes, and URL recognition. Add focused tests for changed behavior and run `swift test`; no coverage threshold is configured.

## Commits and Pull Requests

The available history contains only an initial revision, so it does not establish a commit message convention. Use a short, descriptive subject. For pull requests, explain the behavior changed and how it was tested; link any relevant issue and include screenshots for visible UI changes.
