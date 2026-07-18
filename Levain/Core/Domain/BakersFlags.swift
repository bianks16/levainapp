//
//  BakersFlags.swift
//  Levain
//
//  Soft warnings — never block input, only surface guidance.
//

import Foundation

enum FlagSeverity {
    case ok
    case warn
    case outOfRange
}

enum SaltDirection {
    case bland
    case salty
}

struct FormulaFlag: Equatable, Identifiable {
    let id: String
    let title: String
    let message: String
    let severity: FlagSeverity
    let symbol: String

    static func == (lhs: FormulaFlag, rhs: FormulaFlag) -> Bool {
        lhs.id == rhs.id && lhs.message == rhs.message
    }
}

enum BakersFlags {

    /// Standard baker's salt window.
    static let saltLow = Decimal(string: "1.8")!
    static let saltHigh = Decimal(string: "2.5")!

    static func flags(for f: Formula, saltCheckEnabled: Bool) -> [FormulaFlag] {
        var result: [FormulaFlag] = []

        // Hydration slack — wet dough handling note.
        if f.hydrationPct > 100 {
            result.append(
                FormulaFlag(
                    id: "hydration",
                    title: "Slack dough",
                    message: "Hydration above 100% is very wet — expect a sticky, open crumb and gentle handling.",
                    severity: .warn,
                    symbol: "drop.fill"
                )
            )
        }

        // Salt window.
        if saltCheckEnabled {
            if f.saltPct < saltLow {
                result.append(
                    FormulaFlag(
                        id: "salt",
                        title: "Under-salted",
                        message: "Salt below 1.8% can taste flat and ferment fast. Typical range is 1.8–2.5%.",
                        severity: .warn,
                        symbol: "exclamationmark.triangle.fill"
                    )
                )
            } else if f.saltPct > saltHigh {
                result.append(
                    FormulaFlag(
                        id: "salt",
                        title: "Salty",
                        message: "Salt above 2.5% will slow fermentation and read as salty. Typical range is 1.8–2.5%.",
                        severity: .warn,
                        symbol: "exclamationmark.triangle.fill"
                    )
                )
            }
        }

        // Add-in balance.
        let addInTotal = BakersMath.addInPctSum(f)
        if addInTotal > 40 {
            result.append(
                FormulaFlag(
                    id: "addins",
                    title: "Heavy add-ins",
                    message: "Add-ins total \(NSDecimalNumber(decimal: Rounding.round(addInTotal, places: 0)).intValue)% of flour — the dough may struggle to hold structure.",
                    severity: .outOfRange,
                    symbol: "circle.hexagongrid.fill"
                )
            )
        }

        return result
    }

    /// Direction helper for callers that want the salt state explicitly.
    static func saltDirection(for f: Formula) -> SaltDirection? {
        if f.saltPct < saltLow { return .bland }
        if f.saltPct > saltHigh { return .salty }
        return nil
    }
}
