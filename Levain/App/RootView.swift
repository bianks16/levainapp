//
//  RootView.swift
//  Levain
//
//  The top-level flow switch: Splash → Onboarding (first launch only)
//  → Formula Bench. Transitions are designed hand-offs, not hard cuts.
//

import SwiftUI

struct RootView: View {
    @EnvironmentObject private var appState: AppState

    var body: some View {
        ZStack {
            Theme.bg.ignoresSafeArea()

            switch appState.phase {
            case .splash:
                SplashView()
                    .transition(.opacity)
            case .onboarding:
                OnboardingView()
                    .transition(.asymmetric(
                        insertion: .move(edge: .trailing).combined(with: .opacity),
                        removal: .opacity
                    ))
            case .main:
                FormulaBenchView()
                    .transition(.asymmetric(
                        insertion: .scale(scale: 1.04).combined(with: .opacity),
                        removal: .opacity
                    ))
            }
        }
        .animation(.spring(response: 0.5, dampingFraction: 0.85), value: phaseKey)
    }

    /// A hashable discriminator so `.animation` fires on phase change.
    private var phaseKey: Int {
        switch appState.phase {
        case .splash: return 0
        case .onboarding: return 1
        case .main: return 2
        }
    }
}
