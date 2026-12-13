//
//  ShownCardTests.swift
//  ZoneScopeTests
//

import Foundation
import Testing
@testable import ZoneScope

/// Covers which card a Day/Week carousel's still header describes.
struct ShownCardTests {
    private let days: [DailyZoneData] = (1...5).map {
        DailyZoneData(dayStart: TestCalendar.date(2026, 12, $0), zoneMinutes: ZoneMinutes())
    }

    /// The carousel shows a slice of the history (leading empty days trimmed), so
    /// indexes are the slice's, not zero-based.
    private var cards: ArraySlice<DailyZoneData> { days[1...] }

    @Test func theScrolledToCardWins() {
        let index = cards.shownIndex(viewID: TestCalendar.date(2026, 12, 3), selection: TestCalendar.date(2026, 12, 4))
        #expect(index == 2)
    }

    @Test func theSelectionIsUsedBeforeTheScrollViewReportsACard() {
        #expect(cards.shownIndex(viewID: nil, selection: TestCalendar.date(2026, 12, 4)) == 3)
    }

    @Test func otherwiseTheNewestCardIsShown() {
        #expect(cards.shownIndex(viewID: nil, selection: nil) == 4)
        // A date outside the cards (e.g. a trimmed-off day) falls back too.
        #expect(cards.shownIndex(viewID: TestCalendar.date(2026, 12, 1), selection: nil) == 4)
    }

    @Test func noCardsShowNothing() {
        #expect(days[0..<0].shownIndex(viewID: nil, selection: nil) == nil)
    }
}
