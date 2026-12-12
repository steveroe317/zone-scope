//
//  WeekCarousel.swift
//  ZoneScope
//

import SwiftUI

/// The Week carousel: week cards, each with its seven-day chart against the weekday
/// averages. Used by iPhone Week mode and the iPad Overview.
struct WeekCarousel: View {
    let weeks: [WeeklyZoneData]
    let maxHeartRate: Double
    let restingHeartRate: Double
    let visibleZones: [Zone]
    let weekdayAverages: [ZoneMinutes]
    /// The shared y-axis bound for every week card's chart.
    let upperBound: Double
    /// The week on screen, by its start date.
    let selection: Binding<Date?>?
    /// The day to mark in the chart (the Overview's selected day), if any.
    var highlightedDay: Date?
    var showsPagingButtons = false
    /// Called with a day tapped in a week card's chart.
    let onSelectDay: (Date) -> Void

    var body: some View {
        ZonePeriodCarousel(
            points: weeks,
            component: .weekOfYear,
            maxHeartRate: maxHeartRate,
            restingHeartRate: restingHeartRate,
            visibleZones: visibleZones,
            selection: selection,
            showsPagingButtons: showsPagingButtons
        ) { week in
            ZoneBarChart(
                points: week.days,
                visibleZones: visibleZones,
                component: .day,
                averages: weekdayAverages,
                upperBound: upperBound,
                onSelect: onSelectDay,
                highlighted: highlightedDay
            )
        }
    }
}
