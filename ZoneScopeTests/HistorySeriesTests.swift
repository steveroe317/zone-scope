//
//  HistorySeriesTests.swift
//  ZoneScopeTests
//

import Foundation
import Testing
@testable import ZoneScope

/// Covers the daily and weekly series built from resolved workouts, and the leading
/// trim the carousels apply to them.
struct HistorySeriesTests {
    private let calendar = TestCalendar.calendar
    /// A Wednesday afternoon.
    private let now = TestCalendar.date(2026, 12, 9, hour: 15)

    private func workout(on date: Date, minutes: Double = 30) -> ResolvedWorkout {
        let hourStart = calendar.dateInterval(of: .hour, for: date)?.start ?? date
        let zones = ZoneMinutes(zone1: minutes, zone2: 0, zone3: 0, zone4: 0, zone5: 0)
        return ResolvedWorkout(startDate: date, zoneMinutes: zones, hourlyZoneMinutes: [hourStart: zones])
    }

    @Test func dailySeriesSpansTheSameWindowAsTheWeeklySeries() throws {
        let start = HealthKitManager.historyStartDate(now: now, calendar: calendar)
        let weeks = HealthKitManager.weeklyHistory(from: [], start: start, now: now, calendar: calendar)
        let days = HealthKitManager.dailyHistory(from: [], start: start, now: now, calendar: calendar)

        #expect(weeks.count == HealthKitManager.historyWeeks)
        #expect(days.first?.date == weeks.first?.date)
        #expect(days.last?.date == calendar.startOfDay(for: now))
        // 51 full weeks plus Monday–Wednesday of the current week.
        #expect(days.count == (HealthKitManager.historyWeeks - 1) * 7 + 3)
        #expect(try #require(days.first).hours.count == 24)
    }

    @Test func dailySeriesBucketsWorkoutsIntoDaysAndHours() throws {
        let start = HealthKitManager.historyStartDate(now: now, calendar: calendar)
        // A workout 300 days ago, older than the previous 90-day daily window.
        let old = try #require(calendar.date(byAdding: .day, value: -300, to: now))
        let days = HealthKitManager.dailyHistory(
            from: [workout(on: old, minutes: 45)], start: start, now: now, calendar: calendar
        )
        let day = try #require(days.first { $0.date == calendar.startOfDay(for: old) })
        #expect(day.zoneMinutes.total == 45)
        #expect(day.hours.map(\.zoneMinutes.total).reduce(0, +) == 45)
    }

    @Test func dailySeriesHasOneEntryPerDayAcrossDST() {
        // US DST ends Sunday, Nov 1, 2026: that day has 25 hours.
        let start = TestCalendar.date(2026, 10, 26)
        let end = TestCalendar.date(2026, 11, 3, hour: 12)
        let days = HealthKitManager.dailyHistory(from: [], start: start, now: end, calendar: calendar)
        #expect(days.count == 9)
        #expect(days.map(\.date) == (0..<9).compactMap { calendar.date(byAdding: .day, value: $0, to: start) })
    }

    @Test func trimStartsAtFirstDataWithoutAlignment() {
        let start = TestCalendar.date(2026, 11, 2) // Monday
        let firstWorkout = TestCalendar.date(2026, 11, 12, hour: 7) // Thursday
        let days = HealthKitManager.dailyHistory(
            from: [workout(on: firstWorkout)], start: start, now: now, calendar: calendar
        )
        #expect(days.trimmedToFirstData(calendar: calendar).first?.date == calendar.startOfDay(for: firstWorkout))
    }

    @Test func trimAlignedToWeekStartsOnThatWeeksMonday() {
        let start = TestCalendar.date(2026, 11, 2)
        let firstWorkout = TestCalendar.date(2026, 11, 12, hour: 7) // Thursday
        let days = HealthKitManager.dailyHistory(
            from: [workout(on: firstWorkout)], start: start, now: now, calendar: calendar
        )
        let trimmed = days.trimmedToFirstData(alignedTo: .weekOfYear, calendar: calendar)
        #expect(trimmed.first?.date == TestCalendar.date(2026, 11, 9))
        #expect(trimmed.last?.date == calendar.startOfDay(for: now))
    }

    @Test func trimWithNoDataKeepsOnlyTheCurrentPeriod() {
        let start = TestCalendar.date(2026, 11, 2)
        let days = HealthKitManager.dailyHistory(from: [], start: start, now: now, calendar: calendar)
        let trimmed = days.trimmedToFirstData(alignedTo: .weekOfYear, calendar: calendar)
        #expect(trimmed.map(\.date) == [calendar.startOfDay(for: now)])
    }

    @Test func trimOfAnEmptySeriesIsEmpty() {
        #expect([DailyZoneData]().trimmedToFirstData(alignedTo: .weekOfYear, calendar: calendar).isEmpty)
    }

    @Test func periodContainingFindsTheBarATapLandsOn() throws {
        let start = TestCalendar.date(2026, 11, 30) // Monday
        let days = HealthKitManager.dailyHistory(from: [], start: start, now: now, calendar: calendar)
        // A tap's x-value lands somewhere inside the bar's day.
        let tap = TestCalendar.date(2026, 12, 2, hour: 17)
        let day = try #require(days.period(containing: tap, component: .day, calendar: calendar))
        #expect(day.date == TestCalendar.date(2026, 12, 2))
        // Outside the series (after today): no bar.
        #expect(days.period(containing: TestCalendar.date(2026, 12, 12), component: .day, calendar: calendar) == nil)
    }
}
