//
//  ZoneLayoutTests.swift
//  ZoneScopeTests
//

import SwiftUI
import Testing
@testable import ZoneScope

/// Covers the layout choice and how `DisplayMode` adapts to it.
struct ZoneLayoutTests {
    @Test func regularOnlyWhenBothSizeClassesAreRegular() {
        #expect(ZoneLayout(horizontal: .regular, vertical: .regular) == .regular)
        // iPhone Pro Max in landscape.
        #expect(ZoneLayout(horizontal: .regular, vertical: .compact) == .compact)
        // iPad Split View or Slide Over.
        #expect(ZoneLayout(horizontal: .compact, vertical: .regular) == .compact)
        #expect(ZoneLayout(horizontal: .compact, vertical: .compact) == .compact)
        #expect(ZoneLayout(horizontal: nil, vertical: nil) == .compact)
    }

    @Test func compactPickerShowsAllThreeModes() {
        #expect(DisplayMode.cases(for: .compact) == [.day, .week, .history])
        #expect(DisplayMode.allCases.map { $0.title(in: .compact) } == ["Day", "Week", "Trends"])
    }

    @Test func regularPickerShowsOverviewAndTrends() {
        #expect(DisplayMode.cases(for: .regular) == [.week, .history])
        #expect(DisplayMode.week.title(in: .regular) == "Overview")
        #expect(DisplayMode.history.title(in: .regular) == "Trends")
    }

    @Test func dayResolvesToOverviewOnlyWhenRegular() {
        #expect(DisplayMode.day.resolved(for: .regular) == .week)
        #expect(DisplayMode.day.resolved(for: .compact) == .day)
        #expect(DisplayMode.week.resolved(for: .regular) == .week)
        #expect(DisplayMode.history.resolved(for: .regular) == .history)
    }
}
