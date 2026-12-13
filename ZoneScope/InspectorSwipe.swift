//
//  InspectorSwipe.swift
//  ZoneScope
//

import SwiftUI

/// The swipe that closes the iPad Trends inspector: the contents follow the finger toward
/// the inspector's trailing edge and fade; letting go far enough along, or with a flick,
/// closes it.
///
/// Works in the inspector's local coordinates, where the trailing edge is always +x:
/// SwiftUI mirrors local geometry (drag translations and offsets alike) in a
/// right-to-left layout, so no layout-direction check is needed here.
struct InspectorSwipe: Equatable {
    /// The axis the drag locked to on its first change. A vertical drag is the inner
    /// `ScrollView` scrolling, and moves nothing for the rest of the gesture.
    let axis: Axis
    /// The drag's current translation.
    let translation: CGSize

    /// A drag past this fraction of the panel's width closes it on release.
    static let distanceThreshold = 1.0 / 3.0
    /// A flick whose predicted end passes this fraction of the width closes it.
    static let flickThreshold = 0.5
    /// The opacity when the contents have moved the panel's full width.
    static let minimumOpacity = 0.5

    /// Starts tracking a drag, locking its axis to the larger component of its first
    /// movement.
    init(translation: CGSize) {
        axis = Self.axis(for: translation)
        self.translation = translation
    }

    private init(axis: Axis, translation: CGSize) {
        self.axis = axis
        self.translation = translation
    }

    /// The same drag, moved on; the axis stays locked.
    func moved(to translation: CGSize) -> InspectorSwipe {
        InspectorSwipe(axis: axis, translation: translation)
    }

    /// Horizontal when the movement is more sideways than up or down.
    static func axis(for translation: CGSize) -> Axis {
        abs(translation.width) > abs(translation.height) ? .horizontal : .vertical
    }

    /// How far the contents move: with the finger toward the trailing edge, never back
    /// toward the chart, and not at all for a vertical drag.
    var offset: CGFloat {
        axis == .horizontal ? max(0, translation.width) : 0
    }

    /// Whether letting go closes the inspector: a horizontal drag that has passed a third
    /// of the panel's width, or a flick predicted to pass half of it.
    func dismisses(predictedEndTranslation: CGSize, width: CGFloat) -> Bool {
        guard axis == .horizontal, width > 0, translation.width > 0 else { return false }
        return translation.width > width * Self.distanceThreshold
            || predictedEndTranslation.width > width * Self.flickThreshold
    }

    /// Fades the contents from fully opaque to `minimumOpacity` as they move the panel's
    /// width.
    static func opacity(forOffset offset: CGFloat, width: CGFloat) -> Double {
        guard width > 0 else { return 1 }
        let progress = min(max(offset / width, 0), 1)
        return 1 - (1 - minimumOpacity) * progress
    }
}
