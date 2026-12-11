//
//  NoDataStateTests.swift
//  ZoneScopeTests
//

import Foundation
import Testing
@testable import ZoneScope

/// Covers the logic behind the first-run "No Heart-Rate Workouts" state: detecting a
/// series with no workout data, and refetching on foreground while there is none.
struct NoDataStateTests {
    private let start = Date(timeIntervalSinceReferenceDate: 0)

    // MARK: containsWorkoutData

    @Test func emptySeriesHasNoWorkoutData() {
        let series: [WeeklyZoneData] = []
        #expect(!series.containsWorkoutData)
    }

    @Test func seriesOfEmptyBucketsHasNoWorkoutData() {
        let series = (0..<52).map { week in
            WeeklyZoneData(weekStart: start.addingTimeInterval(Double(week) * 7 * 86_400), zoneMinutes: ZoneMinutes())
        }
        #expect(!series.containsWorkoutData)
    }

    @Test func oneNonEmptyPeriodCountsAsWorkoutData() {
        let series = [
            DailyZoneData(dayStart: start, zoneMinutes: ZoneMinutes()),
            DailyZoneData(dayStart: start.addingTimeInterval(86_400), zoneMinutes: ZoneMinutes(zone1: 0.5))
        ]
        #expect(series.containsWorkoutData)
    }

    // MARK: shouldRefreshOnForeground

    @Test func neverRefreshesBeforeTheFirstFetch() {
        #expect(!HealthKitManager.shouldRefreshOnForeground(lastFetchDate: nil, hasWorkoutData: false, now: start))
        #expect(!HealthKitManager.shouldRefreshOnForeground(lastFetchDate: nil, hasWorkoutData: true, now: start))
    }

    @Test func alwaysRefreshesWhileThereIsNoWorkoutData() {
        let justFetched = start.addingTimeInterval(1)
        #expect(HealthKitManager.shouldRefreshOnForeground(lastFetchDate: start, hasWorkoutData: false, now: justFetched))
    }

    @Test func throttlesRefreshesWhenThereIsWorkoutData() {
        let interval = HealthKitManager.foregroundRefreshInterval
        #expect(!HealthKitManager.shouldRefreshOnForeground(
            lastFetchDate: start, hasWorkoutData: true, now: start.addingTimeInterval(interval)
        ))
        #expect(HealthKitManager.shouldRefreshOnForeground(
            lastFetchDate: start, hasWorkoutData: true, now: start.addingTimeInterval(interval + 1)
        ))
    }
}
