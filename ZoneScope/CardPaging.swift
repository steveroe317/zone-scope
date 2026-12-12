//
//  CardPaging.swift
//  ZoneScope
//

/// The actions behind a period card's previous/next buttons. A `nil` action disables
/// its button (at either end of the carousel).
struct CardPaging {
    var previous: (() -> Void)?
    var next: (() -> Void)?
}
