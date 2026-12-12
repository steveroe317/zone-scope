//
//  TestCalendar.swift
//  ZoneScopeTests
//

import Foundation

/// A fixed Monday-first Gregorian calendar in New York (which observes DST), so date
/// tests don't depend on the machine's locale or time zone.
enum TestCalendar {
    static let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "America/New_York") ?? .gmt
        calendar.firstWeekday = 2
        return calendar
    }()

    /// Midnight (or `hour`) on the given day in the test calendar.
    static func date(_ year: Int, _ month: Int, _ day: Int, hour: Int = 0) -> Date {
        calendar.date(from: DateComponents(year: year, month: month, day: day, hour: hour)) ?? .distantPast
    }
}
