//
//  FormulaBenchPresenter.swift
//  Levain
//
//  Owns the editing formula (the Decimal source of truth), applies edit
//  intents through the interactor, exposes the derived view-state, and
//  drives which sheet is presented. All slider edits funnel through
//  `handle(_:)` so the two linked sliders can never oscillate.
//

import SwiftUI
import Combine

@MainActor
final class FormulaBenchPresenter: ObservableObject {

    @Published var formula: Formula
    @Published var activeSheet: AppSheet?
    @Published var isEditingSlider: Bool = false
    @Published var saltCheckEnabled: Bool = true

    private let interactor = FormulaBenchInteractor()

    init() {
        self.formula = Formula.makeDefault()
    }

    // MARK: - Editing

    func handle(_ intent: EditIntent) {
        formula = interactor.apply(intent, to: formula)
    }

    func setEditing(_ editing: Bool) {
        isEditingSlider = editing
    }

    /// Reload the bench with a formula loaded elsewhere (library / onboarding).
    func reload(from formula: Formula) {
        self.formula = formula
    }

    // MARK: - Derived state

    var state: BenchViewState {
        BenchViewState(
            breakdown: interactor.breakdown(formula),
            flags: interactor.flags(formula, saltCheckEnabled: saltCheckEnabled),
            isLinked: formula.lockedField != .flour,
            perLoafEditable: formula.lockedField == .loaves
        )
    }

    // MARK: - Sheets

    func present(_ sheet: AppSheet) {
        activeSheet = sheet
    }

    func dismissSheet() {
        activeSheet = nil
    }
}
