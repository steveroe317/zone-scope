//
//  AboutView.swift
//  ZoneScope
//
//  Created by Stephen Roe on 3/12/26.
//

import SwiftUI

struct AboutView: View {
    @Environment(\.dismiss) private var dismiss

    private var versionString: String {
        let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "—"
        let build = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "—"
        return "Version \(version) (\(build))"
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    VStack(spacing: 8) {
                        Image(systemName: "chart.bar.xaxis")
                            .font(.largeTitle)
                            .foregroundStyle(.tint)
                        Text("ZoneScope")
                            .font(.title2)
                            .bold()
                        Text("ZoneScope shows how much time you spend in each heart-rate training zone, using workouts and heart-rate data from Apple Health.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical)
                    .listRowBackground(Color.clear)
                }

                Section("Features") {
                    AboutFeatureRow(
                        systemImage: "chart.bar",
                        title: "Day & Week",
                        detail: "Your zones for any day or week of the past year. Tap a day in a week's chart to see it; on iPad, Overview shows both."
                    )
                    AboutFeatureRow(
                        systemImage: "calendar",
                        title: "Trends",
                        detail: "Stacked zone bars over the past year, daily or weekly. Tap a bar for its zone breakdown."
                    )
                    AboutFeatureRow(
                        systemImage: "slider.horizontal.3",
                        title: "Zone filter",
                        detail: "Show or hide individual zones to focus on what matters."
                    )
                }

                Section("How zones are calculated") {
                    Text("Zones come from your heart-rate samples using the Heart Rate Reserve (Karvonen) method — (HR − resting) ÷ (max − resting) — split into five zones at 60%, 70%, 80%, and 90%. Maximum heart rate is estimated from your age (220 − age), or 190 bpm if Health has no birth date; resting heart rate comes from Health, or 60 bpm if none is recorded.")
                        .font(.subheadline)
                }

                Section("Privacy") {
                    Text("ZoneScope reads your Health data read-only and works entirely on your device. It writes nothing back and has no network access, accounts, or tracking.")
                        .font(.subheadline)
                }

                Section {
                    Text("ZoneScope is not a medical device and does not provide medical advice. Zone boundaries are estimates: your maximum heart rate is calculated from your age (220 − age) rather than measured, or set to 190 bpm if Health has no birth date, and your resting heart rate defaults to 60 bpm if Health has none. Heart-rate readings from wearables can also be inaccurate. Consult a healthcare professional before changing how you train, and don't rely on ZoneScope to diagnose or treat any condition.")
                        .font(.subheadline)
                } header: {
                    Text("Important")
                } footer: {
                    Text(versionString)
                }
            }
            .navigationTitle("About")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}

#Preview {
    AboutView()
}
