//
//  IngredientTable.swift
//  Levain
//
//  The live ingredient mini-table (flour / water / starter / salt /
//  add-ins / TOTAL). Rebuilds every frame as sliders move.
//

import SwiftUI

struct IngredientTable: View {
    let formula: Formula
    let breakdown: GramBreakdown
    @EnvironmentObject private var settings: AppSettings

    var body: some View {
        LevainCard {
            VStack(spacing: 0) {
                CardHeader(title: "Ingredients", systemImage: "list.bullet.rectangle.fill")
                    .padding(.bottom, 8)

                headerRow

                row(color: Theme.amber, name: "Flour", pct: 100, grams: breakdown.flourG)
                divider
                row(color: Theme.water, name: "Water", pct: formula.hydrationPct, grams: breakdown.waterG)
                divider
                row(color: Theme.rye, name: "Starter", pct: formula.starterPct, grams: breakdown.starterG)
                divider
                row(color: Theme.salt, name: "Salt", pct: formula.saltPct, grams: breakdown.saltG)

                ForEach(Array(formula.addIns.enumerated()), id: \.element.id) { index, addIn in
                    divider
                    row(
                        color: Theme.ryeHighlight,
                        name: addIn.name,
                        pct: addIn.pct,
                        grams: index < breakdown.addInG.count ? breakdown.addInG[index] : 0
                    )
                }

                Rectangle().fill(Theme.textHeading.opacity(0.15))
                    .frame(height: 1.5)
                    .padding(.vertical, 8)

                totalRow
                perLoafRow
            }
        }
    }

    private var headerRow: some View {
        HStack {
            Text("INGREDIENT")
            Spacer()
            Text("BAKER'S %")
                .frame(width: 78, alignment: .trailing)
            Text("WEIGHT")
                .frame(width: 78, alignment: .trailing)
        }
        .font(.system(size: 9, weight: .heavy, design: .rounded))
        .tracking(0.6)
        .foregroundColor(Theme.textDisabled)
        .padding(.bottom, 6)
    }

    private func row(color: Color, name: String, pct: Decimal, grams: Decimal) -> some View {
        HStack {
            HStack(spacing: 8) {
                Circle().fill(color).frame(width: 9, height: 9)
                Text(name)
                    .font(Typo.body())
                    .foregroundColor(Theme.textBody)
                    .lineLimit(1)
            }
            Spacer()
            Text(PercentFormatter.string(pct))
                .font(Typo.numberSmall())
                .foregroundColor(Theme.textSecondary)
                .frame(width: 78, alignment: .trailing)
            Text(settings.weightString(grams))
                .font(Typo.numberSmall())
                .foregroundColor(Theme.textHeading)
                .frame(width: 78, alignment: .trailing)
        }
        .padding(.vertical, 7)
    }

    private var totalRow: some View {
        HStack {
            Text("TOTAL DOUGH")
                .font(Typo.headline())
                .foregroundColor(Theme.textHeading)
            Spacer()
            Text(PercentFormatter.string(BakersMath.ratioSum(formula) * 100))
                .font(Typo.numberSmall())
                .foregroundColor(Theme.textSecondary)
                .frame(width: 78, alignment: .trailing)
            Text(settings.weightString(breakdown.totalDoughG))
                .font(Typo.number(17))
                .foregroundColor(Theme.amberActive)
                .frame(width: 78, alignment: .trailing)
        }
        .padding(.vertical, 4)
    }

    private var perLoafRow: some View {
        HStack {
            Text("\(formula.loaves) × loaf")
                .font(Typo.secondary())
                .foregroundColor(Theme.textSecondary)
            Spacer()
            Text(settings.weightString(breakdown.perLoafG) + " each")
                .font(Typo.secondary())
                .foregroundColor(Theme.textSecondary)
        }
        .padding(.top, 4)
    }

    private var divider: some View {
        Rectangle().fill(Theme.divider).frame(height: 1)
    }
}
