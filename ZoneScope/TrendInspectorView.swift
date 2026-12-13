//
//  TrendInspectorView.swift
//  ZoneScope
//

import SwiftUI

/// The selected Trends bar's zone breakdown on iPad, shown in an inspector beside the
/// chart: the same `ZoneChartView` the Day and Week cards use. (iPhone shows
/// `TrendCallout` on the chart instead.)
///
/// Closes with its Close button (or Esc), the VoiceOver escape gesture, or a swipe
/// toward its trailing edge (`InspectorSwipe`). Tapping the selected bar again also
/// closes it, through `TrendsView`'s selection.
struct TrendInspectorView: View {
    let title: String
    /// The bar's unit — `.day` or `.weekOfYear` — for the rest-period wording.
    let component: Calendar.Component
    let zoneMinutes: ZoneMinutes
    let maxHeartRate: Double
    let restingHeartRate: Double
    let visibleZones: [Zone]
    let close: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// The swipe in progress, if any.
    @State private var swipe: InspectorSwipe?
    /// True while a drag is in progress; resets on its own if the system cancels the
    /// gesture, which is when `swipe` springs back without an `onEnded`.
    @GestureState private var isDragging = false
    /// Where a closing swipe let go: holds the contents there while the column
    /// collapses, so they don't spring back on the way out. Never cleared here:
    /// `TrendsView` gives each opening of the inspector a new identity, so a reopened
    /// inspector starts fresh (including one reopened before the collapse finished).
    @State private var dismissOffset: CGFloat?
    /// The panel's width, for the swipe's thresholds and fade.
    @State private var width: CGFloat = 0

    /// How far the contents have moved toward the trailing edge.
    private var offset: CGFloat {
        if let dismissOffset { return dismissOffset }
        return reduceMotion ? 0 : swipe?.offset ?? 0
    }

    /// Simultaneous with the zone list's vertical `ScrollView`, which keeps scrolling:
    /// a drag that starts vertically locks to that axis and moves nothing.
    private var swipeGesture: some Gesture {
        DragGesture(minimumDistance: 10)
            .updating($isDragging) { _, isDragging, _ in
                isDragging = true
            }
            .onChanged { value in
                swipe = swipe?.moved(to: value.translation) ?? InspectorSwipe(translation: value.translation)
            }
            .onEnded { value in
                guard let swipe else { return }
                if swipe.dismisses(predictedEndTranslation: value.predictedEndTranslation, width: width) {
                    dismissOffset = offset
                    self.swipe = nil
                    withAnimation { close() }
                } else {
                    withAnimation(.spring) { self.swipe = nil }
                }
            }
    }

    var body: some View {
        VStack(alignment: .leading) {
            HStack {
                Text(title)
                    .font(.headline)
                Spacer()
                Button("Close", systemImage: "xmark", action: close)
                    .keyboardShortcut(.cancelAction)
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
        .contentShape(.rect)
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { width = $0 }
        .offset(x: offset)
        .opacity(InspectorSwipe.opacity(forOffset: offset, width: width))
        .simultaneousGesture(swipeGesture)
        .onChange(of: isDragging) { _, isDragging in
            // A cancelled drag gets no onEnded: spring back here.
            if !isDragging, swipe != nil {
                withAnimation(.spring) { swipe = nil }
            }
        }
        .accessibilityAction(.escape, close)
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
