//
//  AddInChip.swift
//  Levain
//
//  Add-in pills (name + adjustable %) with a remove affordance, plus the
//  "+ add" buttons offering common inclusions.
//

import SwiftUI

struct AddInChip: View {
    let name: String
    let percentText: String
    let gramsText: String
    let onDecrement: () -> Void
    let onIncrement: () -> Void
    let onRemove: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 6) {
                Text(name)
                    .font(Typo.secondary())
                    .foregroundColor(Theme.textHeading)
                    .lineLimit(1)
                Button(action: onRemove) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 14))
                        .foregroundColor(Theme.rye.opacity(0.55))
                }
                .buttonStyle(PressableButtonStyle(scale: 0.85))
            }

            HStack(spacing: 8) {
                chipStep("minus", action: onDecrement)
                VStack(spacing: 0) {
                    Text(percentText)
                        .font(Typo.numberSmall())
                        .foregroundColor(Theme.textHeading)
                    Text(gramsText)
                        .font(.system(size: 9, weight: .semibold, design: .rounded))
                        .foregroundColor(Theme.textSecondary)
                }
                .frame(minWidth: 52)
                chipStep("plus", action: onIncrement)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 9)
        .background(
            RoundedRectangle(cornerRadius: Layout.chipRadius, style: .continuous)
                .fill(Theme.rye.opacity(0.10))
        )
        .overlay(
            RoundedRectangle(cornerRadius: Layout.chipRadius, style: .continuous)
                .stroke(Theme.rye.opacity(0.25), lineWidth: 1)
        )
    }

    @ViewBuilder
    private func chipStep(_ symbol: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 11, weight: .black))
                .foregroundColor(Theme.rye)
                .frame(width: 26, height: 26)
                .background(Circle().fill(Theme.card))
                .overlay(Circle().stroke(Theme.rye.opacity(0.3), lineWidth: 1))
        }
        .buttonStyle(PressableButtonStyle(scale: 0.85))
    }
}

struct AddInAddButton: View {
    let title: String
    let symbol: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 5) {
                Image(systemName: "plus")
                    .font(.system(size: 11, weight: .bold))
                Image(systemName: symbol)
                    .font(.system(size: 12, weight: .semibold))
                Text(title)
                    .font(Typo.caption())
            }
            .foregroundColor(Theme.rye)
            .padding(.horizontal, 11)
            .padding(.vertical, 8)
            .background(
                RoundedRectangle(cornerRadius: Layout.chipRadius, style: .continuous)
                    .stroke(Theme.rye.opacity(0.4), style: StrokeStyle(lineWidth: 1, dash: [4, 3]))
            )
        }
        .buttonStyle(PressableButtonStyle())
    }
}
