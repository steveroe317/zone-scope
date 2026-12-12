//
//  ResolvedWorkout.swift
//  ZoneScope
//

import Foundation

/// A cached workout with its zone minutes resolved against the current heart-rate
/// parameters. Rebuilt on each recompute, which is what lets a max/resting HR change
/// cost a re-bucket instead of re-reading every workout from HealthKit.
struct ResolvedWorkout {
    let startDate: Date
    let zoneMinutes: ZoneMinutes
    /// Zone minutes bucketed by the clock hour they fell in, keyed by that hour's start
    /// date. Feeds the day card's per-hour chart.
    let hourlyZoneMinutes: [Date: ZoneMinutes]
}
