//
//  LinkPresentationFetcher.swift
//  LinkPreview
//
//  Created by Emanuele Corona.
//  Copyright © 2026 Emanuele Corona.
//  SPDX-License-Identifier: Apache-2.0
//

import ImageIO
import LinkPresentation
import UIKit
import UniformTypeIdentifiers

/// Fetches metadata on the device with Apple's `LinkPresentation`.
public struct LinkPresentationFetcher: LinkMetadataFetching {
    private static let maxImagePixelSize = 1000
    private static let maxIconPixelSize = 128

    private let timeout: TimeInterval

    public init(timeout: TimeInterval = 15) {
        self.timeout = timeout
    }

    public func metadata(for url: URL) async throws -> LinkMetadata {
        let response = try await Self.fetch(url, timeout: timeout)
        async let image = Self.loadImage(from: response.imageProvider, maxPixelSize: Self.maxImagePixelSize)
        async let icon = Self.loadImage(from: response.iconProvider, maxPixelSize: Self.maxIconPixelSize)

        let metadata = await LinkMetadata(title: response.title,
                                          host: response.url?.host() ?? url.host(),
                                          image: image,
                                          icon: icon)
        guard metadata.title != nil || metadata.image != nil else {
            throw LinkPreviewError.noMetadata
        }
        return metadata
    }

    /// `NSItemProvider` is thread-safe but not marked `Sendable`.
    private struct Response: @unchecked Sendable {
        let title: String?
        let url: URL?
        let imageProvider: NSItemProvider?
        let iconProvider: NSItemProvider?
    }

    /// `LPMetadataProvider` is backed by WebKit, so it is created and started on the main thread.
    @MainActor
    private static func fetch(_ url: URL, timeout: TimeInterval) async throws -> Response {
        let provider = LPMetadataProvider()
        provider.timeout = timeout
        defer { withExtendedLifetime(provider) { } }

        return try await withCheckedThrowingContinuation { continuation in
            // Called on a background queue: `@Sendable` keeps the closure off the main actor.
            provider.startFetchingMetadata(for: url) { @Sendable metadata, error in
                guard let metadata else {
                    continuation.resume(throwing: error ?? LinkPreviewError.noMetadata)
                    return
                }
                continuation.resume(returning: Response(title: metadata.title,
                                                        url: metadata.url,
                                                        imageProvider: metadata.imageProvider,
                                                        iconProvider: metadata.iconProvider))
            }
        }
    }

    private static func loadImage(from provider: NSItemProvider?, maxPixelSize: Int) async -> UIImage? {
        guard let provider, provider.hasItemConformingToTypeIdentifier(UTType.image.identifier) else {
            return nil
        }
        let data: Data? = await withCheckedContinuation { continuation in
            _ = provider.loadDataRepresentation(forTypeIdentifier: UTType.image.identifier) { @Sendable data, _ in
                continuation.resume(returning: data)
            }
        }
        return data.flatMap { downsampledImage(from: $0, maxPixelSize: maxPixelSize) }
    }

    /// Decodes at display size, so that a huge image is never fully held in memory.
    static func downsampledImage(from data: Data, maxPixelSize: Int) -> UIImage? {
        guard let source = CGImageSourceCreateWithData(data as CFData, nil) else { return nil }
        let options: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceShouldCacheImmediately: true,
            kCGImageSourceThumbnailMaxPixelSize: maxPixelSize,
        ]
        return CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary).map { UIImage(cgImage: $0) }
    }
}
