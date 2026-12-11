//
//  Sequence+ZoneHistoryPoint.swift
//  ZoneScope
//

import Foundation

extension Sequence where Element: ZoneHistoryPoint {
    /// Whether any period in the series has heart-rate zone minutes. A series of empty
    /// buckets (the shape published when Health has no usable workouts) returns `false`.
    var containsWorkoutData: Bool {
        contains { $0.zoneMinutes.total > 0 }
    }
}
