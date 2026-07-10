//
//  CardDropEngine.swift
//  CardSpirit
//

import Foundation

enum CardDropEngine {
  @discardableResult
  static func grantIfEligible(sessionScore: Int) -> DeckCard? {
    guard sessionScore >= AppLimits.cardDropScoreThreshold else { return nil }
    guard let card = DeckCard.allCases.randomElement() else { return nil }
    CollectionStore.increment(card)
    return card
  }
}
