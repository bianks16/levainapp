//
//  Presets.swift
//  Levain
//
//  Starter formulas offered during onboarding and on the bench.
//

import Foundation

struct FormulaPreset: Identifiable, Equatable {
    let id: String
    let name: String
    let hydration: Decimal
    let starter: Decimal
    let salt: Decimal
    let addIns: [AddIn]
    let blurb: String
    let symbol: String

    /// Build a concrete formula from this preset, sized to the user's
    /// default loaf weight and loaf count.
    func makeFormula(defaultLoafWeight: Decimal, loaves: Int) -> Formula {
        let total = defaultLoafWeight * Decimal(max(1, loaves))
        var draft = Formula(
            name: name,
            flourG: 500,                  // placeholder, solved below
            hydrationPct: hydration,
            starterPct: starter,
            saltPct: salt,
            addIns: addIns,
            loaves: loaves,
            perLoafG: defaultLoafWeight,
            lockedField: .flour
        )
        // Solve flour so the batch matches the requested total dough weight.
        draft.flourG = BakersMath.flour(forTotalDough: total, ratioSum: BakersMath.ratioSum(draft))
        draft.perLoafG = BakersMath.breakdown(draft).perLoafG
        return draft
    }
}

enum Presets {
    static let all: [FormulaPreset] = [
        FormulaPreset(
            id: "country",
            name: "Country Sourdough",
            hydration: 75,
            starter: 20,
            salt: 2,
            addIns: [],
            blurb: "The everyday all-rounder. Open, tangy, forgiving.",
            symbol: "circle.grid.cross.fill"
        ),
        FormulaPreset(
            id: "baguette",
            name: "Baguette",
            hydration: 68,
            starter: 15,
            salt: Decimal(string: "2.1")!,
            addIns: [],
            blurb: "Lower hydration, crisp crust, thin ears.",
            symbol: "line.diagonal"
        ),
        FormulaPreset(
            id: "rye",
            name: "Rye",
            hydration: 85,
            starter: 25,
            salt: 2,
            addIns: [AddIn(name: "Caraway", pct: 2)],
            blurb: "High hydration, dense and hearty. Sticky by design.",
            symbol: "leaf.fill"
        ),
        FormulaPreset(
            id: "blank",
            name: "Blank Formula",
            hydration: 70,
            starter: 18,
            salt: 2,
            addIns: [],
            blurb: "A clean slate — start from a neutral base.",
            symbol: "square.dashed"
        )
    ]

    static func preset(id: String) -> FormulaPreset {
        all.first { $0.id == id } ?? all[0]
    }
}
