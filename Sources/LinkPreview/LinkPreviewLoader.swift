//
//  LinkPreviewLoader.swift
//  LinkPreview
//
//  Created by Emanuele Corona.
//  Copyright © 2026 Emanuele Corona.
//  SPDX-License-Identifier: Apache-2.0
//

import UIKit

/// Loads link metadata, keeping results in memory and sharing simultaneous requests for the same link.
@MainActor
public final class LinkPreviewLoader {
    public static let shared = LinkPreviewLoader()

    private final class CacheEntry {
        let metadata: LinkMetadata
        init(_ metadata: LinkMetadata) { self.metadata = metadata }
    }

    private let fetcher: any LinkMetadataFetching
    private let failureLifetime: TimeInterval
    private let now: () -> Date

    private let cache = NSCache<NSURL, CacheEntry>()
    private var requests: [URL: Task<LinkMetadata, any Error>] = [:]
    private var failureDates: [URL: Date] = [:]

    /// - Parameter failureLifetime: how long to wait before retrying a link that failed.
    public convenience init(fetcher: any LinkMetadataFetching = LinkPresentationFetcher(),
                            failureLifetime: TimeInterval = 60) {
        self.init(fetcher: fetcher, failureLifetime: failureLifetime, now: Date.init)
    }

    init(fetcher: any LinkMetadataFetching, failureLifetime: TimeInterval, now: @escaping () -> Date) {
        self.fetcher = fetcher
        self.failureLifetime = failureLifetime
        self.now = now
        cache.countLimit = 200
        cache.totalCostLimit = 50 * 1024 * 1024
    }

    /// The metadata already in memory, if any. Lets a recycled cell draw its card straight away.
    public func cachedMetadata(for url: URL) -> LinkMetadata? {
        cache.object(forKey: url as NSURL)?.metadata
    }

    /// The fetch carries on if the caller is cancelled, so scrolling past a link still fills the cache.
    public func metadata(for url: URL) async throws -> LinkMetadata {
        if let cached = cachedMetadata(for: url) {
            return cached
        }
        if let request = requests[url] {
            return try await request.value
        }
        if let failureDate = failureDates[url], now().timeIntervalSince(failureDate) < failureLifetime {
            throw LinkPreviewError.recentlyFailed
        }

        let request = Task {
            defer { requests[url] = nil }
            do {
                let metadata = try await fetcher.metadata(for: url)
                failureDates[url] = nil
                cache.setObject(CacheEntry(metadata), forKey: url as NSURL, cost: metadata.memoryCost)
                return metadata
            } catch {
                recordFailure(of: url)
                throw error
            }
        }
        requests[url] = request
        return try await request.value
    }

    private func recordFailure(of url: URL) {
        let date = now()
        failureDates = failureDates.filter { date.timeIntervalSince($0.value) < failureLifetime }
        failureDates[url] = date
    }
}

private extension LinkMetadata {
    var memoryCost: Int {
        [image, icon].compactMap { $0?.cgImage }.reduce(0) { $0 + $1.bytesPerRow * $1.height }
    }
}
