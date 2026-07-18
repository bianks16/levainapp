//
//  AppState.swift
//  Levain
//
//  App-wide flow state + the formula currently loaded on the bench.
//  Injected as an EnvironmentObject so any module can advance the flow
//  or hand a formula to the bench.
//

import Foundation
import Combine

enum AppPhase {
    case splash
    case onboarding
    case main
}

final class AppState: ObservableObject {
    @Published var phase: AppPhase = .splash

    /// The formula the Formula Bench is editing right now.
    @Published var activeFormula: Formula = Formula.makeDefault()

    /// Bumped whenever a formula is loaded from the library, so the bench
    /// presenter knows to reset its editing copy.
    @Published private(set) var loadToken: Int = 0

    /// Load a formula into the bench and jump to the main screen.
    func load(_ formula: Formula) {
        activeFormula = formula
        loadToken += 1
        phase = .main
    }

    /// Seed the bench's starting formula (used at the end of onboarding).
    func seed(_ formula: Formula) {
        activeFormula = formula
        loadToken += 1
    }
}
