//
//  LinkMetadata.swift
//  LinkPreview
//
//  Created by Emanuele Corona.
//  Copyright © 2026 Emanuele Corona.
//  SPDX-License-Identifier: Apache-2.0
//

import UIKit

/// What a preview card shows about a link.
public struct LinkMetadata: Equatable, Sendable {
    public let title: String?
    /// The site's host, after any redirects.
    public let host: String?
    public let image: UIImage?
    public let icon: UIImage?

    public init(title: String?, host: String?, image: UIImage? = nil, icon: UIImage? = nil) {
        self.title = title
        self.host = host
        self.image = image
        self.icon = icon
    }
}

/// A source of link metadata.
public protocol LinkMetadataFetching: Sendable {
    func metadata(for url: URL) async throws -> LinkMetadata
}

public enum LinkPreviewError: Error {
    /// The page was reached but offers nothing to show.
    case noMetadata
    /// The link failed a moment ago and isn't being retried yet.
    case recentlyFailed
}
