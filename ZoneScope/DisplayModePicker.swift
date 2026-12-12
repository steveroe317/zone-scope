//
//  DisplayModePicker.swift
//  ZoneScope
//

import SwiftUI

/// The segmented mode picker. Day · Week · Trends under the title in the compact
/// layout; Overview · Trends in the navigation bar in the regular one.
struct DisplayModePicker: View {
    @Binding var selection: DisplayMode
    let layout: ZoneLayout

    var body: some View {
        Picker("Display", selection: resolvedSelection) {
            ForEach(DisplayMode.cases(for: layout)) { mode in
                Text(mode.title(in: layout)).tag(mode)
            }
        }
        .pickerStyle(.segmented)
    }

    /// Shows the stored mode as it renders in this layout (Day appears as Overview when
    /// regular) without rewriting it, so a resize never changes the user's choice.
    private var resolvedSelection: Binding<DisplayMode> {
        Binding(
            get: { selection.resolved(for: layout) },
            set: { selection = $0 }
        )
    }
}

#Preview("Compact") {
    @Previewable @State var mode = DisplayMode.week
    DisplayModePicker(selection: $mode, layout: .compact).padding()
}

#Preview("Regular") {
    @Previewable @State var mode = DisplayMode.day
    DisplayModePicker(selection: $mode, layout: .regular).padding()
}
