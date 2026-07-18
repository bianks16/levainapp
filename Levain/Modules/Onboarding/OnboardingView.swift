//
//  OnboardingView.swift
//  Levain
//
//  Three-page onboarding with a paged TabView, custom dot indicator,
//  and always-visible Skip + Next controls.
//

import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject private var settings: AppSettings
    @EnvironmentObject private var appState: AppState
    @StateObject private var presenter = OnboardingPresenter()

    var body: some View {
        ZStack {
            Theme.backgroundGradient.ignoresSafeArea()

            VStack(spacing: 0) {
                // Top bar: back + skip
                HStack {
                    if presenter.page > 0 {
                        Button {
                            presenter.back()
                        } label: {
                            Image(systemName: "chevron.left")
                                .font(.system(size: 16, weight: .bold))
                                .foregroundColor(Theme.textSecondary)
                                .frame(width: 40, height: 40)
                        }
                        .buttonStyle(PressableButtonStyle())
                    }
                    Spacer()
                    Button("Skip") {
                        presenter.skip(settings: settings, appState: appState)
                    }
                    .font(Typo.body())
                    .foregroundColor(Theme.textSecondary)
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
                .frame(height: 44)

                // Pages
                TabView(selection: $presenter.page) {
                    OnboardingBakersMathPage()
                        .tag(0)
                    OnboardingDefaultLoafPage(
                        loafWeight: $presenter.loafWeight,
                        loaves: $presenter.loaves
                    )
                    .tag(1)
                    OnboardingPresetPage(selectedID: $presenter.selectedPresetID)
                        .tag(2)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .animation(.spring(response: 0.5, dampingFraction: 0.85), value: presenter.page)

                // Dots
                HStack(spacing: 8) {
                    ForEach(0..<presenter.pageCount, id: \.self) { i in
                        Capsule()
                            .fill(i == presenter.page ? Theme.amber : Theme.cardBorder)
                            .frame(width: i == presenter.page ? 22 : 8, height: 8)
                            .animation(.spring(response: 0.4, dampingFraction: 0.7), value: presenter.page)
                    }
                }
                .padding(.vertical, 16)

                // Primary action
                LevainButton(
                    title: presenter.isLastPage ? "Start Baking" : "Next",
                    systemImage: presenter.isLastPage ? "flame.fill" : "arrow.right",
                    kind: .primary
                ) {
                    presenter.advance(settings: settings, appState: appState)
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 24)
            }
        }
        .onAppear { presenter.seedDefaults(from: settings) }
    }
}
