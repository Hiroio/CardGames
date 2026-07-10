//
//  CardTwinScanGenerator.swift
//  CardSpirit
//

import Foundation

struct CardTwinScanChallenge: Identifiable {
  let id = UUID()
  let symbols: [String]
  let duplicateSymbol: String
  let duplicateIndices: Set<Int>
}

enum CardTwinScanGenerator {
  static let gridSize = 9
  static let columns = 3

  static let symbolPool = [
    "star.fill", "heart.fill", "bolt.fill", "moon.fill", "flame.fill",
    "leaf.fill", "sun.max.fill", "cloud.rain.fill", "wind", "drop.fill",
    "hare.fill", "tortoise.fill", "ant.fill", "bird.fill", "fish.fill"
  ]

  static func generate() -> CardTwinScanChallenge {
    let duplicate = symbolPool.randomElement() ?? "star.fill"
    let others = symbolPool.filter { $0 != duplicate }.shuffled()
    // 7 unique + 1 duplicate pair = 9 cards
    let uniqueOthers = Array(others.prefix(gridSize - 2))
    var gridSymbols = uniqueOthers
    gridSymbols.append(duplicate)
    gridSymbols.append(duplicate)
    gridSymbols.shuffle()

    let indices = gridSymbols.enumerated().compactMap { index, symbol in
      symbol == duplicate ? index : nil
    }
    return CardTwinScanChallenge(
      symbols: gridSymbols,
      duplicateSymbol: duplicate,
      duplicateIndices: Set(indices)
    )
  }
}
