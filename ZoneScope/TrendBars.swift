//
//  TrendBars.swift
//  ZoneScope
//

import Foundation

/// A Trends series' bars, for placing the visible window: the bar unit, the first and
/// last bar starts, and the calendar to count them in. Counts in calendar units, so a
/// DST change can't shift a window.
struct TrendBars {
    let component: Calendar.Component
    /// The first and last bar starts.
    let bounds: ClosedRange<Date>
    let calendar: Calendar

    /// The leading-edge date of a window of `bars` bars whose last bar contains
    /// `lastBar`, kept within the series.
    func start(endingAt lastBar: Date, bars: Int) -> Date {
        let barStart = calendar.dateInterval(of: component, for: lastBar)?.start ?? lastBar
        let last = min(barStart, bounds.upperBound)
        let start = calendar.date(byAdding: component, value: -(bars - 1), to: last) ?? last
        return max(start, bounds.lowerBound)
    }

    /// The leading-edge date after the bar count changes from `oldBars` to `newBars`
    /// (first measurement, rotation, resize), keeping the window's right edge, and so
    /// its newest bar, where it was. A start part-way through a bar rounds to the
    /// nearest bar first.
    func start(keepingEndOf start: Date, from oldBars: Int, to newBars: Int) -> Date {
        let first = nearestBarStart(to: start)
        let last = calendar.date(byAdding: component, value: oldBars - 1, to: first) ?? first
        return self.start(endingAt: last, bars: newBars)
    }

    private func nearestBarStart(to date: Date) -> Date {
        guard let bar = calendar.dateInterval(of: component, for: date) else { return date }
        return date.timeIntervalSince(bar.start) > bar.duration / 2 ? bar.end : bar.start
    }
}
