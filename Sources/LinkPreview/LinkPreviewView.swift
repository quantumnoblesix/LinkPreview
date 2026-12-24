//
//  LinkPreviewView.swift
//  LinkPreview
//
//  Created by Emanuele Corona.
//  Copyright © 2026 Emanuele Corona.
//  SPDX-License-Identifier: Apache-2.0
//

import SafariServices
import SwiftUI

/// A tappable preview of a web link, which opens in an in-app Safari view.
/// Shows nothing if the URL isn't a web link.
public struct LinkPreviewView: View {
    private struct Result {
        let url: URL
        let phase: LinkPreviewCard.Phase
    }

    private let url: URL?
    private let style: LinkPreviewStyle
    private let loader: LinkPreviewLoader

    @State private var result: Result?
    @State private var isShowingPage = false

    public init(url: URL?, style: LinkPreviewStyle = LinkPreviewStyle(), loader: LinkPreviewLoader = .shared) {
        self.url = url.flatMap(WebLink.normalized)
        self.style = style
        self.loader = loader
    }

    public var body: some View {
        if let url {
            Button {
                isShowingPage = true
            } label: {
                LinkPreviewCard(url: url, phase: phase(for: url), style: style)
            }
            .buttonStyle(PressedButtonStyle())
            .accessibilityAddTraits(.isLink)
            .fullScreenCover(isPresented: $isShowingPage) {
                SafariView(url: url).ignoresSafeArea()
            }
            .task(id: url) {
                await load(url)
            }
        }
    }

    /// Ignores a result left over from another link, which happens when a cell is reused.
    private func phase(for url: URL) -> LinkPreviewCard.Phase {
        if let result, result.url == url {
            return result.phase
        }
        return loader.cachedMetadata(for: url).map { .loaded($0) } ?? .loading
    }

    private func load(_ url: URL) async {
        let wasCached = loader.cachedMetadata(for: url) != nil
        let phase: LinkPreviewCard.Phase
        do {
            phase = try await .loaded(loader.metadata(for: url))
        } catch {
            phase = .failed
        }
        guard !Task.isCancelled else { return }
        withAnimation(wasCached ? nil : .spring) {
            result = Result(url: url, phase: phase)
        }
    }
}

private struct PressedButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.95 : 1)
            .opacity(configuration.isPressed ? 0.9 : 1)
            .animation(.spring, value: configuration.isPressed)
    }
}

private struct SafariView: UIViewControllerRepresentable {
    let url: URL

    func makeUIViewController(context: Context) -> SFSafariViewController {
        SFSafariViewController(url: url)
    }

    func updateUIViewController(_ controller: SFSafariViewController, context: Context) { }
}
