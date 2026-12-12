//
//  DaySelectionTests.swift
//  ZoneScopeTests
//

import Foundation
import Testing
@testable import ZoneScope

/// Covers the shared selected day: clamping, week paging that keeps the weekday, and
/// week derivation across month, year and DST boundaries.
struct DaySelectionTests {
    private let calendar = TestCalendar.calendar
    /// From Monday, Jan 5, 2026 through today, Wednesday, Dec 9, 2026.
    private let bounds = TestCalendar.date(2026, 1, 5)...TestCalendar.date(2026, 12, 9)

    private func selection(_ day: Date) -> DaySelection {
        DaySelection(day: day, bounds: bounds, calendar: calendar)
    }

    @Test func selectingNormalizesToTheStartOfTheDay() {
        let selected = selection(TestCalendar.date(2026, 6, 10, hour: 18))
        #expect(selected.day == TestCalendar.date(2026, 6, 10))
    }

    @Test func selectionIsClampedToBounds() {
        #expect(selection(TestCalendar.date(2026, 12, 25)).day == TestCalendar.date(2026, 12, 9))
        #expect(selection(TestCalendar.date(2025, 12, 1)).day == TestCalendar.date(2026, 1, 5))
    }

    @Test func weekStartIsTheMonday() {
        // Sunday belongs to the week that started the previous Monday.
        #expect(selection(TestCalendar.date(2026, 6, 14)).weekStart == TestCalendar.date(2026, 6, 8))
        #expect(selection(TestCalendar.date(2026, 6, 8)).weekStart == TestCalendar.date(2026, 6, 8))
    }

    @Test func movingWeeksKeepsTheWeekday() {
        var selected = selection(TestCalendar.date(2026, 11, 18)) // Wednesday
        selected.moveWeek(by: -1)
        #expect(selected.day == TestCalendar.date(2026, 11, 11))
        selected.moveWeek(by: -2)
        #expect(selected.day == TestCalendar.date(2026, 10, 28))
    }

    @Test func movingIntoTheCurrentWeekClampsToToday() {
        var selected = selection(TestCalendar.date(2026, 12, 4)) // last Friday
        selected.moveWeek(by: 1) // Friday Dec 11 is in the future
        #expect(selected.day == TestCalendar.date(2026, 12, 9))
    }

    @Test func movingPastTheFirstWeekClampsToItsMonday() {
        var selected = selection(TestCalendar.date(2026, 1, 8)) // Thursday of the first week
        selected.moveWeek(by: -1)
        #expect(selected.day == TestCalendar.date(2026, 1, 5))
    }

    @Test func movingWeeksAcrossDSTKeepsMidnight() {
        var selected = selection(TestCalendar.date(2026, 10, 28)) // Wednesday before DST ends
        selected.moveWeek(by: 1)
        #expect(selected.day == TestCalendar.date(2026, 11, 4))
        selected.moveWeek(by: -1)
        #expect(selected.day == TestCalendar.date(2026, 10, 28))
    }

    @Test func movingDaysCrossesWeekBoundaries() {
        var selected = selection(TestCalendar.date(2026, 6, 8)) // Monday
        selected.moveDay(by: -1)
        #expect(selected.day == TestCalendar.date(2026, 6, 7))
        #expect(selected.weekStart == TestCalendar.date(2026, 6, 1))
    }

    @Test func weekStartSpansAYearBoundary() {
        // Friday, Jan 1, 2027's week starts Monday, Dec 28, 2026.
        let selected = DaySelection(
            day: TestCalendar.date(2027, 1, 1),
            bounds: TestCalendar.date(2026, 12, 1)...TestCalendar.date(2027, 1, 6),
            calendar: calendar
        )
        #expect(selected.weekStart == TestCalendar.date(2026, 12, 28))
    }

    @Test func updatingBoundsReclampsTheSelection() {
        var selected = selection(TestCalendar.date(2026, 12, 9))
        selected.updateBounds(TestCalendar.date(2026, 1, 5)...TestCalendar.date(2026, 12, 1))
        #expect(selected.day == TestCalendar.date(2026, 12, 1))
    }

    @Test func selectingAWeekKeepsTheWeekday() {
        var selected = selection(TestCalendar.date(2026, 11, 19)) // Thursday
        selected.selectWeek(startingOn: TestCalendar.date(2026, 10, 5))
        #expect(selected.day == TestCalendar.date(2026, 10, 8))
    }

    @Test func selectingAWeekAcrossSpringDSTMovesOneWeek() {
        // US DST starts Sunday, Mar 8, 2026: Monday Mar 2 to Monday Mar 9 is 6 days 23 h.
        var selected = selection(TestCalendar.date(2026, 3, 4)) // Wednesday
        selected.selectWeek(startingOn: TestCalendar.date(2026, 3, 9))
        #expect(selected.day == TestCalendar.date(2026, 3, 11))
        selected.selectWeek(startingOn: TestCalendar.date(2026, 3, 2))
        #expect(selected.day == TestCalendar.date(2026, 3, 4))
    }

    @Test func selectingTheCurrentWeekClampsToToday() {
        var selected = selection(TestCalendar.date(2026, 11, 27)) // a Friday
        selected.selectWeek(startingOn: TestCalendar.date(2026, 12, 7))
        #expect(selected.day == TestCalendar.date(2026, 12, 9))
    }

    @Test func canSelectOnlyDaysWithCards() {
        let selected = selection(TestCalendar.date(2026, 6, 10))
        #expect(selected.canSelect(TestCalendar.date(2026, 12, 9, hour: 20)))
        #expect(selected.canSelect(TestCalendar.date(2026, 1, 5)))
        #expect(!selected.canSelect(TestCalendar.date(2026, 12, 10)))
        #expect(!selected.canSelect(TestCalendar.date(2026, 1, 4)))
    }
}
