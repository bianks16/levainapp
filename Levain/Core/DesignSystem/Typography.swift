//
//  Typography.swift
//  Levain
//
//  Styled system fonts (rounded design) with defined roles.
//  Numeric styles use monospaced digits so the live ingredient
//  table doesn't jitter as slider values change.
//

import SwiftUI

enum Typo {

    static func display() -> Font {
        .system(size: 30, weight: .heavy, design: .rounded)
    }

    static func title() -> Font {
        .system(size: 22, weight: .bold, design: .rounded)
    }

    static func headline() -> Font {
        .system(size: 17, weight: .semibold, design: .rounded)
    }

    static func body() -> Font {
        .system(size: 15, weight: .medium, design: .rounded)
    }

    static func secondary() -> Font {
        .system(size: 13, weight: .medium, design: .rounded)
    }

    static func caption() -> Font {
        .system(size: 11, weight: .semibold, design: .rounded)
    }

    /// Big number readout (grams / percentages) — monospaced digits.
    static func number(_ size: CGFloat = 20) -> Font {
        .system(size: size, weight: .bold, design: .rounded).monospacedDigit()
    }

    /// Small tabular number for table rows.
    static func numberSmall() -> Font {
        .system(size: 15, weight: .semibold, design: .rounded).monospacedDigit()
    }
}

extension Text {
    /// Heading styling shortcut.
    func heading() -> Text {
        self.font(Typo.title()).foregroundColor(Theme.textHeading)
    }
}
