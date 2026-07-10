//
//  CardShiftEngine.swift
//  CardSpirit
//

import Foundation

enum ShiftOperation: Equatable {
  case rowRight(Int)
  case columnDown(Int)
}

struct CardShiftBoard {
  let columns: Int
  let rows: Int
  let symbols: [String]
  let moves: [ShiftOperation]
  let querySymbol: String
  let answerIndex: Int

  var cellCount: Int { columns * rows }

  static func make(difficulty: CardDifficulty) -> CardShiftBoard {
    switch difficulty {
    case .easy:
      return generate(columns: 3, rows: 3, moves: [.rowRight(Int.random(in: 0..<3))])
    case .medium:
      let row = Int.random(in: 0..<3)
      let col = Int.random(in: 0..<3)
      return generate(columns: 3, rows: 3, moves: [.rowRight(row), .columnDown(col)])
    case .hard:
      return generateHard()
    }
  }

  private static let symbolPool = [
    "star.fill", "heart.fill", "bolt.fill", "moon.fill", "flame.fill", "leaf.fill",
    "sun.max.fill", "cloud.rain.fill", "hare.fill", "bird.fill", "ant.fill", "tortoise.fill",
    "seal.fill", "fish.fill", "pawprint.fill", "leaf.circle.fill",
  ]

  private static func generate(columns: Int, rows: Int, moves: [ShiftOperation]) -> CardShiftBoard {
    let count = columns * rows
    let symbols = Array(symbolPool.shuffled().prefix(count))
    let queryIndex = Int.random(in: 0..<count)
    let answerIndex = apply(moves: moves, to: queryIndex, columns: columns, rows: rows)

    return CardShiftBoard(
      columns: columns,
      rows: rows,
      symbols: symbols,
      moves: moves,
      querySymbol: symbols[queryIndex],
      answerIndex: answerIndex
    )
  }

  private static func generateHard() -> CardShiftBoard {
    let columns = 4
    let rows = 4
    let count = columns * rows
    let symbols = Array(symbolPool.shuffled().prefix(count))
    let queryIndex = Int.random(in: 0..<count)

    var moves: [ShiftOperation] = []
    for _ in 0..<3 {
      if Bool.random() {
        moves.append(.rowRight(Int.random(in: 0..<rows)))
      } else {
        moves.append(.columnDown(Int.random(in: 0..<columns)))
      }
    }

    let answerIndex = apply(moves: moves, to: queryIndex, columns: columns, rows: rows)
    return CardShiftBoard(
      columns: columns,
      rows: rows,
      symbols: symbols,
      moves: moves,
      querySymbol: symbols[queryIndex],
      answerIndex: answerIndex
    )
  }

  static func apply(moves: [ShiftOperation], to index: Int, columns: Int, rows: Int) -> Int {
    var current = index
    for move in moves {
      current = apply(move, to: current, columns: columns, rows: rows)
    }
    return current
  }

  static func apply(_ move: ShiftOperation, to index: Int, columns: Int, rows: Int) -> Int {
    let row = index / columns
    let col = index % columns

    switch move {
    case .rowRight(let targetRow):
      guard row == targetRow else { return index }
      let newCol = (col + 1) % columns
      return row * columns + newCol
    case .columnDown(let targetCol):
      guard col == targetCol else { return index }
      let newRow = (row + 1) % rows
      return newRow * columns + col
    }
  }

  static func permute(_ symbols: [String], columns: Int, rows: Int, move: ShiftOperation) -> [String] {
    var result = symbols
    switch move {
    case .rowRight(let targetRow):
      let start = targetRow * columns
      let rowSymbols = Array(symbols[start..<(start + columns)])
      let shifted = [rowSymbols[columns - 1]] + rowSymbols.dropLast()
      for offset in 0..<columns {
        result[start + offset] = shifted[offset]
      }
    case .columnDown(let targetCol):
      var columnSymbols: [String] = []
      for row in 0..<rows {
        columnSymbols.append(symbols[row * columns + targetCol])
      }
      let shifted = [columnSymbols[rows - 1]] + columnSymbols.dropLast()
      for row in 0..<rows {
        result[row * columns + targetCol] = shifted[row]
      }
    }
    return result
  }

  static func permute(_ symbols: [String], columns: Int, rows: Int, moves: [ShiftOperation]) -> [String] {
  var current = symbols
    for move in moves {
      current = permute(current, columns: columns, rows: rows, move: move)
    }
    return current
  }
}
