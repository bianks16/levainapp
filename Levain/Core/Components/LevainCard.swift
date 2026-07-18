//
//  LevainCard.swift
//  Levain
//
//  Warm-white card container used across the bench and sheets.
//

import SwiftUI

struct LevainCard<Content: View>: View {
    var padding: CGFloat = Layout.cardPadding
    @ViewBuilder var content: () -> Content

    var body: some View {
        content()
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: Layout.cardRadius, style: .continuous)
                    .fill(Theme.card)
            )
            .overlay(
                RoundedRectangle(cornerRadius: Layout.cardRadius, style: .continuous)
                    .stroke(Theme.cardBorder, lineWidth: Layout.borderWidth)
            )
            .bakeryShadow()
    }
}

/// A small labelled section header used inside cards.
struct CardHeader: View {
    let title: String
    var systemImage: String? = nil
    var accent: Color = Theme.rye

    var body: some View {
        HStack(spacing: 8) {
            if let systemImage {
                Image(systemName: systemImage)
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(accent)
            }
            Text(title)
                .font(Typo.caption())
                .tracking(0.8)
                .textCase(.uppercase)
                .foregroundColor(Theme.textSecondary)
            Spacer(minLength: 0)
        }
    }
}
