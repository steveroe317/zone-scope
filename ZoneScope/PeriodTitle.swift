//
//  PeriodTitle.swift
//  ZoneScope
//

import Foundation

/// The title for a day or week: relative when recent ("Today", "Yesterday", "This
/// Week", "Last Week"), otherwise a date ("Wed, Dec 9") or week range ("Nov 30 – Dec
/// 6"). Shared by the period cards, the Trends inspector and the Trends callout.
enum PeriodTitle {
    static func string(
        for date: Date,
        component: Calendar.Component,
        now: Date = .now,
        calendar: Calendar = .zoneScope
    ) -> String {
        var format = Date.FormatStyle.dateTime
        format.calendar = calendar
        format.timeZone = calendar.timeZone
        if component == .day {
            switch days(from: date, to: now, calendar: calendar) {
            case 0: return "Today"
            case 1: return "Yesterday"
            default: return date.formatted(format.weekday(.abbreviated).month(.abbreviated).day())
            }
        }
        let currentWeekStart = calendar.dateInterval(of: .weekOfYear, for: now)?.start ?? now
        // Calendar days / 7, not elapsed weeks: across a spring DST change, Monday to
        // Monday is 6 days 23 hours.
        switch Int((Double(days(from: date, to: currentWeekStart, calendar: calendar)) / 7).rounded()) {
        case 0: return "This Week"
        case 1: return "Last Week"
        default:
            let end = calendar.date(byAdding: .day, value: 6, to: date) ?? date
            let dayFormat = format.month(.abbreviated).day()
            return "\(date.formatted(dayFormat)) – \(end.formatted(dayFormat))"
        }
    }

    /// Calendar days from the day containing `start` to the day containing `end`.
    private static func days(from start: Date, to end: Date, calendar: Calendar) -> Int {
        calendar.dateComponents([.day], from: calendar.startOfDay(for: start), to: calendar.startOfDay(for: end)).day ?? 0
    }
}
