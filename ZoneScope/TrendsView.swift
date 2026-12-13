//
//  TrendsView.swift
//  ZoneScope
//
//  Created by Stephen Roe on 3/12/26.
//

import SwiftUI

/// The Trends tab: a stacked histogram of zone minutes over time at the selected
/// granularity. The Daily · Weekly control that drives `granularity` lives in
/// `ContentView`'s bottom bar (iPhone) or toolbar (iPad).
///
/// Tapping a bar selects it. iPhone shows the bar's breakdown in a callout on the
/// chart; iPad shows it in an inspector beside the chart.
struct TrendsView: View {
    let dailyHistory: [DailyZoneData]
    let weeklyHistory: [WeeklyZoneData]
    let visibleZones: [Zone]
    let granularity: TrendGranularity
    let layout: ZoneLayout
    let maxHeartRate: Double
    let restingHeartRate: Double

    /// The selected bar's start. Cleared when the granularity changes, since a day
    /// isn't a week bar.
    @State private var selection: Date?

    /// Counts openings of the iPad inspector: its contents take this as their identity,
    /// so each opening starts with fresh swipe state. Without it, an inspector reopened
    /// (for example on the same bar, mid-collapse) kept the closing swipe's offset.
    @State private var inspectorOpening = 0

    /// The selected bar's minutes, if it is in the current series.
    private var selectedMinutes: ZoneMinutes? {
        guard let selection else { return nil }
        switch granularity {
        case .daily: return dailyHistory.first { $0.date == selection }?.zoneMinutes
        case .weekly: return weeklyHistory.first { $0.date == selection }?.zoneMinutes
        }
    }

    /// The inspector shows on iPad while a bar is selected; closing it clears the
    /// selection.
    private var isInspectorPresented: Binding<Bool> {
        Binding {
            layout == .regular && selectedMinutes != nil
        } set: { isPresented in
            if !isPresented { selection = nil }
        }
    }

    var body: some View {
        let chart = TrendsChart(
            dailyHistory: dailyHistory,
            weeklyHistory: weeklyHistory,
            visibleZones: visibleZones,
            granularity: granularity,
            selection: $selection,
            showsCallout: layout == .compact
        )
        Group {
            // The inspector is attached on iPad only: on iPhone it isn't used, and it
            // would stop the chart from respecting ContentView's bottom picker inset.
            if layout == .regular {
                chart.inspector(isPresented: isInspectorPresented) {
                    if let selection, let selectedMinutes {
                        TrendInspectorView(
                            title: PeriodTitle.string(for: selection, component: granularity.component),
                            component: granularity.component,
                            zoneMinutes: selectedMinutes,
                            maxHeartRate: maxHeartRate,
                            restingHeartRate: restingHeartRate,
                            visibleZones: visibleZones
                        ) {
                            self.selection = nil
                        }
                        .inspectorColumnWidth(min: 280, ideal: 320, max: 400)
                        .id(inspectorOpening)
                    }
                }
            } else {
                chart
            }
        }
        .onChange(of: granularity) {
            selection = nil
        }
        .onChange(of: selection) { oldValue, newValue in
            if oldValue == nil, newValue != nil {
                inspectorOpening += 1
            }
        }
    }
}

/// The chart for the current granularity, or the no-data state.
private struct TrendsChart: View {
    let dailyHistory: [DailyZoneData]
    let weeklyHistory: [WeeklyZoneData]
    let visibleZones: [Zone]
    let granularity: TrendGranularity
    @Binding var selection: Date?
    let showsCallout: Bool

    var body: some View {
        switch granularity {
        case .daily:
            if dailyHistory.containsWorkoutData {
                ZoneHistoryChart(
                    points: dailyHistory, component: .day, visibleZones: visibleZones,
                    selection: $selection, showsCallout: showsCallout
                )
            } else {
                NoWorkoutDataView()
            }
        case .weekly:
            if weeklyHistory.containsWorkoutData {
                ZoneHistoryChart(
                    points: weeklyHistory, component: .weekOfYear, visibleZones: visibleZones,
                    selection: $selection, showsCallout: showsCallout
                )
            } else {
                NoWorkoutDataView()
            }
        }
    }
}
