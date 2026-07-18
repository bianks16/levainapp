//
//  OnboardingPresenter.swift
//  Levain
//
//  Holds onboarding working state (default loaf, chosen preset) and
//  finalizes: persists defaults, seeds the bench formula, flips the
//  completion flag, advances to the main screen.
//

import SwiftUI
import Combine

@MainActor
final class OnboardingPresenter: ObservableObject {

    @Published var page: Int = 0
    @Published var loafWeight: Double = 900
    @Published var loaves: Int = 2
    @Published var selectedPresetID: String = "country"

    let pageCount = 3
    private var seeded = false

    var isLastPage: Bool { page >= pageCount - 1 }

    func seedDefaults(from settings: AppSettings) {
        guard !seeded else { return }
        loafWeight = settings.defaultLoafWeight
        loaves = settings.defaultLoaves
        seeded = true
    }

    func advance(settings: AppSettings, appState: AppState) {
        if isLastPage {
            finalize(settings: settings, appState: appState)
        } else {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.85)) {
                page += 1
            }
        }
    }

    func back() {
        guard page > 0 else { return }
        withAnimation(.spring(response: 0.5, dampingFraction: 0.85)) {
            page -= 1
        }
    }

    func skip(settings: AppSettings, appState: AppState) {
        finalize(settings: settings, appState: appState)
    }

    private func finalize(settings: AppSettings, appState: AppState) {
        settings.defaultLoafWeight = (loafWeight).rounded()
        settings.defaultLoaves = loaves

        let preset = Presets.preset(id: selectedPresetID)
        let formula = preset.makeFormula(
            defaultLoafWeight: Decimal(loafWeight.rounded()),
            loaves: loaves
        )
        appState.seed(formula)
        settings.hasCompletedOnboarding = true
        appState.phase = .main
    }
}
