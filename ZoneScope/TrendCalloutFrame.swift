//
//  TrendCalloutFrame.swift
//  ZoneScope
//

import CoreGraphics

/// Where the iPhone Trends callout is, in the chart's own coordinates, so a tap on it
/// closes it instead of selecting the bar hidden underneath.
///
/// Swift Charts doesn't deliver touches to annotation views: a tap on the callout goes
/// only to the chart's tap gesture. Nor can the callout report its own position: Charts
/// lays annotations out in a separate context, so their measured frames are not where
/// they appear (only their size is right). So the chart works the frame out the way
/// Charts places it: beside the selected bar's band, `spacing` away, top-aligned with
/// the plot area, at the callout's measured size. The annotation uses `spacing` and
/// no overflow resolution, so Charts places it exactly there.
///
/// A plain reference type like `TrendScrollAnchor`: the measured size is written from
/// the annotation, and those writes must not invalidate the chart.
final class TrendCalloutFrame {
    /// The gap between the callout and the selected bar's band.
    static let spacing: CGFloat = 6

    /// The callout's measured size, or `nil` before one is measured.
    var size: CGSize?

    /// The callout's frame in the chart gesture's coordinates.
    /// - Parameters:
    ///   - band: the selected bar's band, from its start to its end x.
    ///   - isLeading: whether the callout is on the band's leading side.
    ///   - top: the plot area's top y.
    func frame(band: ClosedRange<CGFloat>, isLeading: Bool, top: CGFloat) -> CGRect? {
        guard let size else { return nil }
        let x = isLeading
            ? band.lowerBound - Self.spacing - size.width
            : band.upperBound + Self.spacing
        return CGRect(x: x, y: top, width: size.width, height: size.height)
    }
}
