//
//  FormulaBenchInteractor.swift
//  Levain
//
//  Thin orchestration over the pure BakersMath engine. Keeps the
//  presenter free of arithmetic.
//

import Foundation

struct FormulaBenchInteractor {
    /// Apply one edit intent and return a fully-derived formula.
    func apply(_ intent: EditIntent, to formula: Formula) -> Formula {
        BakersMath.apply(intent, to: formula)
    }

    func breakdown(_ formula: Formula) -> GramBreakdown {
        BakersMath.breakdown(formula)
    }

    func flags(_ formula: Formula, saltCheckEnabled: Bool) -> [FormulaFlag] {
        BakersFlags.flags(for: formula, saltCheckEnabled: saltCheckEnabled)
    }
}
