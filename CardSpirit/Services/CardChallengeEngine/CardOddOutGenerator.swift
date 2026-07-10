//
//  CardOddOutGenerator.swift
//  CardSpirit
//

import Foundation

struct CardOddOutChallenge: Identifiable {
  let id = UUID()
  let symbols: [String]
  let oddIndex: Int
  let categoryName: String
}

enum CardOddOutGenerator {
  private static let categories: [(name: String, symbols: [String])] = [
    ("weather", ["cloud.rain.fill", "sun.max.fill", "wind", "cloud.bolt.fill"]),
    ("tools", ["wrench.fill", "hammer.fill", "screwdriver.fill", "paintbrush.fill"]),
    ("shapes", ["triangle.fill", "circle.fill", "square.fill", "diamond.fill"]),
    ("animals", ["hare.fill", "tortoise.fill", "ant.fill", "bird.fill"]),
    ("arrows", ["arrow.up", "arrow.down", "arrow.left", "arrow.right"]),
  ]

  private static let oddSymbols = [
    "folder.fill", "doc.fill", "gearshape.fill", "bell.fill", "bookmark.fill"
  ]

  static func generate() -> CardOddOutChallenge {
    let category = categories.randomElement() ?? categories[0]
    let oddIndex = Int.random(in: 0..<4)
    let group = Array(category.symbols.shuffled().prefix(3))
    let odd = oddSymbols.randomElement() ?? "folder.fill"

    var symbols: [String] = []
    for index in 0..<4 {
      if index == oddIndex {
        symbols.append(odd)
      } else {
        symbols.append(group[index > oddIndex ? index - 1 : index])
      }
    }

    return CardOddOutChallenge(symbols: symbols, oddIndex: oddIndex, categoryName: category.name)
  }
}
