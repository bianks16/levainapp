//
//  OnboardingDefaultLoafPage.swift
//  Levain
//
//  O2 — "Your Default Loaf". Interactive: drag the loaf horizontally to
//  set its weight (it grows/shrinks as you drag); stepper sets how many.
//

import SwiftUI

struct OnboardingDefaultLoafPage: View {
    @Binding var loafWeight: Double
    @Binding var loaves: Int

    @State private var dragBase: Double? = nil
    @State private var wobble = false

    private let minW: Double = 300
    private let maxW: Double = 1500

    var body: some View {
        VStack(spacing: 26) {
            Spacer()

            VStack(spacing: 6) {
                Text("Your Default Loaf")
                    .font(Typo.title())
                    .foregroundColor(Theme.textHeading)
                Text("A starting point for every calculation. Drag the loaf to size it.")
                    .font(Typo.body())
                    .foregroundColor(Theme.textBody)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 24)
            }

            // Draggable loaf
            VStack(spacing: 10) {
                ZStack {
                    Ellipse()
                        .fill(Theme.dough)
                        .overlay(
                            Ellipse().stroke(Theme.amber.opacity(0.5), lineWidth: 2)
                        )
                        .overlay(scoreLines)
                        .frame(width: 190, height: 96)
                        .scaleEffect(loafScale * (wobble ? 1.02 : 1.0))
                        .shadow(color: Theme.softShadow, radius: 10, y: 6)
                    Image(systemName: "hand.draw.fill")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(Theme.rye.opacity(0.55))
                        .offset(y: 54)
                }
                .frame(height: 150)
                .contentShape(Rectangle())
                .gesture(
                    DragGesture()
                        .onChanged { g in
                            if dragBase == nil { dragBase = loafWeight }
                            let base = dragBase ?? loafWeight
                            let delta = Double(g.translation.width) * 2.4
                            let raw = (base + delta) / 25.0
                            loafWeight = min(maxW, max(minW, (raw.rounded()) * 25))
                        }
                        .onEnded { _ in dragBase = nil }
                )

                Text("\(Int(loafWeight)) g per loaf")
                    .font(Typo.number(24))
                    .foregroundColor(Theme.textHeading)
            }

            // Loaves stepper
            HStack(spacing: 16) {
                Text("Loaves")
                    .font(Typo.body())
                    .foregroundColor(Theme.textBody)
                HStack(spacing: 0) {
                    stepButton("minus", enabled: loaves > 1) { loaves = max(1, loaves - 1) }
                    Text("\(loaves)")
                        .font(Typo.number(20))
                        .foregroundColor(Theme.textHeading)
                        .frame(minWidth: 46)
                    stepButton("plus", enabled: loaves < 12) { loaves = min(12, loaves + 1) }
                }
                .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(Theme.card))
                .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(Theme.cardBorder, lineWidth: 1))
            }

            // Loaf row preview
            HStack(spacing: 6) {
                ForEach(0..<min(loaves, 12), id: \.self) { _ in
                    Image(systemName: "oval.fill")
                        .font(.system(size: 14))
                        .foregroundColor(Theme.amber.opacity(0.8))
                }
            }
            .frame(height: 20)

            Text("Total batch: \(Int(loafWeight) * loaves) g")
                .font(Typo.secondary())
                .foregroundColor(Theme.textSecondary)

            Spacer()
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 2).repeatForever(autoreverses: true)) { wobble = true }
        }
        .onDisappear { wobble = false }
    }

    private var loafScale: CGFloat {
        let t = (loafWeight - minW) / (maxW - minW)
        return 0.72 + CGFloat(t) * 0.55
    }

    private var scoreLines: some View {
        HStack(spacing: 10) {
            ForEach(0..<3, id: \.self) { _ in
                Capsule()
                    .fill(Theme.amber.opacity(0.35))
                    .frame(width: 3, height: 34)
                    .rotationEffect(.degrees(18))
            }
        }
    }

    @ViewBuilder
    private func stepButton(_ symbol: String, enabled: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 14, weight: .bold))
                .foregroundColor(enabled ? Theme.rye : Theme.textDisabled)
                .frame(width: 42, height: 42)
        }
        .buttonStyle(PressableButtonStyle(scale: 0.9))
        .disabled(!enabled)
    }
}
