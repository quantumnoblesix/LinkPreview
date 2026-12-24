# Contributing to LinkPreview

- For anything larger than a small fix, open an issue first. Report vulnerabilities privately instead: see [SECURITY.md](SECURITY.md).
- Work on a fork and open a pull request to `main`. Every pull request needs the maintainer's review.
- Keep each pull request to one change, with its tests and docs, and add it to [CHANGELOG.md](CHANGELOG.md) under **Unreleased**.

## Rules

- No third-party dependencies, and nothing specific to one app.
- Swift 6 language mode. Every `@unchecked Sendable` has a comment saying why it's safe.
- Only `http` and `https` links may be loaded or opened.
- Never commit credentials, or configuration for AI coding tools.
- New source files start with the same header as the existing ones, including `SPDX-License-Identifier: Apache-2.0`.
- Published version tags never move. A fix is always a new version.

## Tests

Every bug fix comes with a test that fails without it. Run the suite on a simulator before opening a pull request:

```bash
xcodebuild test -scheme LinkPreview -destination 'platform=iOS Simulator,name=iPhone 17 Pro'
```

Tests have no host app, so real `LinkPresentation` fetches are unreliable there: use a stub `LinkMetadataFetching`, and check real links in an app.

## License

By contributing, you agree that your contributions are licensed under the [Apache License 2.0](LICENSE).
