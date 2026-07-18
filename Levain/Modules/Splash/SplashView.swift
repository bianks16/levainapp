//
//  SplashView.swift
//  Levain
//
//  Thematic launch screen. Three simultaneously animated layers:
//    1. background — slow shifting warm gradient
//    2. midground  — the baker's-percentage scale filling amber 0→100%,
//                    with water drops falling and salt dots twinkling
//    3. foreground — logo + title spring entrance
//  All looping animation state is reset in onDisappear to prevent leaks.
//

import SwiftUI

struct SplashView: View {
    @EnvironmentObject private var appState: AppState
    @EnvironmentObject private var settings: AppSettings
    @StateObject private var presenter = SplashPresenter()

    // Looping-animation flags (reset in onDisappear)
    @State private var bgShift = false
    @State private var dripsOn = false
    @State private var saltOn = false

    // Staged flags driven by the presenter
    @State private var fill: CGFloat = 0
    @State private var logoIn = false
    @State private var exiting = false

    var body: some View {
        GeometryReader { geo in
            ZStack {
                background
                content(width: geo.size.width)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .scaleEffect(exiting ? 1.12 : 1)
        .opacity(exiting ? 0 : 1)
        .onAppear {
            dripsOn = true
            saltOn = true
            withAnimation(.easeInOut(duration: 3.2).repeatForever(autoreverses: true)) {
                bgShift = true
            }
            presenter.begin()
        }
        .onChange(of: presenter.stage) { stage in
            handle(stage)
        }
        .onDisappear {
            presenter.cancel()
            bgShift = false
            dripsOn = false
            saltOn = false
            fill = 0
            logoIn = false
            exiting = false
        }
    }

    // MARK: - Layers

    private var background: some View {
        LinearGradient(
            colors: [Theme.bg, Theme.bgSecondary, Theme.bgDepth],
            startPoint: bgShift ? .topLeading : .top,
            endPoint: bgShift ? .bottom : .bottomTrailing
        )
        .ignoresSafeArea()
        .overlay(
            RadialGradient(
                colors: [Theme.amberGlow, .clear],
                center: .center,
                startRadius: 10,
                endRadius: bgShift ? 320 : 240
            )
            .ignoresSafeArea()
        )
    }

    private func content(width: CGFloat) -> some View {
        VStack(spacing: 34) {
            Spacer()

            logo

            scale(width: width)

            branding

            Spacer()
            Spacer()
        }
        .padding(.horizontal, 32)
    }

    private var logo: some View {
        ZStack {
            Circle()
                .fill(Theme.crustGradient)
                .frame(width: 96, height: 96)
                .shadow(color: Theme.amberGlow, radius: 24, y: 8)
            Image(systemName: "circle.grid.cross.fill")
                .font(.system(size: 42, weight: .bold))
                .foregroundStyle(Theme.card)
        }
        .scaleEffect(logoIn ? 1 : 0.4)
        .opacity(logoIn ? 1 : 0)
        .rotationEffect(.degrees(logoIn ? 0 : -18))
    }

    /// The baker's-percentage scale that fills amber from 0 → 100%.
    private func scale(width: CGFloat) -> some View {
        let barWidth = min(width - 64, 320)
        return VStack(spacing: 10) {
            ZStack(alignment: .leading) {
                // drops + salt sit just above the track
                dropsAndSalt(width: barWidth)
                    .offset(y: -34)

                Capsule()
                    .fill(Theme.bgDepth)
                    .frame(width: barWidth, height: 16)

                Capsule()
                    .fill(Theme.amberGradient)
                    .frame(width: barWidth * fill, height: 16)
                    .shadow(color: Theme.amberGlow, radius: 8)

                // ticks
                HStack(spacing: 0) {
                    ForEach(0..<5) { i in
                        Rectangle()
                            .fill(Theme.card.opacity(0.6))
                            .frame(width: 1.5, height: 8)
                        if i < 4 { Spacer() }
                    }
                }
                .frame(width: barWidth, height: 16)
                .padding(.horizontal, 2)
            }
            .frame(width: barWidth, height: 16)

            HStack {
                Text("0%")
                Spacer()
                Text("FLOUR")
                    .tracking(2)
                    .foregroundColor(Theme.amberActive)
                Spacer()
                Text("100%")
            }
            .font(.system(size: 10, weight: .heavy, design: .rounded))
            .foregroundColor(Theme.textSecondary)
            .frame(width: barWidth)
        }
    }

    private func dropsAndSalt(width: CGFloat) -> some View {
        ZStack {
            ForEach(0..<5) { i in
                FallingDrop(index: i, animate: dripsOn)
                    .offset(x: -width / 2 + width * CGFloat(i) / 4)
            }
            ForEach(0..<7) { i in
                Circle()
                    .fill(Theme.salt)
                    .frame(width: 4, height: 4)
                    .opacity(saltOn ? 0.9 : 0.2)
                    .offset(
                        x: -width / 2 + width * CGFloat(i) / 6 + 6,
                        y: CGFloat((i % 3) - 1) * 8
                    )
                    .animation(
                        .easeInOut(duration: 1.1 + Double(i % 3) * 0.3)
                            .repeatForever(autoreverses: true),
                        value: saltOn
                    )
            }
        }
        .frame(width: width, height: 30)
    }

    private var branding: some View {
        VStack(spacing: 8) {
            Text("Levain")
                .font(.system(size: 40, weight: .heavy, design: .rounded))
                .foregroundColor(Theme.textHeading)
            Text("Flour is 100%. Everything else follows.")
                .font(Typo.body())
                .foregroundColor(Theme.textSecondary)
                .multilineTextAlignment(.center)
        }
        .opacity(logoIn ? 1 : 0)
        .offset(y: logoIn ? 0 : 16)
    }

    // MARK: - Stage handling

    private func handle(_ stage: SplashPresenter.Stage) {
        switch stage {
        case .elementsFilling:
            withAnimation(.easeInOut(duration: 1.0)) { fill = 1 }
        case .branding:
            withAnimation(.spring(response: 0.55, dampingFraction: 0.6)) { logoIn = true }
        case .exiting:
            withAnimation(.easeIn(duration: 0.45)) { exiting = true }
        case .done:
            appState.phase = settings.hasCompletedOnboarding ? .main : .onboarding
        default:
            break
        }
    }
}

/// A single water droplet that drips repeatedly. Self-contained; the
/// parent starts/stops it via `animate`.
private struct FallingDrop: View {
    let index: Int
    let animate: Bool

    @State private var y: CGFloat = -18
    @State private var opacity: Double = 0

    var body: some View {
        Image(systemName: "drop.fill")
            .font(.system(size: 11 + CGFloat(index % 3) * 2))
            .foregroundStyle(Theme.water.opacity(0.9))
            .offset(y: y)
            .opacity(opacity)
            .onAppear { if animate { start() } }
            .onChange(of: animate) { on in
                if on { start() } else { reset() }
            }
    }

    private func start() {
        reset()
        withAnimation(
            .easeIn(duration: 1.1)
                .repeatForever(autoreverses: false)
                .delay(Double(index) * 0.22)
        ) {
            y = 26
        }
        withAnimation(
            .easeInOut(duration: 0.55)
                .repeatForever(autoreverses: true)
                .delay(Double(index) * 0.22)
        ) {
            opacity = 0.95
        }
    }

    private func reset() {
        y = -18
        opacity = 0
    }
}
