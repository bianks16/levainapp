//
//  LevainApp.swift
//  Levain
//
//  Composition root. Owns the app-wide state objects, injects them into
//  the environment, applies the warm-bakery tint, and renders RootView.
//

import SwiftUI

@main
struct LevainApp: App {
    @StateObject private var settings = AppSettings()
    @StateObject private var store = FormulaStore()
    @StateObject private var appState = AppState()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(settings)
                .environmentObject(store)
                .environmentObject(appState)
                .tint(Theme.amber)
                .preferredColorScheme(.light)   // warm bakery is a light theme
        }
    }
}
