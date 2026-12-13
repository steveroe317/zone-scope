//
//  ZoneFilterMenu.swift
//  ZoneScope
//

import SwiftUI

/// The toolbar menu that shows or hides each zone. At least one zone always stays
/// visible (`ZoneVisibility.isLocked`); the menu stays open while toggling.
struct ZoneFilterMenu: View {
    @Binding var visibility: ZoneVisibility

    private func binding(for number: Int) -> Binding<Bool> {
        Binding(
            get: { visibility.isVisible(number) },
            set: { visibility.setVisible(number, $0) }
        )
    }

    var body: some View {
        Menu {
            ForEach(Zone.all) { zone in
                Toggle(isOn: binding(for: zone.number)) {
                    Text("Zone \(zone.number) · \(zone.name)")
                }
                .disabled(visibility.isLocked(zone.number))
            }
            Divider()
            Button("Show All Zones", systemImage: "arrow.counterclockwise") {
                visibility = .all
            }
            .disabled(visibility.isAllVisible)
        } label: {
            Label("Zones", systemImage: "slider.horizontal.3")
        }
        .menuActionDismissBehavior(.disabled)
    }
}
