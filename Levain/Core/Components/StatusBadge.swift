//
//  StatusBadge.swift
//  Levain
//
//  Renders a soft warning flag (salt window, hydration slack, add-ins).
//

import SwiftUI

struct StatusBadge: View {
    let flag: FormulaFlag

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: flag.symbol)
                .font(.system(size: 14, weight: .bold))
                .foregroundColor(color)
                .frame(width: 20)
            VStack(alignment: .leading, spacing: 2) {
                Text(flag.title)
                    .font(Typo.secondary())
                    .foregroundColor(Theme.textHeading)
                Text(flag.message)
                    .font(Typo.secondary())
                    .foregroundColor(Theme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: Layout.chipRadius, style: .continuous)
                .fill(color.opacity(0.12))
        )
        .overlay(
            RoundedRectangle(cornerRadius: Layout.chipRadius, style: .continuous)
                .stroke(color.opacity(0.35), lineWidth: 1)
        )
    }

    private var color: Color {
        switch flag.severity {
        case .ok: return Theme.ok
        case .warn: return Theme.warn
        case .outOfRange: return Theme.outOfRange
        }
    }
}
