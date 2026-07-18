//
//  Spacing.swift
//  Levain
//
//  Layout constants shared across cards, sliders and chips so the
//  Formula Bench stays visually consistent.
//

import SwiftUI

enum Layout {
    static let cardRadius: CGFloat = 18
    static let chipRadius: CGFloat = 12
    static let controlRadius: CGFloat = 14

    static let cardPadding: CGFloat = 16
    static let sectionSpacing: CGFloat = 14
    static let rowSpacing: CGFloat = 10
    static let screenPadding: CGFloat = 16

    static let borderWidth: CGFloat = 1
    static let sliderTrackHeight: CGFloat = 10
    static let sliderThumbSize: CGFloat = 26
}

extension View {
    /// Standard soft bakery card shadow.
    func bakeryShadow() -> some View {
        self.shadow(color: Theme.softShadow, radius: 10, x: 0, y: 6)
    }
}
