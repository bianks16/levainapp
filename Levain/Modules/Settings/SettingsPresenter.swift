//
//  SettingsPresenter.swift
//  Levain
//
//  Executes the destructive settings actions.
//

import SwiftUI
import Combine

@MainActor
final class SettingsPresenter: ObservableObject {

    func resetOnboarding(settings: AppSettings, appState: AppState) {
        settings.hasCompletedOnboarding = false
        appState.phase = .onboarding
    }

    func clearFormulas(store: FormulaStore) {
        store.removeAll()
    }

    var versionString: String {
        let v = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
        let b = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
        return "Version \(v) (\(b))"
    }
}
