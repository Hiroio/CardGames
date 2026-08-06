//
//  Rank.swift
//  DragonPlay
//

import Foundation

enum Rank: Int, CaseIterable, Codable, Hashable {
  case six = 6
  case seven
  case eight
  case nine
  case ten
  case jack = 11
  case queen
  case king
  case ace = 14

  var label: String {
    switch self {
    case .six: "6"
    case .seven: "7"
    case .eight: "8"
    case .nine: "9"
    case .ten: "10"
    case .jack: "J"
    case .queen: "Q"
    case .king: "K"
    case .ace: "A"
    }
  }

  var storageKey: String {
    switch self {
    case .six: "6"
    case .seven: "7"
    case .eight: "8"
    case .nine: "9"
    case .ten: "10"
    case .jack: "jack"
    case .queen: "queen"
    case .king: "king"
    case .ace: "ace"
    }
  }
}
