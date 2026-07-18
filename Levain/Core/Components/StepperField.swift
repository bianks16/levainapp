//
//  StepperField.swift
//  Levain
//
//  Loaves stepper + per-loaf weight readout. Per-loaf becomes an editable
//  slider only when Loaves is the locked target (otherwise it's derived).
//

import SwiftUI

struct LoavesStepper: View {
    let loaves: Int
    let range: ClosedRange<Int>
    let perLoafReadout: String
    let perLoafEditable: Bool
    let perLoafValue: Decimal
    let perLoafRange: ClosedRange<Decimal>
    let perLoafStep: Decimal

    let onLoaves: (Int) -> Void
    let onPerLoaf: (Decimal) -> Void
    var onEditing: (Bool) -> Void = { _ in }

    var body: some View {
        LevainCard {
            VStack(alignment: .leading, spacing: 12) {
                CardHeader(title: "Loaves", systemImage: "rectangle.stack.fill")

                HStack {
                    Text("Number of loaves")
                        .font(Typo.body())
                        .foregroundColor(Theme.textBody)
                    Spacer()
                    HStack(spacing: 0) {
                        stepButton(symbol: "minus", enabled: loaves > range.lowerBound) {
                            onLoaves(max(range.lowerBound, loaves - 1))
                        }
                        Text("\(loaves)")
                            .font(Typo.number(18))
                            .foregroundColor(Theme.textHeading)
                            .frame(minWidth: 44)
                        stepButton(symbol: "plus", enabled: loaves < range.upperBound) {
                            onLoaves(min(range.upperBound, loaves + 1))
                        }
                    }
                    .background(
                        RoundedRectangle(cornerRadius: Layout.controlRadius, style: .continuous)
                            .fill(Theme.bgDepth)
                    )
                }

                Divider().background(Theme.divider)

                VStack(alignment: .leading, spacing: 8) {
                    HStack(alignment: .firstTextBaseline) {
                        Text("Weight per loaf")
                            .font(Typo.body())
                            .foregroundColor(Theme.textBody)
                        if perLoafEditable {
                            Text("· drag to scale")
                                .font(Typo.caption())
                                .foregroundColor(Theme.lock)
                        }
                        Spacer()
                        Text(perLoafReadout)
                            .font(Typo.number(18))
                            .foregroundColor(Theme.textHeading)
                    }
                    if perLoafEditable {
                        LevainSlider(
                            value: perLoafValue,
                            range: perLoafRange,
                            step: perLoafStep,
                            fill: LinearGradient(colors: [Theme.lockHighlight, Theme.lock],
                                                 startPoint: .leading, endPoint: .trailing),
                            onChange: onPerLoaf,
                            onEditing: onEditing
                        )
                    }
                }
            }
        }
    }

    @ViewBuilder
    private func stepButton(symbol: String, enabled: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 14, weight: .bold))
                .foregroundColor(enabled ? Theme.rye : Theme.textDisabled)
                .frame(width: 40, height: 40)
        }
        .buttonStyle(PressableButtonStyle(scale: 0.9))
        .disabled(!enabled)
    }
}
