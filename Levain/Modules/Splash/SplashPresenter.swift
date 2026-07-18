//
//  SplashPresenter.swift
//  Levain
//
//  Single coordinator for the staged splash sequence. Uses one
//  cancellable Task (no nested asyncAfter chains) and guarantees a
//  minimum on-screen duration before handing off.
//

import Foundation
import Combine

@MainActor
final class SplashPresenter: ObservableObject {

    enum Stage: Int, Equatable {
        case building        // 0–0.6s  background builds
        case elementsFilling // 0.6–1.4s scale fills, drops + salt
        case branding        // 1.4–2.2s logo + title entrance
        case holding         // 2.2–2.55s brief hold
        case exiting         // designed exit
        case done
    }

    @Published private(set) var stage: Stage = .building

    private var task: Task<Void, Never>?

    func begin() {
        guard task == nil else { return }
        task = Task { [weak self] in
            await self?.run()
        }
    }

    private func run() async {
        await step(.building, ms: 600)
        await step(.elementsFilling, ms: 800)
        await step(.branding, ms: 800)
        await step(.holding, ms: 350)
        await step(.exiting, ms: 450)
        if !Task.isCancelled { stage = .done }
    }

    private func step(_ next: Stage, ms: UInt64) async {
        guard !Task.isCancelled else { return }
        stage = next
        try? await Task.sleep(nanoseconds: ms * 1_000_000)
    }

    /// Stop the coordinator and reset — called from the view's onDisappear.
    func cancel() {
        task?.cancel()
        task = nil
        stage = .building
    }
}
