//
//  TrendScrollAnchor.swift
//  ZoneScope
//

import Foundation

/// The Trends chart's leading-edge date. Swift Charts writes it on every scroll frame,
/// so it is a plain reference type on purpose, **not** `@Observable` or `@State`
/// storage: those writes then cost nothing instead of invalidating and rebuilding the
/// whole chart each frame. The chart reads it when it is (re)created.
final class TrendScrollAnchor {
    var start: Date

    init(start: Date) {
        self.start = start
    }
}
