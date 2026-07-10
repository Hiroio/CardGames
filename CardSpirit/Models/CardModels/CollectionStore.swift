//
//  CollectionStore.swift
//  CardSpirit
//

import Foundation

enum CollectionStore {
  private static let prefix = "cardspirit.collection."

  static func count(for card: DeckCard) -> Int {
    let value = UserDefaults.standard.integer(forKey: prefix + card.id)
    return max(0, value)
  }

  static func increment(_ card: DeckCard) {
    let key = prefix + card.id
    UserDefaults.standard.set(count(for: card) + 1, forKey: key)
  }

  static var uniqueCount: Int {
    DeckCard.allCases.filter { count(for: $0) > 0 }.count
  }

  static var totalCount: Int {
    DeckCard.allCases.reduce(0) { $0 + count(for: $1) }
  }

  static var ownedCounts: [DeckCard: Int] {
    Dictionary(uniqueKeysWithValues: DeckCard.allCases.map { ($0, count(for: $0)) })
  }
}
