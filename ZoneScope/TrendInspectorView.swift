//
//  TrendInspectorView.swift
//  ZoneScope
//

import SwiftUI

/// The selected Trends bar's zone breakdown on iPad, shown in an inspector beside the
/// chart: the same `ZoneChartView` the Day and Week cards use. (iPhone shows
/// `TrendCallout` on the chart instead.)
struct TrendInspectorView: View {
    let title: String
    /// The bar's unit — `.day` or `.weekOfYear` — for the rest-period wording.
    let component: Calendar.Component
    let zoneMinutes: ZoneMinutes
    let maxHeartRate: Double
    let restingHeartRate: Double
    let visibleZones: [Zone]
    let close: () -> Void

    var body: some View {
        VStack(alignment: .leading) {
            HStack {
                Text(title)
                    .font(.headline)
                Spacer()
                Button("Close", systemImage: "xmark", action: close)
                    .labelStyle(.iconOnly)
                    .buttonStyle(.bordered)
                    .buttonBorderShape(.circle)
            }
            if zoneMinutes.total > 0 {
                ScrollView {
                    ZoneChartView(
                        zoneMinutes: zoneMinutes,
                        maxHeartRate: maxHeartRate,
                        restingHeartRate: restingHeartRate,
                        visibleZones: visibleZones
                    )
                }
                .scrollIndicators(.hidden)
            } else {
                ContentUnavailableView(
                    component == .day ? "Rest Day" : "Rest Week",
                    systemImage: "moon.zzz",
                    description: Text("No workouts recorded for this \(component == .day ? "day" : "week").")
                )
                .frame(maxHeight: .infinity)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .padding()
    }
}

#Preview {
    TrendInspectorView(
        title: "Last Week",
        component: .weekOfYear,
        zoneMinutes: ZoneMinutes(zone1: 60, zone2: 150, zone3: 70, zone4: 25, zone5: 8),
        maxHeartRate: 185,
        restingHeartRate: 55,
        visibleZones: Zone.all,
        close: {}
    )
    .frame(width: 320)
}
