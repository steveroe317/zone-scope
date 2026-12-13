//
//  Array+ZoneHistoryPoint.swift
//  ZoneScope
//

import Foundation

extension Array where Element: ZoneHistoryPoint {
    /// The series from its first period with data through the current (last) period, so
    /// a carousel never pages through empty history before the first workout. With no
    /// data at all, only the current period remains.
    ///
    /// When `alignedTo` is given (e.g. `.weekOfYear` for days), the start moves back to
    /// the beginning of the period containing the first data, so every day in the first
    /// week's chart also has a day card.
    func trimmedToFirstData(
        alignedTo component: Calendar.Component? = nil,
        calendar: Calendar = .zoneScope
    ) -> ArraySlice<Element> {
        guard let firstData = firstIndex(where: { $0.zoneMinutes.total > 0 }) else {
            // No data anywhere: only the current period, never aligned back.
            return isEmpty ? self[...] : self[(endIndex - 1)...]
        }
        guard let component,
              let periodStart = calendar.dateInterval(of: component, for: self[firstData].date)?.start,
              let alignedStart = firstIndex(where: { $0.date >= periodStart }) else {
            return self[firstData...]
        }
        return self[Swift.min(alignedStart, firstData)...]
    }

    /// The period whose `component` interval contains `date`, e.g. the day bar a tap
    /// at that x-position landed on. `nil` if no period in the series contains it.
    func period(
        containing date: Date,
        component: Calendar.Component,
        calendar: Calendar = .zoneScope
    ) -> Element? {
        guard let start = calendar.dateInterval(of: component, for: date)?.start else { return nil }
        return first { $0.date == start }
    }
}

extension ArraySlice where Element: ZoneHistoryPoint {
    /// The index of the card a carousel shows: the scroll view's current card
    /// (`viewID`), else the selected period, else the newest card. `nil` only when
    /// there are no cards.
    func shownIndex(viewID: Date?, selection: Date?) -> Index? {
        for date in [viewID, selection].compactMap({ $0 }) {
            if let index = firstIndex(where: { $0.date == date }) { return index }
        }
        return isEmpty ? nil : endIndex - 1
    }
}
