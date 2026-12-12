//
//  DayCarousel.swift
//  ZoneScope
//

import SwiftUI

/// The Day carousel: day cards, each with its 24-hour chart against that weekday's
/// hourly averages. Used by iPhone Day mode and the iPad Overview.
struct DayCarousel: View {
    let days: [DailyZoneData]
    let maxHeartRate: Double
    let restingHeartRate: Double
    let visibleZones: [Zone]
    /// Average zone minutes per hour, indexed `[weekday (Monday-first)][hour]`.
    let hourlyAveragesByWeekday: [[ZoneMinutes]]
    /// The shared y-axis bound for every day card's chart.
    let upperBound: Double
    /// The day on screen, by its start date.
    let selection: Binding<Date?>?
    var showsPagingButtons = false

    var body: some View {
        ZonePeriodCarousel(
            points: days,
            component: .day,
            maxHeartRate: maxHeartRate,
            restingHeartRate: restingHeartRate,
            visibleZones: visibleZones,
            selection: selection,
            showsPagingButtons: showsPagingButtons
        ) { day in
            ZoneBarChart(
                points: day.hours,
                visibleZones: visibleZones,
                component: .hour,
                averages: hourlyAveragesByWeekday[Calendar.zoneScope.mondayFirstIndex(for: day.dayStart)],
                upperBound: upperBound
            )
        }
    }
}
