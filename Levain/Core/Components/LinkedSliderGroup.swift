//
//  LinkedSliderGroup.swift
//  Levain
//
//  The signature control: two linked sliders (flour grams ↔ hydration %)
//  in one group. Under a Total/Loaves lock they "dance" together to hold
//  the pinned weight. Pure presentation — it only forwards edits.
//

import SwiftUI

struct LinkedSliderGroup: View {
    let flourValue: Decimal
    let flourRange: ClosedRange<Decimal>
    let flourStep: Decimal
    let flourReadout: String

    let hydrationValue: Decimal
    let hydrationRange: ClosedRange<Decimal>
    let hydrationStep: Decimal
    let hydrationReadout: String
    let waterReadout: String

    /// True when both sliders are dynamically linked (Total/Loaves lock).
    let isLinked: Bool

    let onFlour: (Decimal) -> Void
    let onHydration: (Decimal) -> Void
    var onEditing: (Bool) -> Void = { _ in }

    var body: some View {
        LevainCard {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    CardHeader(title: "Flour ↔ Hydration", systemImage: "flame.fill", accent: Theme.amber)
                    if isLinked {
                        Text("LINKED")
                            .font(.system(size: 9, weight: .heavy, design: .rounded))
                            .tracking(1)
                            .foregroundColor(Theme.lock)
                            .padding(.horizontal, 7).padding(.vertical, 3)
                            .background(Capsule().fill(Theme.lock.opacity(0.12)))
                    }
                }

                // Flour slider
                sliderRow(
                    label: "Flour",
                    readout: flourReadout,
                    tint: Theme.dough,
                    slider: LevainSlider(
                        value: flourValue,
                        range: flourRange,
                        step: flourStep,
                        fill: Theme.amberGradient,
                        onChange: onFlour,
                        onEditing: onEditing
                    )
                )

                // Link indicator
                HStack(spacing: 6) {
                    Rectangle().fill(Theme.cardBorder).frame(width: 1, height: 14)
                        .padding(.leading, 10)
                    Image(systemName: isLinked ? "link" : "arrow.up.arrow.down")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(isLinked ? Theme.lock : Theme.textDisabled)
                    Text(isLinked ? "holding total dough" : "independent")
                        .font(Typo.caption())
                        .foregroundColor(Theme.textDisabled)
                    Spacer()
                }

                // Hydration slider
                sliderRow(
                    label: "Hydration",
                    readout: hydrationReadout,
                    subReadout: waterReadout,
                    tint: Theme.water,
                    slider: LevainSlider(
                        value: hydrationValue,
                        range: hydrationRange,
                        step: hydrationStep,
                        fill: LinearGradient(colors: [Theme.water.opacity(0.85), Theme.water],
                                             startPoint: .leading, endPoint: .trailing),
                        onChange: onHydration,
                        onEditing: onEditing
                    )
                )
            }
        }
    }

    @ViewBuilder
    private func sliderRow(label: String, readout: String, subReadout: String? = nil, tint: Color, slider: LevainSlider) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline) {
                HStack(spacing: 6) {
                    Circle().fill(tint).frame(width: 9, height: 9)
                    Text(label)
                        .font(Typo.body())
                        .foregroundColor(Theme.textBody)
                }
                Spacer()
                Text(readout)
                    .font(Typo.number(18))
                    .foregroundColor(Theme.textHeading)
                if let subReadout {
                    Text(subReadout)
                        .font(Typo.secondary())
                        .foregroundColor(Theme.textSecondary)
                }
            }
            slider
        }
    }
}
