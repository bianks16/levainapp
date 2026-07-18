//
//  FormulaStore.swift
//  Levain
//
//  Local JSON persistence for saved formulas (UserDefaults-backed).
//  A versioned envelope keeps a migration path open; a failed decode
//  degrades to an empty library rather than crashing.
//

import Foundation
import Combine

final class FormulaStore: ObservableObject {

    @Published private(set) var formulas: [Formula] = []

    private let defaults: UserDefaults
    private let key = "savedFormulas.v1"
    private let schemaVersion = 1

    private struct Envelope: Codable {
        var schemaVersion: Int
        var formulas: [Formula]
    }

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        load()
    }

    // MARK: - Loading / saving

    private func load() {
        guard let data = defaults.data(forKey: key) else { formulas = []; return }
        if let envelope = try? JSONDecoder().decode(Envelope.self, from: data) {
            formulas = envelope.formulas
        } else {
            formulas = []
        }
    }

    private func persist() {
        let envelope = Envelope(schemaVersion: schemaVersion, formulas: formulas)
        if let data = try? JSONEncoder().encode(envelope) {
            defaults.set(data, forKey: key)
        }
    }

    // MARK: - CRUD

    /// Insert or update by id. Returns the stored formula.
    @discardableResult
    func save(_ formula: Formula) -> Formula {
        if let index = formulas.firstIndex(where: { $0.id == formula.id }) {
            formulas[index] = formula
        } else {
            formulas.insert(formula, at: 0)
        }
        persist()
        return formula
    }

    /// Always stores a brand-new copy (new id) — used by the "Save Formula"
    /// action so each save is a distinct library entry.
    @discardableResult
    func saveCopy(of formula: Formula) -> Formula {
        var copy = formula
        copy.id = UUID()
        formulas.insert(copy, at: 0)
        persist()
        return copy
    }

    func duplicate(_ formula: Formula) {
        var copy = formula
        copy.id = UUID()
        copy.name = uniqueName(basedOn: formula.name)
        if let index = formulas.firstIndex(where: { $0.id == formula.id }) {
            formulas.insert(copy, at: index + 1)
        } else {
            formulas.insert(copy, at: 0)
        }
        persist()
    }

    func delete(_ formula: Formula) {
        formulas.removeAll { $0.id == formula.id }
        persist()
    }

    func delete(at offsets: IndexSet) {
        formulas = formulas.enumerated()
            .filter { !offsets.contains($0.offset) }
            .map { $0.element }
        persist()
    }

    func removeAll() {
        formulas.removeAll()
        persist()
    }

    // MARK: - Helpers

    private func uniqueName(basedOn name: String) -> String {
        let base = name.replacingOccurrences(of: " Copy", with: "")
        var candidate = "\(base) Copy"
        var n = 2
        while formulas.contains(where: { $0.name == candidate }) {
            candidate = "\(base) Copy \(n)"
            n += 1
        }
        return candidate
    }
}
