//
//  MyFormulasPresenter.swift
//  Levain
//
//  Row formatting + intents for the saved-formula library.
//

import Foundation

struct MyFormulasPresenter {
    func subtitle(for formula: Formula) -> String {
        let hydration = PercentFormatter.string(formula.hydrationPct)
        let loafWord = formula.loaves == 1 ? "loaf" : "loaves"
        return "\(hydration) hydration · \(formula.loaves) \(loafWord)"
    }

    func lockLabel(for formula: Formula) -> String {
        "Locked: \(formula.lockedField.title)"
    }
}
