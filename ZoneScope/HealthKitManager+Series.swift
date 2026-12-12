//
//  HealthKitManager+Series.swift
//  ZoneScope
//

import Foundation

/// Building the period series from resolved workouts. Pure functions of their inputs,
/// so the bucketing is unit-testable without HealthKit.
extension HealthKitManager {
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
}
