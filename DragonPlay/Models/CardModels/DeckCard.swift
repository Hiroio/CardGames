//
//  DeckCard.swift
//  DragonPlay
//

import Foundation

struct DeckCard: Hashable, Identifiable, Codable, CaseIterable {
  let suit: Suit
  let rank: Rank

  var id: String { "\(suit.rawValue)_\(rank.storageKey)" }

  static var allCases: [DeckCard] {
    Suit.allCases.flatMap { suit in
      Rank.allCases.map { DeckCard(suit: suit, rank: $0) }
    }
  }

  static var galleryOrder: [DeckCard] { allCases }

  var displayTitle: String {
    "\(rank.label)\(suit.symbol)"
  }
}
