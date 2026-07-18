//
//  BenchViewState.swift
//  Levain
//
//  The derived surface the bench view renders, plus the slider ranges.
//  (The math source of truth stays the presenter's Formula; this is the
//  read-only bundle computed from it.)
//

import Foundation

/// Practical slider ranges for the bench. The engine's Bounds are wider,
/// so re-solved values (e.g. flour under a total lock) never crash even
/// when they run past a slider's visible end.
enum SliderConfig {
    static let flour: ClosedRange<Decimal> = 100...2500
    static let flourStep: Decimal = 5

    static let hydration: ClosedRange<Decimal> = 50...120
    static let hydrationStep: Decimal = 1

    static let starter: ClosedRange<Decimal> = 0...40
    static let starterStep: Decimal = 1

    static let salt: ClosedRange<Decimal> = 0...4
    static let saltStep: Decimal = Decimal(string: "0.1")!

    static let addIn: ClosedRange<Decimal> = 0...30
    static let addInStep: Decimal = 1

    static let loaves: ClosedRange<Int> = 1...12

    static let perLoaf: ClosedRange<Decimal> = 200...1500
    static let perLoafStep: Decimal = 10
}

struct BenchViewState {
    let breakdown: GramBreakdown
    let flags: [FormulaFlag]
    let isLinked: Bool          // total or loaves is locked → sliders dance
    let perLoafEditable: Bool   // loaves lock → per-loaf becomes a control
}

/// The common add-ins offered as quick chips.
struct AddInOption: Identifiable {
    let id = UUID()
    let name: String
    let symbol: String
    let defaultPct: Decimal
}

enum AddInCatalog {
    static let options: [AddInOption] = [
        AddInOption(name: "Seeds", symbol: "circle.grid.3x3.fill", defaultPct: 8),
        AddInOption(name: "Butter", symbol: "square.fill", defaultPct: 5),
        AddInOption(name: "Malt", symbol: "drop.triangle.fill", defaultPct: 2),
        AddInOption(name: "Olives", symbol: "circle.fill", defaultPct: 12),
        AddInOption(name: "Walnuts", symbol: "leaf.fill", defaultPct: 15)
    ]
}
