//
//  TrendWindowTests.swift
//  ZoneScopeTests
//

import Foundation
import Testing
@testable import ZoneScope

/// Covers how many Trends bars show at typical chart widths (screen width minus the
/// chart's 16 pt side padding).
struct TrendWindowTests {
    @Test func unmeasuredChartShowsTheMinimum() {
        #expect(TrendWindow.visibleBars(forWidth: 0, component: .day) == 12)
        #expect(TrendWindow.visibleBars(forWidth: 0, component: .weekOfYear) == 12)
    }

    @Test(arguments: [343.0, 370.0, 408.0])
    func iPhonesShowTwelveBars(width: Double) {
        #expect(TrendWindow.visibleBars(forWidth: width, component: .day) == 12)
        #expect(TrendWindow.visibleBars(forWidth: width, component: .weekOfYear) == 12)
    }

    @Test func iPadPortraitShowsMoreBars() {
        // iPad mini (744 pt) and iPad Pro 11" (834 pt) in portrait.
        #expect(TrendWindow.visibleBars(forWidth: 712, component: .day) == 22)
        #expect(TrendWindow.visibleBars(forWidth: 802, component: .weekOfYear) == 25)
    }

    @Test func wideScreensAreCapped() {
        // iPad Pro 11" (1210 pt) and 13" (1376 pt) in landscape.
        #expect(TrendWindow.visibleBars(forWidth: 1178, component: .day) == 28)
        #expect(TrendWindow.visibleBars(forWidth: 1344, component: .weekOfYear) == 26)
    }
}
