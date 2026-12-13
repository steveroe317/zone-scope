//
//  PeriodTitleTests.swift
//  ZoneScopeTests
//

import Foundation
import Testing
@testable import ZoneScope

/// Covers the relative and absolute titles for days and weeks.
struct PeriodTitleTests {
    private let calendar = TestCalendar.calendar
    /// Wednesday afternoon, Dec 9, 2026.
    private let now = TestCalendar.date(2026, 12, 9, hour: 15)

    private func title(_ date: Date, _ component: Calendar.Component, now: Date? = nil) -> String {
        PeriodTitle.string(for: date, component: component, now: now ?? self.now, calendar: calendar)
    }

    @Test func recentDaysAreRelative() {
        #expect(title(TestCalendar.date(2026, 12, 9), .day) == "Today")
        #expect(title(TestCalendar.date(2026, 12, 8), .day) == "Yesterday")
    }

    @Test func olderDaysShowTheirDate() {
        let older = title(TestCalendar.date(2026, 12, 7), .day)
        #expect(older != "Today" && older != "Yesterday")
        #expect(older.contains("7"))
    }

    @Test func recentWeeksAreRelative() {
        #expect(title(TestCalendar.date(2026, 12, 7), .weekOfYear) == "This Week")
        #expect(title(TestCalendar.date(2026, 11, 30), .weekOfYear) == "Last Week")
    }

    @Test func olderWeeksShowTheirRange() {
        let range = title(TestCalendar.date(2026, 11, 23), .weekOfYear)
        #expect(range.contains("–") && range.contains("23") && range.contains("29"))
    }

    @Test func weekRangeSpansAYearBoundary() {
        let range = title(TestCalendar.date(2025, 12, 29), .weekOfYear, now: TestCalendar.date(2026, 1, 20))
        #expect(range.contains("29") && range.contains("4"))
    }

    @Test func lastWeekIsRightAfterSpringDST() {
        // US DST starts Sunday, Mar 8, 2026: Monday Mar 2 to Monday Mar 9 is 6 days 23 h.
        let tuesday = TestCalendar.date(2026, 3, 10, hour: 9)
        #expect(title(TestCalendar.date(2026, 3, 2), .weekOfYear, now: tuesday) == "Last Week")
        #expect(title(TestCalendar.date(2026, 3, 9), .weekOfYear, now: tuesday) == "This Week")
    }

    @Test func yesterdayIsRightAfterSpringDST() {
        // Sunday, Mar 8 has 23 hours.
        #expect(title(TestCalendar.date(2026, 3, 8), .day, now: TestCalendar.date(2026, 3, 9, hour: 1)) == "Yesterday")
    }
}
