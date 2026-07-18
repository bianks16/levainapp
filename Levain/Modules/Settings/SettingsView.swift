//
//  SettingsView.swift
//  Levain
//
//  Every control here has a real, persisted effect. The measurement unit
//  re-renders all weight readouts app-wide instantly; defaults seed new
//  formulas; the salt flag toggles the bench warning; data actions clear
//  the library or replay onboarding.
//

import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var settings: AppSettings
    @EnvironmentObject private var store: FormulaStore
    @EnvironmentObject private var appState: AppState
    @Environment(\.dismiss) private var dismiss
    @StateObject private var presenter = SettingsPresenter()

    @State private var showClearConfirm = false
    @State private var showResetConfirm = false
    @State private var clearedToast = false

    var body: some View {
        ZStack(alignment: .bottom) {
            Theme.bg.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: Layout.sectionSpacing) {
                    header
                    unitsCard
                    defaultsCard
                    bakingCard
                    dataCard
                    aboutCard
                    Color.clear.frame(height: 20)
                }
                .padding(.horizontal, Layout.screenPadding)
                .padding(.top, 12)
            }

            if clearedToast {
                toast("Library cleared")
                    .padding(.bottom, 24)
            }
        }
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
        .confirmationDialog("Clear all saved formulas?", isPresented: $showClearConfirm, titleVisibility: .visible) {
            Button("Clear \(store.formulas.count) formulas", role: .destructive) {
                presenter.clearFormulas(store: store)
                withAnimation { clearedToast = true }
                Task {
                    try? await Task.sleep(nanoseconds: 1_500_000_000)
                    withAnimation { clearedToast = false }
                }
            }
            Button("Cancel", role: .cancel) {}
        }
        .confirmationDialog("Replay onboarding now?", isPresented: $showResetConfirm, titleVisibility: .visible) {
            Button("Restart onboarding") {
                dismiss()
                presenter.resetOnboarding(settings: settings, appState: appState)
            }
            Button("Cancel", role: .cancel) {}
        }
    }

    // MARK: - Header

    private var header: some View {
        HStack {
            Text("Settings")
                .font(Typo.title())
                .foregroundColor(Theme.textHeading)
            Spacer()
            Button { dismiss() } label: {
                Image(systemName: "xmark.circle.fill")
                    .font(.system(size: 26))
                    .foregroundColor(Theme.cardBorder)
            }
        }
        .padding(.top, 6)
    }

    // MARK: - Units

    private var unitsCard: some View {
        LevainCard {
            VStack(alignment: .leading, spacing: 12) {
                CardHeader(title: "Measurement", systemImage: "ruler.fill")
                HStack(spacing: 8) {
                    ForEach(MeasurementUnit.allCases) { unit in
                        Button {
                            withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                                settings.unit = unit
                            }
                        } label: {
                            Text(unit.label)
                                .font(Typo.body())
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .foregroundColor(settings.unit == unit ? Theme.primaryButtonText : Theme.textSecondary)
                                .background(
                                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                                        .fill(settings.unit == unit ? AnyShapeStyle(Theme.amberGradient) : AnyShapeStyle(Theme.bgDepth))
                                )
                        }
                        .buttonStyle(PressableButtonStyle(scale: 0.97))
                    }
                }
                Text("Weights internally stay exact — units only change the display.")
                    .font(Typo.caption())
                    .foregroundColor(Theme.textDisabled)
            }
        }
    }

    // MARK: - Defaults

    private var defaultsCard: some View {
        LevainCard {
            VStack(alignment: .leading, spacing: 14) {
                CardHeader(title: "Default Loaf", systemImage: "square.stack.3d.up.fill")

                stepperRow(
                    title: "Loaf weight",
                    value: "\(Int(settings.defaultLoafWeight)) g",
                    canDecrement: settings.defaultLoafWeight > 300,
                    canIncrement: settings.defaultLoafWeight < 1500,
                    onDecrement: { settings.defaultLoafWeight = max(300, settings.defaultLoafWeight - 25) },
                    onIncrement: { settings.defaultLoafWeight = min(1500, settings.defaultLoafWeight + 25) }
                )

                Rectangle().fill(Theme.divider).frame(height: 1)

                stepperRow(
                    title: "Number of loaves",
                    value: "\(settings.defaultLoaves)",
                    canDecrement: settings.defaultLoaves > 1,
                    canIncrement: settings.defaultLoaves < 12,
                    onDecrement: { settings.defaultLoaves = max(1, settings.defaultLoaves - 1) },
                    onIncrement: { settings.defaultLoaves = min(12, settings.defaultLoaves + 1) }
                )

                Text("Used as the starting point for new formulas.")
                    .font(Typo.caption())
                    .foregroundColor(Theme.textDisabled)
            }
        }
    }

    private func stepperRow(title: String, value: String, canDecrement: Bool, canIncrement: Bool, onDecrement: @escaping () -> Void, onIncrement: @escaping () -> Void) -> some View {
        HStack {
            Text(title).font(Typo.body()).foregroundColor(Theme.textBody)
            Spacer()
            HStack(spacing: 0) {
                stepButton("minus", enabled: canDecrement, action: onDecrement)
                Text(value)
                    .font(Typo.numberSmall())
                    .foregroundColor(Theme.textHeading)
                    .frame(minWidth: 66)
                stepButton("plus", enabled: canIncrement, action: onIncrement)
            }
            .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(Theme.bgDepth))
        }
    }

    @ViewBuilder
    private func stepButton(_ symbol: String, enabled: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 13, weight: .bold))
                .foregroundColor(enabled ? Theme.rye : Theme.textDisabled)
                .frame(width: 40, height: 38)
        }
        .buttonStyle(PressableButtonStyle(scale: 0.9))
        .disabled(!enabled)
    }

    // MARK: - Baking

    private var bakingCard: some View {
        LevainCard {
            VStack(alignment: .leading, spacing: 10) {
                CardHeader(title: "Baking", systemImage: "flame.fill")
                Toggle(isOn: $settings.saltCheckEnabled) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Salt window warnings")
                            .font(Typo.body())
                            .foregroundColor(Theme.textBody)
                        Text("Flag salt outside 1.8–2.5%.")
                            .font(Typo.caption())
                            .foregroundColor(Theme.textDisabled)
                    }
                }
                .tint(Theme.amber)
            }
        }
    }

    // MARK: - Data

    private var dataCard: some View {
        LevainCard {
            VStack(alignment: .leading, spacing: 12) {
                CardHeader(title: "Data", systemImage: "externaldrive.fill")

                Button {
                    showClearConfirm = true
                } label: {
                    dataRow(title: "Clear saved formulas", detail: "\(store.formulas.count) stored", symbol: "trash.fill", tint: Theme.outOfRange)
                }
                .buttonStyle(PressableButtonStyle(scale: 0.98))
                .disabled(store.formulas.isEmpty)
                .opacity(store.formulas.isEmpty ? 0.5 : 1)

                Rectangle().fill(Theme.divider).frame(height: 1)

                Button {
                    showResetConfirm = true
                } label: {
                    dataRow(title: "Replay onboarding", detail: "Restart the intro", symbol: "arrow.counterclockwise", tint: Theme.rye)
                }
                .buttonStyle(PressableButtonStyle(scale: 0.98))
            }
        }
    }

    private func dataRow(title: String, detail: String, symbol: String, tint: Color) -> some View {
        HStack(spacing: 12) {
            Image(systemName: symbol)
                .font(.system(size: 15, weight: .bold))
                .foregroundColor(tint)
                .frame(width: 24)
            VStack(alignment: .leading, spacing: 1) {
                Text(title).font(Typo.body()).foregroundColor(Theme.textHeading)
                Text(detail).font(Typo.caption()).foregroundColor(Theme.textDisabled)
            }
            Spacer()
            Image(systemName: "chevron.right")
                .font(.system(size: 13, weight: .bold))
                .foregroundColor(Theme.cardBorder)
        }
    }

    // MARK: - About

    private var aboutCard: some View {
        LevainCard {
            VStack(alignment: .center, spacing: 8) {
                ZStack {
                    Circle().fill(Theme.crustGradient).frame(width: 56, height: 56)
                    Image(systemName: "circle.grid.cross.fill")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(Theme.card)
                }
                Text("Levain").font(Typo.title()).foregroundColor(Theme.textHeading)
                Text("Flour is 100%. Everything else follows.")
                    .font(Typo.secondary())
                    .foregroundColor(Theme.textSecondary)
                Text(presenter.versionString)
                    .font(Typo.caption())
                    .foregroundColor(Theme.textDisabled)
            }
            .frame(maxWidth: .infinity)
        }
    }

    private func toast(_ text: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: "checkmark.circle.fill")
            Text(text).font(Typo.body())
        }
        .foregroundColor(Theme.card)
        .padding(.horizontal, 18).padding(.vertical, 12)
        .background(Capsule().fill(Theme.ok))
        .shadow(color: Theme.softShadow, radius: 8, y: 4)
        .transition(.move(edge: .bottom).combined(with: .opacity))
    }
}
