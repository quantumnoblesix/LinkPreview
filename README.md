# LinkPreview

A SwiftUI card that previews a web link. iOS 17+, no third-party dependencies.

## Installation

Add the package in Xcode or in `Package.swift`:

```swift
.package(url: "https://github.com/quantumnoblesix/LinkPreview", from: "1.0.0")
```

```swift
.product(name: "LinkPreview", package: "LinkPreview")
```

## Usage

```swift
import LinkPreview

LinkPreviewView(url: url)

LinkPreviewView(url: url,
                style: LinkPreviewStyle(backgroundColor: .gray.opacity(0.2),
                                        primaryColor: .primary,
                                        secondaryColor: .secondary))
```

- Metadata comes from Apple's `LinkPresentation`, fetched on the device: the linked site sees the user's IP address.
- Results are kept in memory by `LinkPreviewLoader.shared`. Simultaneous requests for one link share a single fetch, and a failed link is not retried for a minute.
- A link that can't be previewed stays visible as a compact, tappable chip.
- Links without a scheme (`www.example.com`) are treated as `https`. Anything other than `http` and `https` shows nothing.
- Tapping opens the link in an in-app Safari view.

To get metadata from somewhere else, implement `LinkMetadataFetching` and pass `LinkPreviewLoader(fetcher:)` to the view.

## Tests

The package is iOS-only, so run the tests on a simulator, from this folder:

```bash
xcodebuild test -scheme LinkPreview -destination 'platform=iOS Simulator,name=iPhone 17 Pro'
```

## Contributing and security

See [CONTRIBUTING.md](CONTRIBUTING.md). Report vulnerabilities privately, as described in [SECURITY.md](SECURITY.md).

## License

[Apache License 2.0](LICENSE). Copyright 2026 Emanuele Corona.
