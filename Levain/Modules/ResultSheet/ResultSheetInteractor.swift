//
//  ResultSheetInteractor.swift
//  Levain
//
//  Save action for the result sheet.
//

import Foundation

struct ResultSheetInteractor {
    @discardableResult
    func save(_ formula: Formula, to store: FormulaStore) -> Formula {
        store.saveCopy(of: formula)
    }
}
