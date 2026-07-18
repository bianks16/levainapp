//
//  OnboardingPresetPage.swift
//  Levain
//
//  O3 — "Pick a Preset". Interactive: a scroll-driven list where cards
//  scale toward the centre as you scroll; tap to choose a starting formula.
//

import SwiftUI

struct OnboardingPresetPage: View {
    @Binding var selectedID: String

    var body: some View {
        VStack(spacing: 14) {
            VStack(spacing: 6) {
                Text("Pick a Preset")
                    .font(Typo.title())
                    .foregroundColor(Theme.textHeading)
                Text("Scroll and tap a starting formula. You can change everything later.")
                    .font(Typo.body())
                    .foregroundColor(Theme.textBody)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 24)
            }
            .padding(.top, 8)

            GeometryReader { outer in
                let containerH = outer.size.height
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 14) {
                        ForEach(Presets.all) { preset in
                            GeometryReader { proxy in
                                let midY = proxy.frame(in: .named("presetScroll")).midY
                                let scale = scaleFor(midY: midY, height: containerH)
                                presetCard(preset)
                                    .scaleEffect(scale)
                                    .opacity(Double(max(0.6, scale)))
                            }
                            .frame(height: 116)
                        }
                    }
                    .padding(.vertical, containerH * 0.18)
                    .padding(.horizontal, 20)
                }
                .coordinateSpace(name: "presetScroll")
            }
        }
    }

    private func scaleFor(midY: CGFloat, height: CGFloat) -> CGFloat {
        guard height > 0 else { return 1 }
        let center = height / 2
        let distance = abs(midY - center)
        return max(0.88, 1 - distance / (height * 1.5))
    }

    @ViewBuilder
    private func presetCard(_ preset: FormulaPreset) -> some View {
        let selected = preset.id == selectedID
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(selected ? Theme.amberGradient : LinearGradient(colors: [Theme.bgDepth, Theme.bgSecondary], startPoint: .top, endPoint: .bottom))
                    .frame(width: 58, height: 58)
                Image(systemName: preset.symbol)
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(selected ? Theme.card : Theme.rye)
            }

            VStack(alignment: .leading, spacing: 3) {
                HStack {
                    Text(preset.name)
                        .font(Typo.headline())
                        .foregroundColor(Theme.textHeading)
                    Spacer()
                    Text("\(PercentFormatter.string(preset.hydration))")
                        .font(Typo.numberSmall())
                        .foregroundColor(Theme.amberActive)
                }
                Text(preset.blurb)
                    .font(Typo.secondary())
                    .foregroundColor(Theme.textSecondary)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Image(systemName: selected ? "checkmark.circle.fill" : "circle")
                .font(.system(size: 22))
                .foregroundColor(selected ? Theme.amber : Theme.cardBorder)
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: Layout.cardRadius, style: .continuous)
                .fill(Theme.card)
        )
        .overlay(
            RoundedRectangle(cornerRadius: Layout.cardRadius, style: .continuous)
                .stroke(selected ? Theme.amber : Theme.cardBorder, lineWidth: selected ? 2 : 1)
        )
        .bakeryShadow()
        .contentShape(Rectangle())
        .onTapGesture {
            withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
                selectedID = preset.id
            }
        }
    }
}
