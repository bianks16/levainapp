//
//  AppSettings.swift
//  Levain
//
//  App-wide preferences with automatic UserDefaults persistence.
//  A single ObservableObject source of truth injected as an
//  EnvironmentObject, so a change (e.g. the g↔oz unit) instantly
//  re-renders every screen that reads it.
//

import Foundation
import Combine

enum MeasurementUnit: String, CaseIterable, Identifiable {
    case grams
    case ounces

    var id: String { rawValue }
    var label: String { self == .grams ? "Grams" : "Ounces" }
    var shortLabel: String { self == .grams ? "g" : "oz" }
}

final class AppSettings: ObservableObject {

    private enum Keys {
        static let unit = "measurementUnit"
        static let defaultLoafWeight = "defaultLoafWeight"
        static let defaultLoaves = "defaultLoaves"
        static let saltCheck = "saltCheckEnabled"
        static let onboarding = "hasCompletedOnboarding"
    }

    private let defaults: UserDefaults

    @Published var unit: MeasurementUnit {
        didSet { defaults.set(unit.rawValue, forKey: Keys.unit) }
    }

    /// Stored as Double (a seed value, snapped to whole grams); exposed as Decimal.
    @Published var defaultLoafWeight: Double {
        didSet { defaults.set(defaultLoafWeight, forKey: Keys.defaultLoafWeight) }
    }

    @Published var defaultLoaves: Int {
        didSet { defaults.set(defaultLoaves, forKey: Keys.defaultLoaves) }
    }

    @Published var saltCheckEnabled: Bool {
        didSet { defaults.set(saltCheckEnabled, forKey: Keys.saltCheck) }
    }

    @Published var hasCompletedOnboarding: Bool {
        didSet { defaults.set(hasCompletedOnboarding, forKey: Keys.onboarding) }
    }

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults

        let storedUnit = defaults.string(forKey: Keys.unit)
        self.unit = storedUnit.flatMap(MeasurementUnit.init(rawValue:)) ?? .grams

        let weight = defaults.object(forKey: Keys.defaultLoafWeight) as? Double
        self.defaultLoafWeight = weight ?? 900

        let loaves = defaults.object(forKey: Keys.defaultLoaves) as? Int
        self.defaultLoaves = loaves ?? 2

        let salt = defaults.object(forKey: Keys.saltCheck) as? Bool
        self.saltCheckEnabled = salt ?? true

        self.hasCompletedOnboarding = defaults.bool(forKey: Keys.onboarding)
    }

    var defaultLoafWeightDecimal: Decimal { Decimal(defaultLoafWeight) }

    // MARK: - Reactive formatting helpers
    // Views call these; because AppSettings is observed, switching unit
    // re-renders every reading view without touching the math.

    func weightString(_ grams: Decimal, showUnit: Bool = true) -> String {
        WeightFormatter(unit: unit).string(grams, showUnit: showUnit)
    }

    func weightValueString(_ grams: Decimal) -> String {
        WeightFormatter(unit: unit).string(grams, showUnit: false)
    }

    func percentString(_ pct: Decimal) -> String {
        PercentFormatter.string(pct)
    }

    var unitLabel: String { unit.shortLabel }
}
