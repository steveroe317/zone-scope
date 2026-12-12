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
}
