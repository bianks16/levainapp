//
//  MixBreakdown.swift
//  Levain
//
//  Derives the "how to build the mix" split and a rough timeline.
//  Pure — computed from a GramBreakdown. Timeline hints are guidance,
//  NOT a timer.
//

import Foundation

struct MixSplit: Equatable {
    let starterToRefreshG: Decimal   // levain to build the night before
    let autolyseWaterG: Decimal      // water reserved for autolyse
    let mixingWaterG: Decimal        // water held back for mixing (bassinage)
    let saltG: Decimal
}

struct TimelineHint: Identifiable, Equatable {
    let id = UUID()
    let step: String
    let note: String
    let symbol: String
}

enum MixBreakdown {

    static func split(_ b: GramBreakdown, _ f: Formula) -> MixSplit {
        // Build ~15% extra levain so there's always enough to seed.
        let refresh = b.starterG * Decimal(string: "1.15")!

        // Hold back ~10% of water (max 60 g) as bassinage / to dissolve salt.
        let cap = Decimal(60)
        let tenth = b.waterG / 10
        let reserve = min(tenth, cap)

        return MixSplit(
            starterToRefreshG: refresh,
            autolyseWaterG: b.waterG - reserve,
            mixingWaterG: reserve,
            saltG: b.saltG
        )
    }

    static func timeline(for f: Formula) -> [TimelineHint] {
        let wet = f.hydrationPct >= 80
        let foldSets = wet ? "4–6 sets" : "3–4 sets"
        let bulkNote = wet
            ? "Longer, gentler bulk — the crumb wants extra strength."
            : "Bulk until ~50% risen and jiggly."

        return [
            TimelineHint(
                step: "Refresh levain",
                note: "Feed the night before; use at peak (doubled, domed).",
                symbol: "moon.stars.fill"
            ),
            TimelineHint(
                step: "Autolyse",
                note: "Rest flour + water 30–45 min before adding levain & salt.",
                symbol: "hourglass"
            ),
            TimelineHint(
                step: "Mix",
                note: "Add levain, then salt with the reserved water. Mix to medium gluten.",
                symbol: "arrow.triangle.2.circlepath"
            ),
            TimelineHint(
                step: "Folds",
                note: "\(foldSets), ~30 min apart during the first half of bulk.",
                symbol: "hand.raised.fill"
            ),
            TimelineHint(
                step: "Bulk ferment",
                note: bulkNote,
                symbol: "thermometer.medium"
            ),
            TimelineHint(
                step: "Shape & proof",
                note: "Pre-shape, bench rest, shape. Proof 45–90 min or cold overnight.",
                symbol: "square.stack.3d.up.fill"
            ),
            TimelineHint(
                step: "Bake",
                note: "Hot Dutch oven — lid on to steam, then off to colour the crust.",
                symbol: "flame.fill"
            )
        ]
    }
}
