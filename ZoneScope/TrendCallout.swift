//
//  TrendCallout.swift
//  ZoneScope
//

import SwiftUI

/// The selected Trends bar's breakdown on iPhone, drawn as a chart annotation over the
/// bar: the period, its total and one line per visible zone. (iPad shows
/// `TrendInspectorView` in an inspector instead.)
struct TrendCallout: View {
    let title: String
    let zoneMinutes: ZoneMinutes
    let visibleZones: [Zone]

    private var visibleTotal: Double {
        visibleZones.reduce(0) { $0 + zoneMinutes[$1.number] }
    }

    var body: some View {
        VStack(alignment: .leading) {
            Text(title)
                .font(.caption)
                .bold()
            if visibleTotal > 0 {
                Text("Total \(formatTime(visibleTotal))")
                    .font(.caption)
                    .monospacedDigit()
                ForEach(visibleZones) { zone in
                    HStack {
                        Label(zone.name, systemImage: "circle.fill")
                            .labelStyle(TrendCalloutZoneLabelStyle(color: zone.color))
                        Spacer()
                        Text(formatTime(zoneMinutes[zone.number]))
                            .monospacedDigit()
                    }
                    .font(.caption2)
                }
            } else {
                Text("No workouts")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
        .fixedSize()
        .padding()
        // A solid background: materials don't render inside chart annotations.
        .background(.background.secondary, in: .rect(cornerRadius: 12))
        .accessibilityElement(children: .combine)
    }
}

/// A zone's colored dot before its name, sized with the caption text.
private struct TrendCalloutZoneLabelStyle: LabelStyle {
    let color: Color

    func makeBody(configuration: Configuration) -> some View {
        HStack {
            configuration.icon
                .imageScale(.small)
                .foregroundStyle(color)
            configuration.title
        }
    }
}

#Preview {
    TrendCallout(
        title: "Wed, Dec 9",
        zoneMinutes: ZoneMinutes(zone1: 12, zone2: 30.5, zone3: 14, zone4: 6, zone5: 1.25),
        visibleZones: Zone.all
    )
    .padding()
}
