//
//  Formula.swift
//  Levain
//
//  Core entities. Pure value types — no arithmetic beyond trivial
//  passthroughs; all derivation happens in BakersMath.
//

import Foundation

/// What the "lock" pins in place.
enum LockTarget: String, Codable, CaseIterable, Identifiable {
    case flour
    case totalDough
    case loaves

    var id: String { rawValue }

    var title: String {
        switch self {
        case .flour: return "Flour"
        case .totalDough: return "Total Dough"
        case .loaves: return "Loaves"
        }
    }

    var symbol: String {
        switch self {
        case .flour: return "square.grid.2x2"
        case .totalDough: return "scalemass"
        case .loaves: return "rectangle.stack"
        }
    }
}

/// An extra ingredient expressed as a baker's percentage of flour.
struct AddIn: Codable, Identifiable, Equatable, Hashable {
    var id: UUID
    var name: String
    var pct: Decimal

    init(id: UUID = UUID(), name: String, pct: Decimal) {
        self.id = id
        self.name = name
        self.pct = pct
    }
}

/// The whole recipe, expressed in baker's percentages.
/// Flour is always 100%; everything else is a percentage of flour.
struct Formula: Codable, Identifiable, Equatable {
    var id: UUID
    var name: String
    var flourG: Decimal
    var hydrationPct: Decimal
    var starterPct: Decimal
    var saltPct: Decimal
    var addIns: [AddIn]
    var loaves: Int
    var perLoafG: Decimal
    var lockedField: LockTarget

    init(
        id: UUID = UUID(),
        name: String,
        flourG: Decimal,
        hydrationPct: Decimal,
        starterPct: Decimal,
        saltPct: Decimal,
        addIns: [AddIn] = [],
        loaves: Int,
        perLoafG: Decimal,
        lockedField: LockTarget = .flour
    ) {
        self.id = id
        self.name = name
        self.flourG = flourG
        self.hydrationPct = hydrationPct
        self.starterPct = starterPct
        self.saltPct = saltPct
        self.addIns = addIns
        self.loaves = max(1, loaves)
        self.perLoafG = perLoafG
        self.lockedField = lockedField
    }
}

extension Formula {
    /// A sensible starting point used when nothing else is provided.
    static func makeDefault(
        loafWeight: Decimal = 900,
        loaves: Int = 2,
        hydration: Decimal = 75
    ) -> Formula {
        let total = loafWeight * Decimal(max(1, loaves))
        // flour = total / ratioSum, ratioSum = 1 + (hyd + starter + salt)/100
        let ratio = 1 + (hydration + 20 + 2) / 100
        let flour = total / ratio
        return Formula(
            name: "House Loaf",
            flourG: flour,
            hydrationPct: hydration,
            starterPct: 20,
            saltPct: 2,
            addIns: [],
            loaves: loaves,
            perLoafG: loafWeight,
            lockedField: .flour
        )
    }
}
