//
//  TrendBarsTests.swift
//  ZoneScopeTests
//

import Foundation
import Testing
@testable import ZoneScope

/// Covers placing the Trends window: opening on the newest bars, and keeping the right
/// edge when the bar count changes (rotation, resize).
struct TrendBarsTests {
    private let calendar = TestCalendar.calendar

    /// Daily bars from Jan 5 through Wednesday, Dec 9, 2026.
    private var days: TrendBars {
        TrendBars(
            component: .day,
            bounds: TestCalendar.date(2026, 1, 5)...TestCalendar.date(2026, 12, 9),
            calendar: calendar
        )
    }

    @Test func newestWindowEndsOnTheLastBar() {
        #expect(days.start(endingAt: TestCalendar.date(2026, 12, 9), bars: 12) == TestCalendar.date(2026, 11, 28))
    }

    @Test func moreBarsKeepTheSameNewestBar() {
        // 12 days ending Dec 9 → 28 days ending Dec 9 (portrait → landscape).
        let start = days.start(keepingEndOf: TestCalendar.date(2026, 11, 28), from: 12, to: 28)
        #expect(start == TestCalendar.date(2026, 11, 12))
    }

    @Test func fewerBarsKeepTheSameNewestBar() {
        // Scrolled back: 28 days ending Oct 31 → 12 days ending Oct 31.
        let start = days.start(keepingEndOf: TestCalendar.date(2026, 10, 4), from: 28, to: 12)
        #expect(start == TestCalendar.date(2026, 10, 20))
    }

    @Test func aStartPartWayThroughABarRoundsToTheNearestBar() {
        let late = days.start(keepingEndOf: TestCalendar.date(2026, 10, 3, hour: 20), from: 28, to: 12)
        #expect(late == TestCalendar.date(2026, 10, 20))
        let early = days.start(keepingEndOf: TestCalendar.date(2026, 10, 4, hour: 5), from: 28, to: 12)
        #expect(early == TestCalendar.date(2026, 10, 20))
    }

    @Test func windowIsClampedToTheData() {
        // Near the first bar, more bars can't start before the data.
        #expect(days.start(keepingEndOf: TestCalendar.date(2026, 1, 5), from: 12, to: 28) == TestCalendar.date(2026, 1, 5))
        // A right edge past the last bar is pulled back to it.
        #expect(days.start(endingAt: TestCalendar.date(2026, 12, 20), bars: 12) == TestCalendar.date(2026, 11, 28))
    }

    @Test func weeklyWindowsCountCalendarWeeksAcrossDST() {
        // Weekly bars (Mondays) through Dec 7, 2026; the windows cross the Nov 1 and
        // Mar 8 clock changes.
        let weeks = TrendBars(
            component: .weekOfYear,
            bounds: TestCalendar.date(2025, 12, 15)...TestCalendar.date(2026, 12, 7),
            calendar: calendar
        )
        #expect(weeks.start(endingAt: TestCalendar.date(2026, 12, 7), bars: 25) == TestCalendar.date(2026, 6, 22))
        // 26 weeks from Feb 2 end on Jul 27; 12 weeks ending Jul 27 start May 11.
        #expect(weeks.start(keepingEndOf: TestCalendar.date(2026, 2, 2), from: 26, to: 12) == TestCalendar.date(2026, 5, 11))
    }

    // MARK: Selection

    @Test func aTapFindsItsBar() {
        #expect(days.bar(containing: TestCalendar.date(2026, 10, 4, hour: 17)) == TestCalendar.date(2026, 10, 4))
        #expect(days.bar(containing: TestCalendar.date(2026, 12, 10, hour: 9)) == nil)
        #expect(days.bar(containing: TestCalendar.date(2026, 1, 4, hour: 9)) == nil)
    }

    @Test func aSelectedBarInViewDoesNotScroll() {
        let start = TestCalendar.date(2026, 11, 12)
        #expect(days.start(start, revealing: TestCalendar.date(2026, 11, 20), bars: 20) == start)
    }

    @Test func aSelectedBarPastTheRightEdgeBecomesTheLastBar() {
        // 28 days from Nov 12 narrow to 20: Dec 5 would be past the new right edge (Dec 1).
        let start = days.start(TestCalendar.date(2026, 11, 12), revealing: TestCalendar.date(2026, 12, 5), bars: 20)
        #expect(start == TestCalendar.date(2026, 11, 16))
    }

    @Test func aSelectedBarBeforeTheLeftEdgeBecomesTheFirstBar() {
        let start = days.start(TestCalendar.date(2026, 11, 12), revealing: TestCalendar.date(2026, 11, 2), bars: 20)
        #expect(start == TestCalendar.date(2026, 11, 2))
    }
}
