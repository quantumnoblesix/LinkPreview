//
//  WebLinkTests.swift
//  LinkPreviewTests
//
//  Created by Emanuele Corona.
//  Copyright © 2026 Emanuele Corona.
//  SPDX-License-Identifier: Apache-2.0
//

import Foundation
@testable import LinkPreview
import Testing

struct WebLinkTests {
    @Test(arguments: [
        ("https://example.com/a?b=c", "https://example.com/a?b=c"),
        ("http://example.com", "http://example.com"),
        ("HTTPS://example.com", "HTTPS://example.com"),
        ("www.example.com", "https://www.example.com"),
        ("example.com/path", "https://example.com/path"),
        ("example.com:8080/path", "https://example.com:8080/path"),
        ("example.com/?next=https://other.com", "https://example.com/?next=https://other.com"),
    ])
    func normalizesWebLinks(input: String, expected: String) throws {
        let url = try #require(URL(string: input))
        #expect(WebLink.normalized(url)?.absoluteString == expected)
    }

    @Test(arguments: ["mailto:a@example.com", "tel:12345", "ftp://example.com", "file:///etc/hosts", "https://"])
    func rejectsOtherLinks(input: String) throws {
        let url = try #require(URL(string: input))
        #expect(WebLink.normalized(url) == nil)
    }
}
