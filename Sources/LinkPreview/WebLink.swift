//
//  WebLink.swift
//  LinkPreview
//
//  Created by Emanuele Corona.
//  Copyright © 2026 Emanuele Corona.
//  SPDX-License-Identifier: Apache-2.0
//

import Foundation

enum WebLink {
    /// The link as an `http(s)` URL with a host, or nil if it can't be opened as a web page.
    /// `https` is assumed when the scheme is missing, as in `www.example.com`.
    static func normalized(_ url: URL) -> URL? {
        let string = url.absoluteString
        if let scheme = url.scheme {
            let rest = string.dropFirst(scheme.count + 1)
            if rest.hasPrefix("//") {
                return isWeb(url) ? url : nil
            }
            // "example.com:8080" parses as a scheme too, unlike "mailto:" or "tel:".
            guard scheme.contains("."), rest.first?.isNumber == true else { return nil }
        }
        return URL(string: "https://" + string).flatMap { isWeb($0) ? $0 : nil }
    }

    private static func isWeb(_ url: URL) -> Bool {
        guard let scheme = url.scheme?.lowercased(), let host = url.host() else { return false }
        return ["http", "https"].contains(scheme) && !host.isEmpty
    }
}
