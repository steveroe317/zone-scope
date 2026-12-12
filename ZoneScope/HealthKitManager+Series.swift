//
//  HealthKitManager+Series.swift
//  ZoneScope
//

import Foundation

/// Building the period series from resolved workouts. Pure functions of their inputs,
/// so the bucketing is unit-testable without HealthKit.
extension HealthKitManager {
    /// Rebuilds and publishes every derived series (weekly, daily, and the card charts'
    /// averages) from workouts resolved against the current heart-rate parameters.
    func publishSeries(from resolved: [ResolvedWorkout], now: Date) {
        let calendar = Calendar.zoneScope
        let start = Self.historyStartDate(now: now, calendar: calendar)
        weeklyHistory = Self.weeklyHistory(from: resolved, start: start, now: now, calendar: calendar)
        dailyHistory = Self.dailyHistory(from: resolved, start: start, now: now, calendar: calendar)
        let averages = Self.averages(from: resolved, now: now, calendar: calendar)
        weekdayAverages = averages.weekday
        hourlyAveragesByWeekday = averages.hourly
    }

    /// Buckets resolved workouts into contiguous calendar weeks from the week starting
    /// `start` through the week containing `now`, including empty weeks so the timeline
    /// has no gaps.
    static func weeklyHistory(
        from resolved: [ResolvedWorkout],
        start: Date,
        now: Date,
        calendar: Calendar
    ) -> [WeeklyZoneData] {
        // Number of week buckets from the history start through the current week.
        let weekSpan = calendar.dateComponents([.weekOfYear], from: start, to: now).weekOfYear ?? 0
        let weekStarts: [Date] = (0...max(0, weekSpan)).compactMap {
            calendar.date(byAdding: .weekOfYear, value: $0, to: start)
        }

        var buckets: [Date: ZoneMinutes] = Dictionary(uniqueKeysWithValues: weekStarts.map { ($0, ZoneMinutes()) })
        var dayBuckets: [Date: ZoneMinutes] = [:]
        for entry in resolved {
            if let weekStart = calendar.dateInterval(of: .weekOfYear, for: entry.startDate)?.start,
               buckets[weekStart] != nil {
                buckets[weekStart]? += entry.zoneMinutes
            }
            dayBuckets[calendar.startOfDay(for: entry.startDate), default: ZoneMinutes()] += entry.zoneMinutes
        }

        return weekStarts.map { weekStart in
            let days = (0..<7).compactMap { offset -> DailyZoneData? in
                guard let dayStart = calendar.date(byAdding: .day, value: offset, to: weekStart) else { return nil }
                return DailyZoneData(dayStart: dayStart, zoneMinutes: dayBuckets[dayStart] ?? ZoneMinutes())
            }
            return WeeklyZoneData(weekStart: weekStart, zoneMinutes: buckets[weekStart] ?? ZoneMinutes(), days: days)
        }
    }

    /// Buckets resolved workouts into contiguous calendar days from `start` (the history
    /// window's first Monday, the same start as the weekly series) through the day
    /// containing `now`, including empty days so the timeline has no gaps.
    static func dailyHistory(
        from resolved: [ResolvedWorkout],
        start: Date,
        now: Date,
        calendar: Calendar
    ) -> [DailyZoneData] {
        let firstDay = calendar.startOfDay(for: start)
        let dayCount = calendar.dateComponents([.day], from: firstDay, to: calendar.startOfDay(for: now)).day ?? 0
        let dayStarts: [Date] = (0...max(0, dayCount)).compactMap {
            calendar.date(byAdding: .day, value: $0, to: firstDay)
        }

        var buckets: [Date: ZoneMinutes] = Dictionary(uniqueKeysWithValues: dayStarts.map { ($0, ZoneMinutes()) })
        var hourBuckets: [Date: ZoneMinutes] = [:]
        for entry in resolved {
            let dayStart = calendar.startOfDay(for: entry.startDate)
            if buckets[dayStart] != nil {
                buckets[dayStart]? += entry.zoneMinutes
            }
            for (hourStart, minutes) in entry.hourlyZoneMinutes {
                hourBuckets[hourStart, default: ZoneMinutes()] += minutes
            }
        }

        return dayStarts.map { dayStart in
            let hours = (0..<24).compactMap { hour -> HourlyZoneData? in
                guard let hourStart = calendar.date(byAdding: .hour, value: hour, to: dayStart) else { return nil }
                return HourlyZoneData(hourStart: hourStart, zoneMinutes: hourBuckets[hourStart] ?? ZoneMinutes())
            }
            return DailyZoneData(dayStart: dayStart, zoneMinutes: buckets[dayStart] ?? ZoneMinutes(), hours: hours)
        }
    }

    /// Averages zone minutes per weekday, and per hour within each weekday, over the
    /// `averageWeeks` most recent *complete* weeks — the current partial week is excluded
    /// so it can't dilute the averages. Rest days count as zero (the divisor is always
    /// the full week count), giving a true "average Monday" that active days exceed.
    static func averages(
        from resolved: [ResolvedWorkout],
        now: Date,
        calendar: Calendar
    ) -> (weekday: [ZoneMinutes], hourly: [[ZoneMinutes]]) {
        let windowEnd = calendar.dateInterval(of: .weekOfYear, for: now)?.start ?? now
        let windowStart = calendar.date(byAdding: .weekOfYear, value: -Self.averageWeeks, to: windowEnd) ?? windowEnd

        var weekdaySums = [ZoneMinutes](repeating: ZoneMinutes(), count: 7)
        var hourlySums = [[ZoneMinutes]](repeating: [ZoneMinutes](repeating: ZoneMinutes(), count: 24), count: 7)

        for entry in resolved where entry.startDate >= windowStart && entry.startDate < windowEnd {
            weekdaySums[calendar.mondayFirstIndex(for: entry.startDate)] += entry.zoneMinutes
            for (hourStart, minutes) in entry.hourlyZoneMinutes {
                let weekday = calendar.mondayFirstIndex(for: hourStart)
                let hour = calendar.component(.hour, from: hourStart)
                hourlySums[weekday][hour] += minutes
            }
        }

        let factor = 1 / Double(Self.averageWeeks)
        return (
            weekdaySums.map { $0.scaled(by: factor) },
            hourlySums.map { $0.map { $0.scaled(by: factor) } }
        )
    }
}
