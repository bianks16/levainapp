//
//  Rounding.swift
//  Levain
//
//  Display-only rounding. The math engine never rounds; only the
//  formatters call these helpers so internal precision is preserved.
//

import Foundation

enum Rounding {
    /// Rounds a Decimal to `places` decimal places using plain (half-up) rounding.
    static func round(_ value: Decimal, places: Int) -> Decimal {
        var input = value
        var result = Decimal()
        NSDecimalRound(&result, &input, places, .plain)
        return result
    }

    /// Clamp a Decimal into a closed range.
    static func clamp(_ value: Decimal, _ lower: Decimal, _ upper: Decimal) -> Decimal {
        min(max(value, lower), upper)
    }
}

extension Decimal {
    /// Convenience Double bridge (used only at UI boundaries, never in math).
    var doubleValue: Double {
        NSDecimalNumber(decimal: self).doubleValue
    }
}
