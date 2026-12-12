//
//  DisplayModePicker.swift
//  ZoneScope
//

import SwiftUI

/// The segmented Day · Week · Trends picker: under the title on iPhone, in the
/// navigation bar on iPad.
struct DisplayModePicker: View {
    @Binding var selection: DisplayMode

    var body: some View {
        Picker("Display", selection: $selection) {
            ForEach(DisplayMode.allCases) { mode in
                Text(mode.rawValue).tag(mode)
            }
        }
        .pickerStyle(.segmented)
    }
}

#Preview {
    @Previewable @State var mode = DisplayMode.week
    DisplayModePicker(selection: $mode).padding()
}
