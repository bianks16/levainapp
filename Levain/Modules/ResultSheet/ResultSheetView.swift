//
//  ResultSheetView.swift
//  Levain
//
//  The slide-up result sheet with medium/large detents: full grams +
//  baker's-% breakdown, a g↔oz toggle, the mix split, a rough timeline,
//  and Copy / Share / Save actions.
//

import SwiftUI
import UIKit

struct ResultSheetView: View {
    @EnvironmentObject private var settings: AppSettings
    @EnvironmentObject private var store: FormulaStore
    @Environment(\.dismiss) private var dismiss
    @StateObject private var presenter: ResultSheetPresenter

    @State private var showCopied = false

    init(formula: Formula) {
        _presenter = StateObject(wrappedValue: ResultSheetPresenter(formula: formula))
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            Theme.bg.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: Layout.sectionSpacing) {
                    handleHeader
                    breakdownCard
                    mixCard
                    timelineCard
                    actions
                    Color.clear.frame(height: 20)
                }
                .padding(.horizontal, Layout.screenPadding)
                .padding(.top, 12)
            }

            if showCopied || presenter.didSave {
                toast(presenter.didSave ? "Saved to My Formulas" : "Copied to clipboard")
                    .padding(.bottom, 24)
            }
        }
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.hidden)
        .onAppear { presenter.seedUnit(settings.unit) }
    }

    // MARK: - Header

    private var handleHeader: some View {
        VStack(spacing: 12) {
            Capsule().fill(Theme.cardBorder).frame(width: 40, height: 5)

            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(presenter.formula.name)
                        .font(Typo.title())
                        .foregroundColor(Theme.textHeading)
                    Text("\(presenter.weight(presenter.breakdown.totalDoughG)) total · \(presenter.formula.loaves) loaves")
                        .font(Typo.secondary())
                        .foregroundColor(Theme.textSecondary)
                }
                Spacer()
                unitToggle
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 26))
                        .foregroundColor(Theme.cardBorder)
                }
            }
        }
    }

    private var unitToggle: some View {
        Button {
            presenter.toggleUnit()
        } label: {
            HStack(spacing: 4) {
                Text("g").fontWeight(presenter.unit == .grams ? .heavy : .regular)
                    .foregroundColor(presenter.unit == .grams ? Theme.primaryButtonText : Theme.textSecondary)
                    .padding(.horizontal, 10).padding(.vertical, 6)
                    .background(presenter.unit == .grams ? AnyView(Capsule().fill(Theme.amber)) : AnyView(Color.clear))
                Text("oz").fontWeight(presenter.unit == .ounces ? .heavy : .regular)
                    .foregroundColor(presenter.unit == .ounces ? Theme.primaryButtonText : Theme.textSecondary)
                    .padding(.horizontal, 10).padding(.vertical, 6)
                    .background(presenter.unit == .ounces ? AnyView(Capsule().fill(Theme.amber)) : AnyView(Color.clear))
            }
            .font(Typo.secondary())
            .padding(3)
            .background(Capsule().fill(Theme.bgDepth))
        }
        .buttonStyle(PressableButtonStyle(scale: 0.95))
    }

    // MARK: - Breakdown

    private var breakdownCard: some View {
        LevainCard {
            VStack(spacing: 0) {
                CardHeader(title: "Full Breakdown", systemImage: "scalemass.fill")
                    .padding(.bottom, 10)

                HStack {
                    Text("INGREDIENT")
                    Spacer()
                    Text("%").frame(width: 70, alignment: .trailing)
                    Text("WEIGHT").frame(width: 84, alignment: .trailing)
                }
                .font(.system(size: 9, weight: .heavy, design: .rounded))
                .foregroundColor(Theme.textDisabled)
                .padding(.bottom, 4)

                ForEach(presenter.rows) { row in
                    HStack {
                        HStack(spacing: 8) {
                            Circle().fill(row.color).frame(width: 9, height: 9)
                            Text(row.name).font(Typo.body()).foregroundColor(Theme.textBody)
                        }
                        Spacer()
                        Text(PercentFormatter.string(row.pct))
                            .font(Typo.numberSmall()).foregroundColor(Theme.textSecondary)
                            .frame(width: 70, alignment: .trailing)
                        Text(presenter.weight(row.grams))
                            .font(Typo.numberSmall()).foregroundColor(Theme.textHeading)
                            .frame(width: 84, alignment: .trailing)
                    }
                    .padding(.vertical, 7)
                    Rectangle().fill(Theme.divider).frame(height: 1)
                }

                HStack {
                    Text("TOTAL DOUGH").font(Typo.headline()).foregroundColor(Theme.textHeading)
                    Spacer()
                    Text(PercentFormatter.string(BakersMath.ratioSum(presenter.formula) * 100))
                        .font(Typo.numberSmall()).foregroundColor(Theme.textSecondary)
                        .frame(width: 70, alignment: .trailing)
                    Text(presenter.weight(presenter.breakdown.totalDoughG))
                        .font(Typo.number(17)).foregroundColor(Theme.amberActive)
                        .frame(width: 84, alignment: .trailing)
                }
                .padding(.top, 10)
            }
        }
    }

    // MARK: - Mix

    private var mixCard: some View {
        LevainCard {
            VStack(alignment: .leading, spacing: 12) {
                CardHeader(title: "Build the Mix", systemImage: "drop.fill", accent: Theme.water)
                mixRow("Refresh levain (night before)", presenter.mix.starterToRefreshG, Theme.rye, "moon.stars.fill")
                mixRow("Water for autolyse", presenter.mix.autolyseWaterG, Theme.water, "hourglass")
                mixRow("Water reserved for mixing", presenter.mix.mixingWaterG, Theme.water, "drop.triangle.fill")
                mixRow("Salt (add with reserve water)", presenter.mix.saltG, Theme.salt, "sparkles")
            }
        }
    }

    private func mixRow(_ title: String, _ grams: Decimal, _ color: Color, _ symbol: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: symbol)
                .font(.system(size: 13, weight: .bold))
                .foregroundColor(color)
                .frame(width: 22)
            Text(title).font(Typo.body()).foregroundColor(Theme.textBody)
            Spacer()
            Text(presenter.weight(grams))
                .font(Typo.numberSmall()).foregroundColor(Theme.textHeading)
        }
    }

    // MARK: - Timeline

    private var timelineCard: some View {
        LevainCard {
            VStack(alignment: .leading, spacing: 0) {
                CardHeader(title: "Rough Timeline", systemImage: "clock.fill", accent: Theme.rye)
                    .padding(.bottom, 6)
                Text("A rhythm, not a timer — bake by feel and temperature.")
                    .font(Typo.caption())
                    .foregroundColor(Theme.textDisabled)
                    .padding(.bottom, 10)

                ForEach(Array(presenter.timeline.enumerated()), id: \.element.id) { index, hint in
                    HStack(alignment: .top, spacing: 12) {
                        VStack(spacing: 0) {
                            ZStack {
                                Circle().fill(Theme.amber.opacity(0.16)).frame(width: 30, height: 30)
                                Image(systemName: hint.symbol)
                                    .font(.system(size: 12, weight: .bold))
                                    .foregroundColor(Theme.amberActive)
                            }
                            if index < presenter.timeline.count - 1 {
                                Rectangle().fill(Theme.cardBorder).frame(width: 2, height: 22)
                            }
                        }
                        VStack(alignment: .leading, spacing: 2) {
                            Text(hint.step).font(Typo.body()).foregroundColor(Theme.textHeading)
                            Text(hint.note).font(Typo.secondary()).foregroundColor(Theme.textSecondary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .padding(.bottom, 10)
                        Spacer(minLength: 0)
                    }
                }
            }
        }
    }

    // MARK: - Actions

    private var actions: some View {
        VStack(spacing: 10) {
            HStack(spacing: 10) {
                Button(action: copy) {
                    actionLabel("Copy", "doc.on.doc.fill", Theme.rye)
                }
                .buttonStyle(PressableButtonStyle())

                ShareLink(item: presenter.plainText()) {
                    actionLabel("Share", "square.and.arrow.up.fill", Theme.rye)
                }
                .buttonStyle(PressableButtonStyle())
            }

            LevainButton(
                title: presenter.didSave ? "Saved" : "Save Formula",
                systemImage: presenter.didSave ? "checkmark.circle.fill" : "bookmark.fill",
                kind: .primary
            ) {
                presenter.save(to: store)
            }
        }
    }

    private func actionLabel(_ title: String, _ symbol: String, _ color: Color) -> some View {
        HStack(spacing: 8) {
            Image(systemName: symbol).font(.system(size: 15, weight: .bold))
            Text(title).font(Typo.headline())
        }
        .foregroundColor(color)
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .background(RoundedRectangle(cornerRadius: Layout.controlRadius, style: .continuous).fill(Theme.card))
        .overlay(RoundedRectangle(cornerRadius: Layout.controlRadius, style: .continuous).stroke(Theme.cardBorder, lineWidth: 1))
    }

    private func copy() {
        UIPasteboard.general.string = presenter.plainText()
        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) { showCopied = true }
        Task {
            try? await Task.sleep(nanoseconds: 1_600_000_000)
            withAnimation { showCopied = false }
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
