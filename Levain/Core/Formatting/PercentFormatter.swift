//
//  PercentFormatter.swift
//  Levain
//
//  Formats baker's-percentage values (Decimal) for the % column.
//  One decimal place, trailing ".0" trimmed: 75 → "75%", 2.1 → "2.1%".
//

import Foundation

enum PercentFormatter {
    static func string(_ pct: Decimal, showSymbol: Bool = true) -> String {
        let rounded = Rounding.round(pct, places: 1)
        let formatter = NumberFormatter()
        formatter.locale = Locale(identifier: "en_US")
        formatter.numberStyle = .decimal
        formatter.minimumFractionDigits = 0
        formatter.maximumFractionDigits = 1
        let number = formatter.string(from: NSDecimalNumber(decimal: rounded)) ?? "\(rounded)"
        return showSymbol ? "\(number)%" : number
    }
}
