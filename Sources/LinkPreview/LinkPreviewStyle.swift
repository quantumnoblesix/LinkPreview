//
//  LinkPreviewStyle.swift
//  LinkPreview
//
//  Created by Emanuele Corona.
//  Copyright © 2026 Emanuele Corona.
//  SPDX-License-Identifier: Apache-2.0
//

import SwiftUI

public struct LinkPreviewStyle {
    public var backgroundColor: Color
    public var primaryColor: Color
    public var secondaryColor: Color
    public var titleLineLimit: Int
    public var cornerRadius: CGFloat

    public init(backgroundColor: Color = Color(.systemGray5),
                primaryColor: Color = .primary,
                secondaryColor: Color = .secondary,
                titleLineLimit: Int = 3,
                cornerRadius: CGFloat = 12) {
        self.backgroundColor = backgroundColor
        self.primaryColor = primaryColor
        self.secondaryColor = secondaryColor
        self.titleLineLimit = titleLineLimit
        self.cornerRadius = cornerRadius
    }
}
