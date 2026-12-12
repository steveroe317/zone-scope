//
//  TrendGranularityPicker.swift
//  ZoneScope
//

import SwiftUI

/// The Trends Daily · Weekly segmented control: in the bottom inset on iPhone, in the
/// toolbar on iPad.
struct TrendGranularityPicker: View {
    @Binding var selection: TrendGranularity

    var body: some View {
        Picker("Trend granularity", selection: $selection) {
            ForEach(TrendGranularity.allCases) { granularity in
                Text(granularity.rawValue).tag(granularity)
            }
        }
        .pickerStyle(.segmented)
    }
}

#Preview {
    @Previewable @State var granularity = TrendGranularity.weekly
    TrendGranularityPicker(selection: $granularity).padding()
}
