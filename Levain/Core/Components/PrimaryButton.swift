//
//  PrimaryButton.swift
//  Levain
//
//  Amber primary / soft secondary / terracotta lock button styles with
//  a spring press animation.
//

import SwiftUI

enum LevainButtonKind {
    case primary
    case secondary
    case lock
}

struct LevainButton: View {
    let title: String
    var systemImage: String? = nil
    var kind: LevainButtonKind = .primary
    var fullWidth: Bool = true
    let action: () -> Void

    var body: some View {
        Button(action: {
            action()
        }) {
            HStack(spacing: 8) {
                if let systemImage {
                    Image(systemName: systemImage)
                        .font(.system(size: 15, weight: .bold))
                }
                Text(title)
                    .font(Typo.headline())
            }
            .frame(maxWidth: fullWidth ? .infinity : nil)
            .padding(.vertical, 14)
            .padding(.horizontal, 20)
            .foregroundColor(foreground)
            .background(background)
            .clipShape(RoundedRectangle(cornerRadius: Layout.controlRadius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: Layout.controlRadius, style: .continuous)
                    .stroke(borderColor, lineWidth: kind == .secondary ? 1 : 0)
            )
        }
        .buttonStyle(PressableButtonStyle())
    }

    private var foreground: Color {
        switch kind {
        case .primary: return Theme.primaryButtonText
        case .secondary: return Theme.rye
        case .lock: return Theme.lockButtonText
        }
    }

    @ViewBuilder private var background: some View {
        switch kind {
        case .primary: Theme.amberGradient
        case .secondary: Theme.card
        case .lock: LinearGradient(colors: [Theme.lockHighlight, Theme.lock], startPoint: .top, endPoint: .bottom)
        }
    }

    private var borderColor: Color {
        kind == .secondary ? Theme.cardBorder : .clear
    }
}

/// Press feedback used by buttons and chips.
struct PressableButtonStyle: ButtonStyle {
    var scale: CGFloat = 0.96
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? scale : 1)
            .animation(.spring(response: 0.3, dampingFraction: 0.6), value: configuration.isPressed)
    }
}
