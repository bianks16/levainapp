//
//  ResultSheetPresenter.swift
//  Levain
//
//  Formats the computed formula, mix split and timeline for the result
//  sheet. Owns a local unit toggle (seeded from settings) and builds the
//  copy/share text.
//

import SwiftUI
import Combine

@MainActor
final class ResultSheetPresenter: ObservableObject {

    let formula: Formula
    let breakdown: GramBreakdown
    let mix: MixSplit
    let timeline: [TimelineHint]

    @Published var unit: MeasurementUnit = .grams
    @Published var didSave: Bool = false

    private let interactor = ResultSheetInteractor()
    private var unitSeeded = false

    init(formula: Formula) {
        self.formula = formula
        let b = BakersMath.breakdown(formula)
        self.breakdown = b
        self.mix = MixBreakdown.split(b, formula)
        self.timeline = MixBreakdown.timeline(for: formula)
    }

    func seedUnit(_ unit: MeasurementUnit) {
        guard !unitSeeded else { return }
        self.unit = unit
        unitSeeded = true
    }

    func toggleUnit() {
        withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
            unit = (unit == .grams) ? .ounces : .grams
        }
    }

    func weight(_ grams: Decimal) -> String {
        WeightFormatter(unit: unit).string(grams)
    }

    func save(to store: FormulaStore) {
        interactor.save(formula, to: store)
        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) { didSave = true }
    }

    // MARK: - Rows

    struct Row: Identifiable {
        let id = UUID()
        let name: String
        let pct: Decimal
        let grams: Decimal
        let color: Color
    }

    var rows: [Row] {
        var out: [Row] = [
            Row(name: "Flour", pct: 100, grams: breakdown.flourG, color: Theme.amber),
            Row(name: "Water", pct: formula.hydrationPct, grams: breakdown.waterG, color: Theme.water),
            Row(name: "Starter", pct: formula.starterPct, grams: breakdown.starterG, color: Theme.rye),
            Row(name: "Salt", pct: formula.saltPct, grams: breakdown.saltG, color: Theme.salt)
        ]
        for (i, addIn) in formula.addIns.enumerated() {
            let g = i < breakdown.addInG.count ? breakdown.addInG[i] : 0
            out.append(Row(name: addIn.name, pct: addIn.pct, grams: g, color: Theme.ryeHighlight))
        }
        return out
    }

    // MARK: - Share / copy text

    func plainText() -> String {
        let f = WeightFormatter(unit: unit)
        var lines: [String] = []
        lines.append("🍞 \(formula.name) — Levain")
        lines.append("Total dough: \(f.string(breakdown.totalDoughG))  ·  \(formula.loaves) × \(f.string(breakdown.perLoafG))")
        lines.append("")
        lines.append("INGREDIENTS")
        for row in rows {
            lines.append("• \(row.name): \(PercentFormatter.string(row.pct))  —  \(f.string(row.grams))")
        }
        lines.append("• TOTAL: \(PercentFormatter.string(BakersMath.ratioSum(formula) * 100))  —  \(f.string(breakdown.totalDoughG))")
        lines.append("")
        lines.append("MIX")
        lines.append("• Refresh levain: \(f.string(mix.starterToRefreshG))")
        lines.append("• Autolyse water: \(f.string(mix.autolyseWaterG))")
        lines.append("• Mixing water (reserve): \(f.string(mix.mixingWaterG))")
        lines.append("• Salt: \(f.string(mix.saltG))")
        return lines.joined(separator: "\n")
    }
}
