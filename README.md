# QRTool

QRTool is a native macOS app for decoding QR codes from images. Load an image from a file or the clipboard. The app displays decoded values, lets you copy them, and offers to open HTTP and HTTPS links.

## Requirements

- macOS 14 or later
- Swift 6.0 or later and the Xcode command-line tools to build

## Run

From the repository root:

```sh
swift run QRTool
```

Use **⌘O** to open a file, **⌘V** to paste an image, **⌘C** to copy the decoded value, and **⌘Delete** to clear the window. When text is selected, **⌘C** copies the selection. Images containing multiple QR codes display each decoded value separately.

## Build an app bundle

```sh
./scripts/build-app.sh
open dist/QRTool.app
```

The script builds a release executable, creates the app icon, and ad-hoc signs the bundle. It replaces an existing `dist/QRTool.app`.

## Test

```sh
swift test
```

The tests generate QR codes locally and exercise decoding and URL recognition. See [AGENTS.md](AGENTS.md) for contributor guidance.
