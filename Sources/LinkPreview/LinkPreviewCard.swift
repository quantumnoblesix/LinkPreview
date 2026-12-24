//
//  LinkPreviewCard.swift
//  LinkPreview
//
//  Created by Emanuele Corona.
//  Copyright © 2026 Emanuele Corona.
//  SPDX-License-Identifier: Apache-2.0
//

import SwiftUI

/// Draws a preview in a given state, with no loading or interaction of its own.
struct LinkPreviewCard: View {
    enum Phase: Equatable {
        case loading
        case loaded(LinkMetadata)
        case failed
    }

    /// Narrower images (logos, favicons) look bad stretched across the card, so they become a thumbnail.
    private static let minBannerPixelWidth: CGFloat = 300

    let url: URL
    let phase: Phase
    let style: LinkPreviewStyle

    var body: some View {
        switch phase {
        case .loading:
            chip {
                ProgressView()
                    .controlSize(.small)
                    .tint(style.secondaryColor)
            }
        case .failed:
            chip {
                Image(systemName: "link")
                    .foregroundStyle(style.secondaryColor)
            }
        case .loaded(let metadata):
            card(metadata)
        }
    }

    private func chip(@ViewBuilder leading: () -> some View) -> some View {
        HStack(spacing: 8) {
            leading()
            Text(url.host() ?? url.absoluteString)
                .foregroundStyle(style.primaryColor)
                .lineLimit(1)
                .truncationMode(.middle)
        }
        .font(.caption)
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(style.backgroundColor, in: .capsule)
    }

    private func card(_ metadata: LinkMetadata) -> some View {
        let banner = metadata.image.flatMap { $0.size.width * $0.scale >= Self.minBannerPixelWidth ? $0 : nil }

        return VStack(alignment: .leading, spacing: 0) {
            if let banner {
                Color.clear
                    .aspectRatio(1.91, contentMode: .fit) // The Open Graph image ratio
                    .overlay {
                        Image(uiImage: banner)
                            .resizable()
                            .scaledToFill()
                    }
                    .clipped()
                    .overlay(alignment: .bottomTrailing) {
                        if let icon = metadata.icon {
                            thumbnail(icon).padding(8)
                        }
                    }
                    .accessibilityHidden(true)
            }
            HStack(spacing: 8) {
                texts(metadata)
                if banner != nil {
                    Spacer(minLength: 0)
                } else if let image = metadata.icon ?? metadata.image {
                    thumbnail(image).accessibilityHidden(true)
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
        }
        .background(style.backgroundColor)
        .clipShape(.rect(cornerRadius: style.cornerRadius))
    }

    private func texts(_ metadata: LinkMetadata) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            if let title = metadata.title {
                Text(title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(style.primaryColor)
                    .lineLimit(style.titleLineLimit)
            }
            if let host = metadata.host {
                Text(host)
                    .font(.footnote)
                    .foregroundStyle(style.secondaryColor)
                    .lineLimit(1)
                    .truncationMode(.middle)
            }
        }
        .multilineTextAlignment(.leading)
    }

    private func thumbnail(_ image: UIImage) -> some View {
        Image(uiImage: image)
            .resizable()
            .scaledToFit()
            .frame(width: 32, height: 32)
            .clipShape(.rect(cornerRadius: 6))
    }
}
