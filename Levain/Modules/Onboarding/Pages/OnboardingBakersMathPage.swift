//
//  OnboardingBakersMathPage.swift
//  Levain
//
//  O1 — "Baker's Math". Interactive: tap the flour to burst flour dust
//  and see how water is derived as a percentage of it.
//

import SwiftUI

struct OnboardingBakersMathPage: View {
    @State private var sparks: [Int] = []
    @State private var counter = 0
    @State private var pulse = false

    var body: some View {
        VStack(spacing: 28) {
            Spacer()

            // Illustration: Flour (100%) → Water (× %)
            ZStack {
                // Link line
                HStack(spacing: 0) {
                    flourNode
                    connector
                    waterNode
                }
            }
            .frame(height: 160)

            Text("Tap the flour")
                .font(Typo.caption())
                .foregroundColor(Theme.textDisabled)

            VStack(spacing: 12) {
                Text("Baker's Math")
                    .font(Typo.title())
                    .foregroundColor(Theme.textHeading)
                Text("Flour is always **100%**. Water, starter, salt and add-ins are each just a percentage of the flour weight — so any recipe scales perfectly.")
                    .font(Typo.body())
                    .foregroundColor(Theme.textBody)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 28)
            }

            Spacer()
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 1.6).repeatForever(autoreverses: true)) {
                pulse = true
            }
        }
        .onDisappear {
            pulse = false
            sparks.removeAll()
        }
    }

    private var flourNode: some View {
        ZStack {
            Circle()
                .fill(Theme.crustGradient)
                .frame(width: 118, height: 118)
                .shadow(color: Theme.amberGlow, radius: pulse ? 26 : 14)
            VStack(spacing: 2) {
                Image(systemName: "circle.grid.cross.fill")
                    .font(.system(size: 30, weight: .bold))
                    .foregroundColor(Theme.card)
                Text("FLOUR")
                    .font(.system(size: 11, weight: .heavy, design: .rounded))
                    .foregroundColor(Theme.card)
                Text("100%")
                    .font(.system(size: 20, weight: .heavy, design: .rounded))
                    .foregroundColor(Theme.card)
            }
            ForEach(sparks, id: \.self) { _ in SparkBurst() }
        }
        .scaleEffect(pulse ? 1.03 : 1)
        .contentShape(Circle())
        .onTapGesture { burst() }
    }

    private var connector: some View {
        ZStack {
            Rectangle()
                .fill(Theme.cardBorder)
                .frame(width: 46, height: 3)
            Image(systemName: "arrow.right")
                .font(.system(size: 13, weight: .black))
                .foregroundColor(Theme.rye)
                .background(Circle().fill(Theme.bg).frame(width: 26, height: 26))
        }
    }

    private var waterNode: some View {
        VStack(spacing: 4) {
            ZStack {
                Circle()
                    .fill(Theme.water.opacity(0.18))
                    .frame(width: 92, height: 92)
                Image(systemName: "drop.fill")
                    .font(.system(size: 40, weight: .bold))
                    .foregroundColor(Theme.water)
                    .scaleEffect(pulse ? 1.08 : 0.96)
            }
            Text("WATER")
                .font(.system(size: 10, weight: .heavy, design: .rounded))
                .foregroundColor(Theme.textSecondary)
            Text("× hydration %")
                .font(Typo.caption())
                .foregroundColor(Theme.textDisabled)
        }
    }

    private func burst() {
        counter += 1
        let id = counter
        sparks.append(id)
        Task {
            try? await Task.sleep(nanoseconds: 800_000_000)
            sparks.removeAll { $0 == id }
        }
    }
}

/// A one-shot particle burst that flies out and fades, then is removed
/// by its parent after ~0.8s.
private struct SparkBurst: View {
    @State private var out = false

    var body: some View {
        ZStack {
            ForEach(0..<10, id: \.self) { i in
                let angle = Double(i) / 10.0 * 2 * .pi
                Circle()
                    .fill(i.isMultiple(of: 2) ? Theme.amberHighlight : Theme.card)
                    .frame(width: 7, height: 7)
                    .offset(
                        x: out ? CGFloat(cos(angle)) * 78 : 0,
                        y: out ? CGFloat(sin(angle)) * 78 : 0
                    )
                    .opacity(out ? 0 : 1)
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.7)) { out = true }
        }
    }
}
