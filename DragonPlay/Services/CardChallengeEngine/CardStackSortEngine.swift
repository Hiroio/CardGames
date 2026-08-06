//
//  CardStackSortEngine.swift
//  DragonPlay
//

import Foundation

enum StackSortCategoryKind: Int, CaseIterable, Codable, Identifiable {
  case shapes
  case weather
  case tools
  case arrows

  var id: Int { rawValue }

  var headerSymbol: String {
    switch self {
    case .shapes: "triangle.fill"
    case .weather: "cloud.rain.fill"
    case .tools: "wrench.fill"
    case .arrows: "arrow.up"
    }
  }

  var cardSymbols: [String] {
    switch self {
    case .shapes: ["triangle.fill", "square.fill", "circle.fill", "diamond.fill"]
    case .weather: ["sun.max.fill", "cloud.rain.fill", "wind", "cloud.bolt.fill"]
    case .tools: ["wrench.fill", "hammer.fill", "screwdriver.fill", "paintbrush.fill"]
    case .arrows: ["arrow.up", "arrow.down", "arrow.left", "arrow.right"]
    }
  }
}

struct StackSortCard: Identifiable {
  let id = UUID()
  let symbol: String
  let category: StackSortCategoryKind
}

struct StackSortSessionConfig {
  let categories: [StackSortCategoryKind]
  let deck: [StackSortCard]
  let timerPerCardMs: Int?
  let lives: Int?
  let swapEvery: Int?

  static func make(difficulty: CardDifficulty) -> StackSortSessionConfig {
    switch difficulty {
    case .easy:
      let categories = Array(StackSortCategoryKind.allCases.prefix(2))
      return StackSortSessionConfig(
        categories: categories,
        deck: buildDeck(categories: categories, count: 15),
        timerPerCardMs: nil,
        lives: nil,
        swapEvery: nil
      )
    case .medium:
      let categories = Array(StackSortCategoryKind.allCases.prefix(3))
      return StackSortSessionConfig(
        categories: categories,
        deck: buildDeck(categories: categories, count: 20),
        timerPerCardMs: AppLimits.stackSortTimerPerCardMs,
        lives: 3,
        swapEvery: nil
      )
    case .hard:
      let categories = StackSortCategoryKind.allCases
      return StackSortSessionConfig(
        categories: categories,
        deck: buildDeck(categories: categories, count: 24),
        timerPerCardMs: AppLimits.stackSortTimerPerCardMs,
        lives: 3,
        swapEvery: AppLimits.stackSortSwapInterval
      )
    }
  }

  private static func buildDeck(categories: [StackSortCategoryKind], count: Int) -> [StackSortCard] {
    var deck: [StackSortCard] = []
    for index in 0..<count {
      let category = categories[index % categories.count]
      let symbol = category.cardSymbols.randomElement() ?? category.headerSymbol
      deck.append(StackSortCard(symbol: symbol, category: category))
    }
    return deck.shuffled()
  }
}

enum StackSortEngine {
  static func score(correct: Int, total: Int, mistakes: Int) -> Int {
    guard total > 0 else { return 0 }
    let base = (correct * 100) / total
    let raw = max(0, min(100, base - mistakes * 10))
    guard correct > 0 else { return 0 }
    return max(SpiritScoreEngine.successScoreFloor, raw)
  }
}
