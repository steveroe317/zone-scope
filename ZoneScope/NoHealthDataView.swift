//
//  NoHealthDataView.swift
//  ZoneScope
//

import SwiftUI

/// First-run empty state, shown when ZoneScope has found no workouts with heart-rate data
/// at all. HealthKit never reveals whether read access was denied, so this explains both
/// possible causes (no access, or no recorded workouts) and how to fix each.
struct NoHealthDataView: View {
    /// Whether a fetch is in progress; disables "Check Again" and shows progress.
    let isRefreshing: Bool
    let checkAgain: () -> Void

    var body: some View {
        ContentUnavailableView {
            Label("No Heart-Rate Workouts", systemImage: "heart.text.square")
        } description: {
            Text("""
                ZoneScope hasn't found any workouts with heart-rate data from the past year.

                **Didn't allow access?** Turn it on in Settings › Privacy & Security › Health › ZoneScope.

                **No workouts yet?** Record one with Apple Watch, or another device that saves \
                heart rate to Health, and it appears here.
                """)
        } actions: {
            if isRefreshing {
                ProgressView()
            } else {
                Button("Check Again", systemImage: "arrow.clockwise", action: checkAgain)
                    .buttonStyle(.bordered)
            }
        }
    }
}

#Preview {
    NoHealthDataView(isRefreshing: false) {}
}

#Preview("Refreshing") {
    NoHealthDataView(isRefreshing: true) {}
}
