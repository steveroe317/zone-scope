//
//  TrendAxisLabels.swift
//  ZoneScope
//

import Foundation

/// Which Trends bars get a date label, and which of those also show the month,
/// worked out once per chart instead of with calendar math in every axis-mark closure.
///
/// Every `stride`-th bar is labeled. The month name shows on the first labeled bar of
/// each *label period*: the calendar month for weekly bars, while daily bars split the
/// month at the 1st, 11th and 21st, so a month name is always on screen (and moves to
/// the next labeled day when thinning skips one of those days).
struct TrendAxisLabels {
    struct Label: Equatable {
        let showsMonth: Bool
    }

    private let labels: [Date: Label]
    private let component: Calendar.Component
    private let calendar: Calendar

    /// `barStarts` is the series' contiguous bar start dates, oldest first.
    init(barStarts: [Date], component: Calendar.Component, stride: Int, calendar: Calendar) {
        self.component = component
        self.calendar = calendar
        let stride = max(1, stride)
        var labels: [Date: Label] = [:]
        for (index, date) in barStarts.enumerated() where index % stride == 0 {
            let previous = calendar.date(byAdding: component, value: -stride, to: date)
            let showsMonth = previous.map {
                Self.period(of: $0, component: component, calendar: calendar)
                    != Self.period(of: date, component: component, calendar: calendar)
            } ?? true
            labels[date] = Label(showsMonth: showsMonth)
        }
        self.labels = labels
    }

    /// The label for the bar containing `date`, or `nil` when that bar is unlabeled.
    func label(for date: Date) -> Label? {
        guard let barStart = calendar.dateInterval(of: component, for: date)?.start else { return nil }
        return labels[barStart]
    }

    private static func period(of date: Date, component: Calendar.Component, calendar: Calendar) -> [Int] {
        let parts = calendar.dateComponents([.year, .month, .day], from: date)
        let segment = component == .day ? min(2, ((parts.day ?? 1) - 1) / 10) : 0
        return [parts.year ?? 0, parts.month ?? 0, segment]
    }
}
