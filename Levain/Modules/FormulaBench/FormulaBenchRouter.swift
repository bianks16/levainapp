//
//  FormulaBenchRouter.swift
//  Levain
//
//  Builds the destination for each sheet the bench can present. The
//  bench view re-injects the environment objects onto the result.
//

import SwiftUI

enum FormulaBenchRouter {
    @ViewBuilder
    static func destination(for sheet: AppSheet, formula: Formula) -> some View {
        switch sheet {
        case .result:
            ResultSheetView(formula: formula)
        case .myFormulas:
            MyFormulasView()
        case .settings:
            SettingsView()
        }
    }
}
