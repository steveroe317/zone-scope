//
//  TrendAxisLabelsTests.swift
//  ZoneScopeTests
//

import Foundation
import Testing
@testable import ZoneScope

/// Covers which Trends bars are labeled and which labels show the month.
struct TrendAxisLabelsTests {
    private let calendar = TestCalendar.calendar

    private func days(from start: Date, count: Int) -> [Date] {
        (0..<count).compactMap { calendar.date(byAdding: .day, value: $0, to: start) }
    }

    @Test func everyBarIsLabeledAtStrideOne() {
        let dates = days(from: TestCalendar.date(2026, 11, 25), count: 10)
        let labels = TrendAxisLabels(barStarts: dates, component: .day, stride: 1, calendar: calendar)
        #expect(dates.allSatisfy { labels.label(for: $0) != nil })
    }

    @Test func strideTwoLabelsEveryOtherBar() {
        let dates = days(from: TestCalendar.date(2026, 11, 25), count: 6)
        let labels = TrendAxisLabels(barStarts: dates, component: .day, stride: 2, calendar: calendar)
        #expect(dates.map { labels.label(for: $0) != nil } == [true, false, true, false, true, false])
    }

    @Test func dailyMonthShowsOnThe1st11thAnd21st() {
        let dates = days(from: TestCalendar.date(2026, 11, 28), count: 25) // Nov 28 – Dec 22
        let labels = TrendAxisLabels(barStarts: dates, component: .day, stride: 1, calendar: calendar)
        let monthDays = dates.filter { labels.label(for: $0)?.showsMonth == true }
            .map { calendar.component(.day, from: $0) }
        // Each 1st/11th/21st segment. Nov 28 is in the same segment as the bar before
        // it (Nov 27, even though that's outside the series), so it shows no month.
        #expect(monthDays == [1, 11, 21])
    }

    @Test func thinnedDailyLabelsMoveTheMonthToTheNextLabeledDay() {
        // Labels on Nov 28, 30, Dec 2 …: the 1st isn't labeled, so Dec 2 shows "Dec".
        let dates = days(from: TestCalendar.date(2026, 11, 28), count: 8)
        let labels = TrendAxisLabels(barStarts: dates, component: .day, stride: 2, calendar: calendar)
        #expect(labels.label(for: TestCalendar.date(2026, 12, 2))?.showsMonth == true)
        #expect(labels.label(for: TestCalendar.date(2026, 11, 30))?.showsMonth == false)
    }

    @Test func weeklyMonthShowsOnTheFirstWeekOfEachMonth() {
        let mondays = (0..<6).compactMap {
            calendar.date(byAdding: .weekOfYear, value: $0, to: TestCalendar.date(2026, 11, 16))
        } // Nov 16, 23, 30, Dec 7, 14, 21
        let labels = TrendAxisLabels(barStarts: mondays, component: .weekOfYear, stride: 1, calendar: calendar)
        // Only Dec 7 starts a new month relative to the week before it.
        #expect(mondays.map { labels.label(for: $0)?.showsMonth } == [false, false, false, true, false, false])
    }

    @Test func lookupMatchesAnyTimeWithinTheBar() {
        // Axis marks may not land exactly on a bar start (e.g. weekly marks across DST).
        let mondays = [TestCalendar.date(2026, 11, 30), TestCalendar.date(2026, 12, 7)]
        let labels = TrendAxisLabels(barStarts: mondays, component: .weekOfYear, stride: 1, calendar: calendar)
        #expect(labels.label(for: TestCalendar.date(2026, 12, 9, hour: 13)) != nil)
    }
}
