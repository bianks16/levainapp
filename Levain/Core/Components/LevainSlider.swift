//
//  LevainSlider.swift
//  Levain
//
//  A custom slider driven by a precise `Decimal` value. It renders from
//  the value it's given and only *emits* changes via `onChange` — it
//  never owns a two-way Double binding, which keeps the linked
//  flour↔hydration sliders from oscillating and preserves precision
//  (drags are snapped to the step in Decimal space).
//

import SwiftUI

struct LevainSlider: View {
    let value: Decimal
    let range: ClosedRange<Decimal>
    let step: Decimal
    var fill: LinearGradient = Theme.amberGradient
    var enabled: Bool = true
    let onChange: (Decimal) -> Void
    var onEditing: (Bool) -> Void = { _ in }

    @State private var isDragging = false

    private let trackHeight = Layout.sliderTrackHeight
    private let thumb = Layout.sliderThumbSize

    var body: some View {
        GeometryReader { geo in
            let width = max(geo.size.width, thumb + 1)
            let travel = width - thumb
            let frac = fraction()
            let fillWidth = thumb / 2 + CGFloat(frac) * travel

            ZStack(alignment: .leading) {
                // Track
                Capsule()
                    .fill(Theme.bgDepth)
                    .frame(height: trackHeight)

                // Fill
                Capsule()
                    .fill(enabled ? AnyShapeStyle(fill) : AnyShapeStyle(Theme.textDisabled.opacity(0.4)))
                    .frame(width: fillWidth, height: trackHeight)

                // Thumb
                Circle()
                    .fill(Theme.card)
                    .frame(width: thumb, height: thumb)
                    .overlay(Circle().stroke(enabled ? Theme.amberActive : Theme.textDisabled, lineWidth: 2.5))
                    .overlay(
                        Circle()
                            .fill(enabled ? Theme.amber : Theme.textDisabled)
                            .frame(width: 8, height: 8)
                    )
                    .shadow(color: Theme.softShadow, radius: 3, y: 1)
                    .scaleEffect(isDragging ? 1.15 : 1)
                    .offset(x: CGFloat(frac) * travel)
                    .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isDragging)
            }
            .frame(height: thumb)
            .frame(maxWidth: .infinity)
            .contentShape(Rectangle())
            .gesture(dragGesture(width: width))
            .opacity(enabled ? 1 : 0.55)
            .allowsHitTesting(enabled)
        }
        .frame(height: thumb)
    }

    private func dragGesture(width: CGFloat) -> some Gesture {
        DragGesture(minimumDistance: 0)
            .onChanged { g in
                if !isDragging { isDragging = true; onEditing(true) }
                emit(locationX: g.location.x, width: width)
            }
            .onEnded { _ in
                isDragging = false
                onEditing(false)
            }
    }

    private func emit(locationX: CGFloat, width: CGFloat) {
        let travel = width - thumb
        guard travel > 0 else { return }
        let clampedX = min(max(locationX - thumb / 2, 0), travel)
        let f = Double(clampedX / travel)
        let raw = range.lowerBound + Decimal(f) * (range.upperBound - range.lowerBound)
        let snapped = snap(raw)
        if snapped != value { onChange(snapped) }
    }

    /// Snap to the nearest step, entirely in Decimal space.
    private func snap(_ raw: Decimal) -> Decimal {
        let lower = range.lowerBound
        let stepsFromLower = (raw - lower) / step
        let rounded = Rounding.round(stepsFromLower, places: 0)
        let snapped = lower + rounded * step
        return Rounding.clamp(snapped, range.lowerBound, range.upperBound)
    }

    private func fraction() -> Double {
        let span = range.upperBound - range.lowerBound
        guard span > 0 else { return 0 }
        let clamped = Rounding.clamp(value, range.lowerBound, range.upperBound)
        return ((clamped - range.lowerBound) / span).doubleValue
    }
}
