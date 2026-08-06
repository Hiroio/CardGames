//
//  GameType.swift
//  DragonPlay
//

import Foundation

enum GameType: String, CaseIterable, Identifiable {
  case cardPairMatching
  case cardStackSort
  case cardSpeedPoker
  case cardShifting

  var id: String { rawValue }

  var title: String {
    switch self {
    case .cardPairMatching: "Card Pair Matching"
    case .cardStackSort: "Card Stack Sort"
    case .cardSpeedPoker: "Card High-Low"
    case .cardShifting: "Card Shifting"
    }
  }

  var subtitle: String {
    switch self {
    case .cardPairMatching: "Memory pairs · clear the table"
    case .cardStackSort: "Sort cards into columns"
    case .cardSpeedPoker: "Call higher or lower"
    case .cardShifting: "Track cards after shifts"
    }
  }

  var icon: String {
    switch self {
    case .cardPairMatching: "rectangle.on.rectangle.angled"
    case .cardStackSort: "arrow.down.to.line.compact"
    case .cardSpeedPoker: "greaterthan.circle"
    case .cardShifting: "arrow.left.and.right.square"
    }
  }

  var isPremium: Bool {
    self == .cardShifting
  }

  var thumbnailSymbol: String {
    switch self {
    case .cardPairMatching: "heart.fill"
    case .cardStackSort: "triangle.fill"
    case .cardSpeedPoker: "7.circle.fill"
    case .cardShifting: "sparkles"
    }
  }
}
