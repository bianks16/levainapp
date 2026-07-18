//
//  WeightFormatter.swift
//  Levain
//
//  The ONLY place Measurement / unit conversion happens. Takes a
//  precise Decimal (grams) and renders a display string in the chosen
//  unit. Never used inside the math engine, so internal precision is
//  never lost — switching units only reformats.
//

import Foundation

struct WeightFormatter {
    let unit: MeasurementUnit

    /// Renders grams in the chosen unit, e.g. "612 g" / "21.6 oz".
    func string(_ grams: Decimal, showUnit: Bool = true) -> String {
        switch unit {
        case .grams:
            let places = grams < 100 && grams != 0 ? 1 : 0
            let rounded = Rounding.round(grams, places: places)
            let number = Self.plain(rounded, maxPlaces: places)
            return showUnit ? "\(number) g" : number

        case .ounces:
            // Convert only at output, via Measurement (display only).
            let oz = Measurement(value: grams.doubleValue, unit: UnitMass.grams)
                .converted(to: .ounces).value
            let rounded = Rounding.round(Decimal(oz), places: 2)
            let number = Self.plain(rounded, maxPlaces: 2)
            return showUnit ? "\(number) oz" : number
        }
    }

    /// Formats a Decimal without scientific notation, trimming trailing zeros.
    static func plain(_ value: Decimal, maxPlaces: Int) -> String {
        let formatter = NumberFormatter()
        formatter.locale = Locale(identifier: "en_US")
        formatter.numberStyle = .decimal
        formatter.minimumFractionDigits = 0
        formatter.maximumFractionDigits = maxPlaces
        formatter.usesGroupingSeparator = true
        return formatter.string(from: NSDecimalNumber(decimal: value)) ?? "\(value)"
    }
}
