//
//  AppRouter.swift
//  Levain
//
//  The set of sheets the Formula Bench can present. A single
//  Identifiable enum drives one `.sheet(item:)`.
//

import Foundation

enum AppSheet: Int, Identifiable {
    case result
    case myFormulas
    case settings

    var id: Int { rawValue }
}
