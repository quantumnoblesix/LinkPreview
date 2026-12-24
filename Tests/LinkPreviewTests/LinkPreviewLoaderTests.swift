//
//  LinkPreviewLoaderTests.swift
//  LinkPreviewTests
//
//  Created by Emanuele Corona.
//  Copyright © 2026 Emanuele Corona.
//  SPDX-License-Identifier: Apache-2.0
//

import Foundation
@testable import LinkPreview
import Testing

@MainActor
struct LinkPreviewLoaderTests {
    private let url = URL(string: "https://example.com")!

    @Test func cachesResults() async throws {
        let fetcher = StubFetcher()
        let loader = LinkPreviewLoader(fetcher: fetcher)

        #expect(loader.cachedMetadata(for: url) == nil)
        let metadata = try await loader.metadata(for: url)
        #expect(loader.cachedMetadata(for: url) == metadata)
        _ = try await loader.metadata(for: url)
        #expect(await fetcher.callCount == 1)
    }

    @Test func sharesSimultaneousRequests() async throws {
        let fetcher = StubFetcher(delay: .milliseconds(50))
        let loader = LinkPreviewLoader(fetcher: fetcher)

        async let first = loader.metadata(for: url)
        async let second = loader.metadata(for: url)
        #expect(try await first == second)
        #expect(await fetcher.callCount == 1)
    }

    @Test func finishesTheFetchWhenTheCallerIsCancelled() async throws {
        let fetcher = StubFetcher(delay: .milliseconds(50))
        let loader = LinkPreviewLoader(fetcher: fetcher)

        let caller = Task { try await loader.metadata(for: url) }
        await Task.yield()
        caller.cancel()
        _ = try await caller.value
        #expect(loader.cachedMetadata(for: url) != nil)
    }

    @Test func retriesAFailureOnlyAfterItExpires() async throws {
        let fetcher = StubFetcher(failures: 1)
        var date = Date(timeIntervalSince1970: 0)
        let loader = LinkPreviewLoader(fetcher: fetcher, failureLifetime: 60, now: { date })

        await #expect(throws: LinkPreviewError.noMetadata) { try await loader.metadata(for: url) }
        date += 59
        await #expect(throws: LinkPreviewError.recentlyFailed) { try await loader.metadata(for: url) }
        #expect(await fetcher.callCount == 1)

        date += 1
        _ = try await loader.metadata(for: url)
        #expect(await fetcher.callCount == 2)
    }
}

private actor StubFetcher: LinkMetadataFetching {
    private(set) var callCount = 0
    private var failures: Int
    private let delay: Duration

    init(failures: Int = 0, delay: Duration = .zero) {
        self.failures = failures
        self.delay = delay
    }

    func metadata(for url: URL) async throws -> LinkMetadata {
        callCount += 1
        try await Task.sleep(for: delay)
        if failures > 0 {
            failures -= 1
            throw LinkPreviewError.noMetadata
        }
        return LinkMetadata(title: "Title", host: url.host())
    }
}
