//
//  MyFormulasView.swift
//  Levain
//
//  The saved-formula library (secondary sheet). Tap to load onto the
//  bench; swipe to duplicate or delete. Light storage — the calculator
//  stays the core.
//

import SwiftUI

struct MyFormulasView: View {
    @EnvironmentObject private var store: FormulaStore
    @EnvironmentObject private var appState: AppState
    @Environment(\.dismiss) private var dismiss

    private let presenter = MyFormulasPresenter()

    var body: some View {
        ZStack {
            Theme.bg.ignoresSafeArea()

            VStack(spacing: 0) {
                header

                if store.formulas.isEmpty {
                    emptyState
                } else {
                    List {
                        ForEach(store.formulas) { formula in
                            row(formula)
                                .listRowBackground(Color.clear)
                                .listRowSeparator(.hidden)
                                .listRowInsets(EdgeInsets(top: 5, leading: 16, bottom: 5, trailing: 16))
                                .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                    Button(role: .destructive) {
                                        store.delete(formula)
                                    } label: {
                                        Label("Delete", systemImage: "trash.fill")
                                    }
                                    Button {
                                        store.duplicate(formula)
                                    } label: {
                                        Label("Duplicate", systemImage: "plus.square.on.square")
                                    }
                                    .tint(Theme.rye)
                                }
                        }
                    }
                    .listStyle(.plain)
                    .scrollContentBackground(.hidden)
                }
            }
        }
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
    }

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("My Formulas")
                    .font(Typo.title())
                    .foregroundColor(Theme.textHeading)
                Text("\(store.formulas.count) saved")
                    .font(Typo.secondary())
                    .foregroundColor(Theme.textSecondary)
            }
            Spacer()
            Button { dismiss() } label: {
                Image(systemName: "xmark.circle.fill")
                    .font(.system(size: 26))
                    .foregroundColor(Theme.cardBorder)
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 18)
        .padding(.bottom, 12)
    }

    private func row(_ formula: Formula) -> some View {
        Button {
            appState.load(formula)
            dismiss()
        } label: {
            HStack(spacing: 14) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(Theme.dough)
                        .frame(width: 48, height: 48)
                    Image(systemName: "circle.grid.cross.fill")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(Theme.amber)
                }
                VStack(alignment: .leading, spacing: 3) {
                    Text(formula.name)
                        .font(Typo.headline())
                        .foregroundColor(Theme.textHeading)
                        .lineLimit(1)
                    Text(presenter.subtitle(for: formula))
                        .font(Typo.secondary())
                        .foregroundColor(Theme.textSecondary)
                }
                Spacer()
                Image(systemName: "arrow.up.forward.circle.fill")
                    .font(.system(size: 22))
                    .foregroundColor(Theme.amber.opacity(0.85))
            }
            .padding(14)
            .background(
                RoundedRectangle(cornerRadius: Layout.cardRadius, style: .continuous)
                    .fill(Theme.card)
            )
            .overlay(
                RoundedRectangle(cornerRadius: Layout.cardRadius, style: .continuous)
                    .stroke(Theme.cardBorder, lineWidth: 1)
            )
            .bakeryShadow()
        }
        .buttonStyle(PressableButtonStyle(scale: 0.98))
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            Spacer()
            ZStack {
                Circle().fill(Theme.dough).frame(width: 96, height: 96)
                Image(systemName: "tray")
                    .font(.system(size: 40, weight: .medium))
                    .foregroundColor(Theme.amber)
            }
            Text("No formulas yet")
                .font(Typo.title())
                .foregroundColor(Theme.textHeading)
            Text("Save a formula from the breakdown sheet and it will show up here.")
                .font(Typo.body())
                .foregroundColor(Theme.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            Spacer()
            Spacer()
        }
    }
}
