//
//  PairMatchingEngine.swift
//  DragonPlay
//

import Foundation

struct PairMatchingBoard {
  let columns: Int
  let rows: Int
  let symbols: [String]
  let pairCount: Int

  var cellCount: Int { columns * rows }

  static func make(difficulty: CardDifficulty) -> PairMatchingBoard {
    switch difficulty {
    case .easy:
      return generate(columns: 3, rows: 4, pool: easySymbols)
    case .medium:
      return generate(columns: 4, rows: 4, pool: mediumSymbols)
    case .hard:
      return generate(columns: 4, rows: 5, pool: hardSymbols)
    }
  }

  private static let easySymbols = [
    "star.fill", "heart.fill", "bolt.fill", "moon.fill", "flame.fill", "leaf.fill"
  ]

  private static let mediumSymbols = [
    "star.fill", "heart.fill", "bolt.fill", "moon.fill",
    "flame.fill", "leaf.fill", "sun.max.fill", "cloud.rain.fill"
  ]

  private static let hardSymbols = [
    "arrow.up", "arrow.up.right", "arrow.right", "arrow.down.right",
    "arrow.down", "arrow.down.left", "arrow.left", "arrow.up.left",
    "arrow.clockwise", "arrow.counterclockwise"
  ]

  private static func generate(columns: Int, rows: Int, pool: [String]) -> PairMatchingBoard {
    let pairCount = (columns * rows) / 2
    let chosen = Array(pool.shuffled().prefix(pairCount))
    var cards = chosen + chosen
    cards.shuffle()
    return PairMatchingBoard(columns: columns, rows: rows, symbols: cards, pairCount: pairCount)
  }
}

enum PairMatchingEngine {
  static func parMoves(for pairCount: Int) -> Int {
    pairCount
  }
}
