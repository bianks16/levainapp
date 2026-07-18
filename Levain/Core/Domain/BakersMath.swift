//
//  BakersMath.swift
//  Levain
//
//  The pure Decimal engine — the heart of the app. Zero SwiftUI.
//  Every arithmetic operation lives here; nothing rounds (rounding is
//  a display concern handled by the formatters).
//
//  Baker's math: flour is always 100%; everything else is a percentage
//  of flour. The "lock" pins one of three targets and every edit
//  re-solves the rest around it.
//

import Foundation

/// All ingredient grams derived from a formula's current flour weight.
struct GramBreakdown: Equatable {
    let flourG: Decimal
    let waterG: Decimal
    let starterG: Decimal
    let saltG: Decimal
    let addInG: [Decimal]        // parallel to formula.addIns
    let totalDoughG: Decimal
    let perLoafG: Decimal
}

/// One user edit. `apply(_:to:)` turns it into a new consistent formula.
enum EditIntent {
    case flourGrams(Decimal)          // linked slider A
    case hydrationPct(Decimal)        // linked slider B
    case starterPct(Decimal)
    case saltPct(Decimal)
    case addInPct(index: Int, Decimal)
    case addAddIn(name: String, pct: Decimal)
    case removeAddIn(index: Int)
    case loaves(Int)
    case perLoafG(Decimal)
    case lock(LockTarget)
    case name(String)
}

/// Valid input ranges. Edits are clamped so the app never divides by
/// zero or produces nonsense — but nothing is *blocked* (warnings are
/// surfaced separately by BakersFlags).
enum Bounds {
    static let flour: ClosedRange<Decimal> = 20...20000
    static let hydration: ClosedRange<Decimal> = 30...140
    static let starter: ClosedRange<Decimal> = 0...60
    static let salt: ClosedRange<Decimal> = 0...6
    static let addIn: ClosedRange<Decimal> = 0...200
    static let loaves: ClosedRange<Int> = 1...24
    static let perLoaf: ClosedRange<Decimal> = 100...2500
}

enum BakersMath {

    // MARK: - Core identities

    /// The multiplier that turns flour grams into total dough grams.
    static func ratioSum(_ f: Formula) -> Decimal {
        let addInTotal = f.addIns.reduce(Decimal(0)) { $0 + $1.pct }
        return 1 + (f.hydrationPct + f.starterPct + f.saltPct + addInTotal) / 100
    }

    static func addInPctSum(_ f: Formula) -> Decimal {
        f.addIns.reduce(Decimal(0)) { $0 + $1.pct }
    }

    /// All grams derived from the formula's current flour weight.
    static func breakdown(_ f: Formula) -> GramBreakdown {
        let flour = f.flourG
        let water = flour * f.hydrationPct / 100
        let starter = flour * f.starterPct / 100
        let salt = flour * f.saltPct / 100
        let addInG = f.addIns.map { flour * $0.pct / 100 }
        let total = flour * ratioSum(f)
        let loaves = Decimal(max(1, f.loaves))
        return GramBreakdown(
            flourG: flour,
            waterG: water,
            starterG: starter,
            saltG: salt,
            addInG: addInG,
            totalDoughG: total,
            perLoafG: total / loaves
        )
    }

    // MARK: - Inverse solve

    /// flour = T / ratioSum. Used whenever total dough is held.
    static func flour(forTotalDough total: Decimal, ratioSum r: Decimal) -> Decimal {
        guard r > 0 else { return total }
        return Rounding.clamp(total / r, Bounds.flour.lowerBound, Bounds.flour.upperBound)
    }

    /// The total dough weight currently held by the lock (nil when flour is locked).
    static func heldTotalDough(_ f: Formula) -> Decimal? {
        switch f.lockedField {
        case .flour:
            return nil
        case .totalDough:
            return breakdown(f).totalDoughG
        case .loaves:
            return Decimal(max(1, f.loaves)) * f.perLoafG
        }
    }

    // MARK: - The single entry point

    /// Apply one edit and return a fully self-consistent formula.
    static func apply(_ intent: EditIntent, to formula: Formula) -> Formula {
        var f = formula

        switch intent {
        case .name(let value):
            f.name = value

        case .lock(let target):
            // Switching the lock never jumps values; it only governs
            // future edits. Current numbers are preserved.
            f.lockedField = target

        case .flourGrams(let value):
            applyFlourDrag(&f, value: value)

        case .hydrationPct(let value):
            applyPercentEdit(&f) { $0.hydrationPct = Rounding.clamp(value, Bounds.hydration.lowerBound, Bounds.hydration.upperBound) }

        case .starterPct(let value):
            applyPercentEdit(&f) { $0.starterPct = Rounding.clamp(value, Bounds.starter.lowerBound, Bounds.starter.upperBound) }

        case .saltPct(let value):
            applyPercentEdit(&f) { $0.saltPct = Rounding.clamp(value, Bounds.salt.lowerBound, Bounds.salt.upperBound) }

        case .addInPct(let index, let value):
            applyPercentEdit(&f) {
                if $0.addIns.indices.contains(index) {
                    $0.addIns[index].pct = Rounding.clamp(value, Bounds.addIn.lowerBound, Bounds.addIn.upperBound)
                }
            }

        case .addAddIn(let name, let pct):
            applyPercentEdit(&f) {
                $0.addIns.append(AddIn(name: name, pct: Rounding.clamp(pct, Bounds.addIn.lowerBound, Bounds.addIn.upperBound)))
            }

        case .removeAddIn(let index):
            applyPercentEdit(&f) {
                if $0.addIns.indices.contains(index) { $0.addIns.remove(at: index) }
            }

        case .loaves(let n):
            applyLoaves(&f, n: min(max(n, Bounds.loaves.lowerBound), Bounds.loaves.upperBound))

        case .perLoafG(let value):
            applyPerLoaf(&f, value: Rounding.clamp(value, Bounds.perLoaf.lowerBound, Bounds.perLoaf.upperBound))
        }

        // Normalize the stored per-loaf weight to stay consistent with total.
        // (Safe for every lock: under Loaves lock this reproduces the held
        // per-loaf value exactly, since flour was derived from it.)
        f.perLoafG = breakdown(f).perLoafG
        return f
    }

    // MARK: - Edit helpers

    /// A percentage changed. Under Flour lock the flour stays put and the
    /// total moves. Under Total/Loaves lock the flour absorbs the change so
    /// the held total is preserved.
    private static func applyPercentEdit(_ f: inout Formula, _ mutate: (inout Formula) -> Void) {
        let heldTotal = heldTotalDough(f)   // captured before mutation
        mutate(&f)
        switch f.lockedField {
        case .flour:
            break                            // total re-derives naturally
        case .totalDough, .loaves:
            if let total = heldTotal {
                f.flourG = flour(forTotalDough: total, ratioSum: ratioSum(f))
            }
        }
    }

    /// The flour slider was dragged. Under Flour lock the flour value itself
    /// changes. Under Total/Loaves lock the *hydration* re-solves so both
    /// linked sliders "dance" together while the total stays nailed down.
    private static func applyFlourDrag(_ f: inout Formula, value: Decimal) {
        let newFlour = Rounding.clamp(value, Bounds.flour.lowerBound, Bounds.flour.upperBound)

        switch f.lockedField {
        case .flour:
            f.flourG = newFlour

        case .totalDough, .loaves:
            guard let total = heldTotalDough(f), newFlour > 0 else {
                f.flourG = newFlour
                return
            }
            // ratioNeeded = total / newFlour ⇒ hydration = (ratioNeeded - 1)*100 - others
            let ratioNeeded = total / newFlour
            let others = f.starterPct + f.saltPct + addInPctSum(f)
            let solvedHyd = (ratioNeeded - 1) * 100 - others
            let clampedHyd = Rounding.clamp(solvedHyd, Bounds.hydration.lowerBound, Bounds.hydration.upperBound)
            f.hydrationPct = clampedHyd
            if clampedHyd == solvedHyd {
                f.flourG = newFlour
            } else {
                // Hydration hit a bound — re-derive flour so total stays exact.
                f.flourG = flour(forTotalDough: total, ratioSum: ratioSum(f))
            }
        }
    }

    /// The loaves count changed.
    private static func applyLoaves(_ f: inout Formula, n: Int) {
        switch f.lockedField {
        case .flour, .totalDough:
            f.loaves = n                     // per-loaf re-derives from total
        case .loaves:
            // Hold per-loaf; recompute total = loaves * perLoaf; flour scales.
            f.loaves = n
            let total = Decimal(n) * f.perLoafG
            f.flourG = flour(forTotalDough: total, ratioSum: ratioSum(f))
        }
    }

    /// The per-loaf weight was dragged (only exposed under Loaves lock).
    /// Rescales the whole batch to the new loaf size, holding proportions.
    private static func applyPerLoaf(_ f: inout Formula, value: Decimal) {
        let total = value * Decimal(max(1, f.loaves))
        f.flourG = flour(forTotalDough: total, ratioSum: ratioSum(f))
    }
}
