//
//  Color+Levain.swift
//  Levain
//
//  The single source of truth for the warm-bakery palette.
//  Every hex value in the app lives here and nowhere else.
//

import SwiftUI

extension Color {
    /// Hex initializer, e.g. `Color(hex: 0xD9942B)`.
    init(hex: UInt, alpha: Double = 1) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255.0,
            green: Double((hex >> 8) & 0xFF) / 255.0,
            blue: Double(hex & 0xFF) / 255.0,
            opacity: alpha
        )
    }
}

/// Warm-bakery design tokens. Accessed from the main actor (all UI).
enum Theme {

    // MARK: Backgrounds
    static let bg = Color(hex: 0xFBF6EC)          // primary cream
    static let bgSecondary = Color(hex: 0xF4EBD8) // secondary
    static let bgDepth = Color(hex: 0xECDFC4)     // depth

    // MARK: Cards
    static let card = Color(hex: 0xFFFDF8)        // warm white
    static let cardHover = Color(hex: 0xFBF6EC)
    static let cardBorder = Color(hex: 0xE7D8BC)
    static let divider = Color(hex: 0xEFE4CE)

    // MARK: Primary — crust amber
    static let amber = Color(hex: 0xD9942B)
    static let amberActive = Color(hex: 0xBC7C1B)
    static let amberHighlight = Color(hex: 0xF0B75A)

    // MARK: Accent — rye brown
    static let rye = Color(hex: 0x9C6B37)
    static let ryeHighlight = Color(hex: 0xBE9060)

    // MARK: Lock — terracotta
    static let lock = Color(hex: 0xC4551F)
    static let lockHighlight = Color(hex: 0xDB7A48)

    // MARK: Ingredient fills
    static let dough = Color(hex: 0xF0E4C8)
    static let water = Color(hex: 0x6FB4C9)
    static let salt = Color(hex: 0xB9BEC4)

    // MARK: Status
    static let ok = Color(hex: 0x5B9E52)
    static let warn = Color(hex: 0xE1A32C)
    static let outOfRange = Color(hex: 0xC4551F)

    // MARK: Text
    static let textHeading = Color(hex: 0x3A2A16)
    static let textBody = Color(hex: 0x4E3A20)
    static let textSecondary = Color(hex: 0x7A6647)
    static let textDisabled = Color(hex: 0xA8916C)

    // MARK: Buttons
    static let primaryButtonFill = Color(hex: 0xD9942B)
    static let primaryButtonText = Color(hex: 0x2A1B08)
    static let lockButtonFill = Color(hex: 0xC4551F)
    static let lockButtonText = Color(hex: 0xFFF7F0)

    // MARK: Effects
    static let amberGlow = Color(hex: 0xD9942B, alpha: 0.22)
    static let softShadow = Color(hex: 0x5A4018, alpha: 0.10)

    // MARK: Gradients
    static var backgroundGradient: LinearGradient {
        LinearGradient(
            colors: [bg, bgSecondary],
            startPoint: .top,
            endPoint: .bottom
        )
    }

    static var amberGradient: LinearGradient {
        LinearGradient(
            colors: [amberHighlight, amber, amberActive],
            startPoint: .leading,
            endPoint: .trailing
        )
    }

    static var crustGradient: LinearGradient {
        LinearGradient(
            colors: [amberHighlight, amber],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}
