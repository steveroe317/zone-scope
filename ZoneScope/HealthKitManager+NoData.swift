//
//  HealthKitManager+NoData.swift
//  ZoneScope
//

import Foundation

/// Support for the first-run "No Heart-Rate Workouts" state (`NoHealthDataView`).
extension HealthKitManager {
    /// Whether any period in the history window has heart-rate zone minutes. `false`
    /// means Health access was denied or there are no heart-rate workouts; HealthKit
    /// doesn't say which, so the UI explains both.
    var hasWorkoutData: Bool {
        weeklyHistory.containsWorkoutData
    }

    /// How long a fetch stays fresh before returning to the foreground refetches.
    static let foregroundRefreshInterval: TimeInterval = 15 * 60

    /// Whether returning to the foreground should refetch. Normally only once the last
    /// fetch is older than `foregroundRefreshInterval`; with no workout data yet, every
    /// time, because the user may just have granted access in Settings (which HealthKit
    /// doesn't report) and the fetch is cheap with nothing cached. Never while the first
    /// fetch hasn't started (`lastFetchDate == nil`).
    static func shouldRefreshOnForeground(lastFetchDate: Date?, hasWorkoutData: Bool, now: Date) -> Bool {
        guard let lastFetchDate else { return false }
        return !hasWorkoutData || now.timeIntervalSince(lastFetchDate) > foregroundRefreshInterval
    }
}
