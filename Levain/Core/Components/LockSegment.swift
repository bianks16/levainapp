//
//  LockSegment.swift
//  Levain
//
//  Three-way terracotta segmented control choosing what the lock pins:
//  Flour · Total Dough · Loaves.
//

import SwiftUI

struct LockSegment: View {
    let selection: LockTarget
    let onSelect: (LockTarget) -> Void

    @Namespace private var ns

    var body: some View {
        HStack(spacing: 4) {
            ForEach(LockTarget.allCases) { target in
                segment(target)
            }
        }
        .padding(4)
        .background(
            RoundedRectangle(cornerRadius: Layout.controlRadius, style: .continuous)
                .fill(Theme.bgDepth)
        )
    }

    @ViewBuilder
    private func segment(_ target: LockTarget) -> some View {
        let isSelected = target == selection
        Button {
            onSelect(target)
        } label: {
            HStack(spacing: 5) {
                Image(systemName: isSelected ? "lock.fill" : target.symbol)
                    .font(.system(size: 12, weight: .bold))
                Text(target.title)
                    .font(Typo.caption())
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 9)
            .foregroundColor(isSelected ? Theme.lockButtonText : Theme.textSecondary)
            .background(
                ZStack {
                    if isSelected {
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .fill(LinearGradient(colors: [Theme.lockHighlight, Theme.lock],
                                                 startPoint: .top, endPoint: .bottom))
                            .matchedGeometryEffect(id: "lockPill", in: ns)
                    }
                }
            )
        }
        .buttonStyle(PressableButtonStyle(scale: 0.94))
        .animation(.spring(response: 0.35, dampingFraction: 0.75), value: selection)
    }
}
