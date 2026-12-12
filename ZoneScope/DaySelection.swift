//
//  DaySelection.swift
//  ZoneScope
//

import Foundation

/// The one selected day shared by the Day and Week views, so drilling from a week into
/// a day, paging either carousel, or switching modes keeps the user's place.
///
/// Always a day start inside `bounds`, which runs from the first day with a card (the
/// Monday of the first week with data) through today, so a future day or a day without
/// a card can never be selected.
struct DaySelection: Equatable {
    private(set) var day: Date
    private(set) var bounds: ClosedRange<Date>
    private let calendar: Calendar

    /// Selects `day` (clamped to `bounds`).
    init(day: Date, bounds: ClosedRange<Date>, calendar: Calendar = .zoneScope) {
        self.calendar = calendar
        self.bounds = calendar.startOfDay(for: bounds.lowerBound)...calendar.startOfDay(for: bounds.upperBound)
        self.day = bounds.lowerBound
        select(day)
    }

    /// The start (Monday) of the week containing the selected day.
    var weekStart: Date {
        calendar.dateInterval(of: .weekOfYear, for: day)?.start ?? day
    }

    /// Selects the day containing `date`, clamped to `bounds`.
    mutating func select(_ date: Date) {
        day = calendar.startOfDay(for: date).clamped(to: bounds)
    }

    /// Moves by whole weeks, keeping the weekday unless that would leave `bounds` (e.g.
    /// a day after today in the current week), in which case the nearest bound is used.
    mutating func moveWeek(by weeks: Int) {
        select(calendar.date(byAdding: .weekOfYear, value: weeks, to: day) ?? day)
    }

    /// Moves by whole days, clamped to `bounds`.
    mutating func moveDay(by days: Int) {
        select(calendar.date(byAdding: .day, value: days, to: day) ?? day)
    }

    /// Replaces the bounds (e.g. after new data arrives or the day rolls over) and
    /// re-clamps the selection.
    mutating func updateBounds(_ newBounds: ClosedRange<Date>) {
        bounds = calendar.startOfDay(for: newBounds.lowerBound)...calendar.startOfDay(for: newBounds.upperBound)
        select(day)
    }

    /// The selectable range for a daily series: the days that have cards (see
    /// `trimmedToFirstData(alignedTo:)`), or `nil` for an empty series.
    static func bounds(for dailyHistory: [DailyZoneData]) -> ClosedRange<Date>? {
        let cards = dailyHistory.trimmedToFirstData(alignedTo: .weekOfYear)
        guard let first = cards.first?.date, let last = cards.last?.date else { return nil }
        return first...last
    }
}

private extension Comparable {
    func clamped(to range: ClosedRange<Self>) -> Self {
        Swift.min(Swift.max(self, range.lowerBound), range.upperBound)
    }
}
