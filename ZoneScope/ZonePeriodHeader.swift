//
//  ZonePeriodHeader.swift
//  ZoneScope
//

import SwiftUI

/// The still header of a Day or Week carousel: the shown period's title and, in the
/// iPad Overview, previous/next buttons.
///
/// It stays in place while the cards' contents slide beneath it. Moving thin, bright
/// shapes such as the chevrons and bold titles strobe on fast flicks: the eye sees a
/// row of copies (a "phantom array"), even though every frame is drawn correctly.
struct ZonePeriodHeader: View {
    let title: String
    /// The period unit — `.day` or `.weekOfYear` — for the button labels.
    let component: Calendar.Component
    /// Previous/next buttons, for pointer and VoiceOver users (the Overview passes
    /// these; the iPhone carousels rely on swiping). `nil` hides them.
    let paging: CardPaging?

    private var unitName: String {
        component == .day ? "Day" : "Week"
    }

    var body: some View {
        HStack {
            Text(title)
                .font(.headline)
                .contentTransition(.opacity)
                .animation(.default, value: title)
                .accessibilityAddTraits(.isHeader)
            Spacer()
            if let paging {
                ControlGroup {
                    Button("Previous \(unitName)", systemImage: "chevron.left") {
                        paging.previous?()
                    }
                    .disabled(paging.previous == nil)
                    Button("Next \(unitName)", systemImage: "chevron.right") {
                        paging.next?()
                    }
                    .disabled(paging.next == nil)
                }
                .labelStyle(.iconOnly)
                .fixedSize()
            }
        }
    }
}

#Preview {
    ZonePeriodHeader(title: "This Week", component: .weekOfYear, paging: CardPaging(previous: {}, next: nil))
        .padding()
}
