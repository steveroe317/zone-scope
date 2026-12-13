//
//  ModeContentView.swift
//  ZoneScope
//

import SwiftUI

/// The screen for the chosen mode once there is workout data: Trends, the Day or Week
/// carousel (iPhone), or the Overview (iPad). `ContentView` owns the state (the mode,
/// the shared selected day) and passes it in, with the actions that change it.
struct ModeContentView: View {
    let healthKit: HealthKitManager
    /// The mode to show, already resolved for the layout (`DisplayMode.resolved(for:)`).
    let mode: DisplayMode
    let layout: ZoneLayout
    let visibleZones: [Zone]
    let trendGranularity: TrendGranularity
    /// The day the Overview's week chart marks.
    let highlightedDay: Date?
    /// The Day carousel's position: the selected day.
    let dayCarouselSelection: Binding<Date?>
    /// The Week carousel's position: the selected day's week.
    let weekCarouselSelection: Binding<Date?>
    /// A tap on a day in the Overview's week chart: select it in place.
    let selectDayInPlace: (Date) -> Void
    /// A tap on a day in a week card's chart (iPhone): open that day in Day mode.
    let showDay: (Date) -> Void

    /// One y-axis bound for every week card's chart, so paging the carousel doesn't
    /// rescale it. Averages are folded in defensively — they sit below the data max in
    /// practice, but the averaging window and the retained history don't align exactly.
    private var weeklyChartUpperBound: Double {
        ZoneChartScale.upperBound(
            over: healthKit.weeklyHistory.flatMap(\.days).map(\.zoneMinutes) + healthKit.weekdayAverages,
            visibleZones: visibleZones
        )
    }

    /// The same shared bound for every day card's hourly chart.
    private var dailyChartUpperBound: Double {
        ZoneChartScale.upperBound(
            over: healthKit.dailyHistory.flatMap(\.hours).map(\.zoneMinutes)
                + healthKit.hourlyAveragesByWeekday.flatMap { $0 },
            visibleZones: visibleZones
        )
    }

    var body: some View {
        switch mode {
        case .history:
            TrendsView(
                dailyHistory: healthKit.dailyHistory,
                weeklyHistory: healthKit.weeklyHistory,
                visibleZones: visibleZones,
                granularity: trendGranularity,
                layout: layout,
                maxHeartRate: healthKit.maxHeartRate,
                restingHeartRate: healthKit.restingHeartRate
            )
        case .day:
            DayCarousel(
                days: healthKit.dailyHistory,
                maxHeartRate: healthKit.maxHeartRate,
                restingHeartRate: healthKit.restingHeartRate,
                visibleZones: visibleZones,
                hourlyAveragesByWeekday: healthKit.hourlyAveragesByWeekday,
                upperBound: dailyChartUpperBound,
                selection: dayCarouselSelection
            )
        case .week where layout == .regular:
            OverviewView {
                WeekCarousel(
                    weeks: healthKit.weeklyHistory,
                    maxHeartRate: healthKit.maxHeartRate,
                    restingHeartRate: healthKit.restingHeartRate,
                    visibleZones: visibleZones,
                    weekdayAverages: healthKit.weekdayAverages,
                    upperBound: weeklyChartUpperBound,
                    selection: weekCarouselSelection,
                    highlightedDay: highlightedDay,
                    showsPagingButtons: true,
                    onSelectDay: selectDayInPlace
                )
            } day: {
                DayCarousel(
                    days: healthKit.dailyHistory,
                    maxHeartRate: healthKit.maxHeartRate,
                    restingHeartRate: healthKit.restingHeartRate,
                    visibleZones: visibleZones,
                    hourlyAveragesByWeekday: healthKit.hourlyAveragesByWeekday,
                    upperBound: dailyChartUpperBound,
                    selection: dayCarouselSelection,
                    showsPagingButtons: true
                )
            }
        case .week:
            WeekCarousel(
                weeks: healthKit.weeklyHistory,
                maxHeartRate: healthKit.maxHeartRate,
                restingHeartRate: healthKit.restingHeartRate,
                visibleZones: visibleZones,
                weekdayAverages: healthKit.weekdayAverages,
                upperBound: weeklyChartUpperBound,
                selection: weekCarouselSelection,
                onSelectDay: showDay
            )
        }
    }
}
