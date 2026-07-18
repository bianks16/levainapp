//
//  FormulaBenchView.swift
//  Levain
//
//  The single main screen. Title + lock, the linked flour↔hydration
//  sliders, starter/salt, add-ins, loaves, live flags and ingredient
//  table, and the "Show Breakdown" action. Everything is wired to the
//  presenter — every control produces a real, visible change.
//

import SwiftUI

struct FormulaBenchView: View {
    @EnvironmentObject private var appState: AppState
    @EnvironmentObject private var settings: AppSettings
    @EnvironmentObject private var store: FormulaStore
    @StateObject private var presenter = FormulaBenchPresenter()

    @FocusState private var nameFocused: Bool

    var body: some View {
        let state = presenter.state
        let formula = presenter.formula

        ZStack {
            Theme.backgroundGradient.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: Layout.sectionSpacing) {
                    header
                    lockCard(formula: formula)

                    LinkedSliderGroup(
                        flourValue: formula.flourG,
                        flourRange: SliderConfig.flour,
                        flourStep: SliderConfig.flourStep,
                        flourReadout: settings.weightString(state.breakdown.flourG),
                        hydrationValue: formula.hydrationPct,
                        hydrationRange: SliderConfig.hydration,
                        hydrationStep: SliderConfig.hydrationStep,
                        hydrationReadout: PercentFormatter.string(formula.hydrationPct),
                        waterReadout: settings.weightString(state.breakdown.waterG),
                        isLinked: state.isLinked,
                        onFlour: { presenter.handle(.flourGrams($0)) },
                        onHydration: { presenter.handle(.hydrationPct($0)) },
                        onEditing: { presenter.setEditing($0) }
                    )

                    starterSaltCard(formula: formula, breakdown: state.breakdown)
                    addInsCard(formula: formula, breakdown: state.breakdown)

                    LoavesStepper(
                        loaves: formula.loaves,
                        range: SliderConfig.loaves,
                        perLoafReadout: settings.weightString(state.breakdown.perLoafG),
                        perLoafEditable: state.perLoafEditable,
                        perLoafValue: formula.perLoafG,
                        perLoafRange: SliderConfig.perLoaf,
                        perLoafStep: SliderConfig.perLoafStep,
                        onLoaves: { presenter.handle(.loaves($0)) },
                        onPerLoaf: { presenter.handle(.perLoafG($0)) },
                        onEditing: { presenter.setEditing($0) }
                    )

                    if !state.flags.isEmpty {
                        VStack(spacing: 8) {
                            ForEach(state.flags) { StatusBadge(flag: $0) }
                        }
                    }

                    IngredientTable(formula: formula, breakdown: state.breakdown)

                    LevainButton(title: "Show Breakdown", systemImage: "doc.text.magnifyingglass", kind: .primary) {
                        presenter.present(.result)
                    }
                    .padding(.top, 4)
                }
                .padding(.horizontal, Layout.screenPadding)
                .padding(.top, 6)
                .padding(.bottom, 48)
            }
        }
        .onAppear {
            presenter.reload(from: appState.activeFormula)
            presenter.saltCheckEnabled = settings.saltCheckEnabled
        }
        .onChange(of: appState.loadToken) { _ in
            presenter.reload(from: appState.activeFormula)
        }
        .onChange(of: settings.saltCheckEnabled) { newValue in
            presenter.saltCheckEnabled = newValue
        }
        .sheet(item: $presenter.activeSheet) { sheet in
            FormulaBenchRouter.destination(for: sheet, formula: presenter.formula)
                .environmentObject(settings)
                .environmentObject(store)
                .environmentObject(appState)
        }
    }

    // MARK: - Header

    private var header: some View {
        HStack(alignment: .center, spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text("FORMULA")
                    .font(.system(size: 10, weight: .heavy, design: .rounded))
                    .tracking(1.4)
                    .foregroundColor(Theme.textDisabled)
                TextField("Formula name", text: Binding(
                    get: { presenter.formula.name },
                    set: { presenter.handle(.name($0)) }
                ))
                .font(Typo.title())
                .foregroundColor(Theme.textHeading)
                .focused($nameFocused)
                .submitLabel(.done)
            }
            Spacer(minLength: 0)
            iconButton("tray.full.fill") { presenter.present(.myFormulas) }
            iconButton("gearshape.fill") { presenter.present(.settings) }
        }
        .padding(.horizontal, 4)
    }

    private func iconButton(_ symbol: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(Theme.rye)
                .frame(width: 42, height: 42)
                .background(Circle().fill(Theme.card))
                .overlay(Circle().stroke(Theme.cardBorder, lineWidth: 1))
        }
        .buttonStyle(PressableButtonStyle(scale: 0.9))
    }

    // MARK: - Lock

    private func lockCard(formula: Formula) -> some View {
        LevainCard(padding: 12) {
            VStack(alignment: .leading, spacing: 10) {
                LockSegment(selection: formula.lockedField) { target in
                    presenter.handle(.lock(target))
                }
                HStack(spacing: 6) {
                    Image(systemName: "lock.fill")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundColor(Theme.lock)
                    Text(lockHint(formula.lockedField))
                        .font(Typo.caption())
                        .foregroundColor(Theme.textSecondary)
                }
            }
        }
    }

    private func lockHint(_ lock: LockTarget) -> String {
        switch lock {
        case .flour:
            return "Flour fixed — percentages give grams directly."
        case .totalDough:
            return "Total dough pinned — sliders re-solve flour to hold it."
        case .loaves:
            return "Loaves pinned — the whole formula scales to fit."
        }
    }

    // MARK: - Starter & Salt

    private func starterSaltCard(formula: Formula, breakdown: GramBreakdown) -> some View {
        LevainCard {
            VStack(alignment: .leading, spacing: 16) {
                CardHeader(title: "Starter & Salt", systemImage: "leaf.fill")

                labeledSlider(
                    title: "Starter",
                    tint: Theme.rye,
                    value: formula.starterPct,
                    range: SliderConfig.starter,
                    step: SliderConfig.starterStep,
                    grams: breakdown.starterG
                ) { presenter.handle(.starterPct($0)) }

                Rectangle().fill(Theme.divider).frame(height: 1)

                labeledSlider(
                    title: "Salt",
                    tint: Theme.salt,
                    value: formula.saltPct,
                    range: SliderConfig.salt,
                    step: SliderConfig.saltStep,
                    grams: breakdown.saltG
                ) { presenter.handle(.saltPct($0)) }
            }
        }
    }

    private func labeledSlider(
        title: String,
        tint: Color,
        value: Decimal,
        range: ClosedRange<Decimal>,
        step: Decimal,
        grams: Decimal,
        onChange: @escaping (Decimal) -> Void
    ) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline) {
                HStack(spacing: 6) {
                    Circle().fill(tint).frame(width: 9, height: 9)
                    Text(title).font(Typo.body()).foregroundColor(Theme.textBody)
                }
                Spacer()
                Text(PercentFormatter.string(value))
                    .font(Typo.number(17))
                    .foregroundColor(Theme.textHeading)
                Text(settings.weightString(grams))
                    .font(Typo.secondary())
                    .foregroundColor(Theme.textSecondary)
                    .frame(width: 64, alignment: .trailing)
            }
            LevainSlider(
                value: value,
                range: range,
                step: step,
                fill: LinearGradient(colors: [tint.opacity(0.8), tint], startPoint: .leading, endPoint: .trailing),
                onChange: onChange,
                onEditing: { presenter.setEditing($0) }
            )
        }
    }

    // MARK: - Add-ins

    private func addInsCard(formula: Formula, breakdown: GramBreakdown) -> some View {
        LevainCard {
            VStack(alignment: .leading, spacing: 12) {
                CardHeader(title: "Add-ins", systemImage: "circle.hexagongrid.fill")

                if !formula.addIns.isEmpty {
                    FlowLayout(spacing: 8, lineSpacing: 8) {
                        ForEach(Array(formula.addIns.enumerated()), id: \.element.id) { index, addIn in
                            AddInChip(
                                name: addIn.name,
                                percentText: PercentFormatter.string(addIn.pct),
                                gramsText: settings.weightString(index < breakdown.addInG.count ? breakdown.addInG[index] : 0),
                                onDecrement: {
                                    presenter.handle(.addInPct(index: index, addIn.pct - SliderConfig.addInStep))
                                },
                                onIncrement: {
                                    presenter.handle(.addInPct(index: index, addIn.pct + SliderConfig.addInStep))
                                },
                                onRemove: {
                                    presenter.handle(.removeAddIn(index: index))
                                }
                            )
                        }
                    }
                } else {
                    Text("No add-ins yet. Tap to fold something in.")
                        .font(Typo.secondary())
                        .foregroundColor(Theme.textDisabled)
                }

                FlowLayout(spacing: 8, lineSpacing: 8) {
                    ForEach(availableAddIns(formula: formula)) { option in
                        AddInAddButton(title: option.name, symbol: option.symbol) {
                            presenter.handle(.addAddIn(name: option.name, pct: option.defaultPct))
                        }
                    }
                }
            }
        }
    }

    private func availableAddIns(formula: Formula) -> [AddInOption] {
        AddInCatalog.options.filter { option in
            !formula.addIns.contains { $0.name == option.name }
        }
    }
}
