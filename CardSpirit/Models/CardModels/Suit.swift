//
//  Suit.swift
//  CardSpirit
//

import Foundation

enum Suit: String, CaseIterable, Codable, Hashable {
  case spades
  case hearts
  case diamonds
  case clubs

  var symbol: String {
    switch self {
    case .spades: "♠"
    case .hearts: "♥"
    case .diamonds: "♦"
    case .clubs: "♣"
    }
  }

  var tintMagenta: Bool {
    self == .hearts || self == .diamonds
  }
}
