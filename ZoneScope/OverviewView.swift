//
//  OverviewView.swift
//  ZoneScope
//

import SwiftUI

/// The iPad Overview: the selected day's week beside that day, side by side when the
/// window is wider than tall and stacked when taller. Both carousels follow one shared
/// selected day, so tapping a day in the week chart, swiping either card, or using the
/// previous/next buttons keeps them in step.
struct OverviewView<Week: View, Day: View>: View {
    private let week: Week
    private let day: Day

    init(@ViewBuilder week: () -> Week, @ViewBuilder day: () -> Day) {
        self.week = week()
        self.day = day()
    }

    var body: some View {
        AdaptiveSplitView {
            week
        } secondary: {
            day
        }
    }
}

#if DEBUG
#Preview("Overview", traits: .fixedLayout(width: 1180, height: 760)) {
    @Previewable @State var manager = HealthKitManager()
    @Previewable @State var selectedDay: Date?
    OverviewView {
        WeekCarousel(
            weeks: manager.weeklyHistory,
            maxHeartRate: 190,
            restingHeartRate: 60,
            visibleZones: Zone.all,
            weekdayAverages: manager.weekdayAverages,
            upperBound: 150,
            selection: nil,
            highlightedDay: selectedDay ?? .now,
            showsPagingButtons: true,
            onSelectDay: { selectedDay = $0 }
        )
    } day: {
        DayCarousel(
            days: manager.dailyHistory,
            maxHeartRate: 190,
            restingHeartRate: 60,
            visibleZones: Zone.all,
            hourlyAveragesByWeekday: manager.hourlyAveragesByWeekday,
            upperBound: 60,
            selection: $selectedDay,
            showsPagingButtons: true
        )
    }
    .task { manager.loadSampleData() }
}
#endif
