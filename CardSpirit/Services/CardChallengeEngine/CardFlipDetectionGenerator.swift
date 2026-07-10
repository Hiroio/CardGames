//
//  CardFlipDetectionGenerator.swift
//  CardSpirit
//

import Foundation

struct CardFlipDetectionChallenge: Identifiable {
  let id = UUID()
  let originalSymbols: [String]
  let swappedSymbols: [String]
  let changedIndex: Int
}

enum CardFlipDetectionGenerator {
  static let symbolPool = [
    "suit.spade.fill", "suit.heart.fill", "suit.diamond.fill", "suit.club.fill",
    "star.fill", "bolt.fill", "moon.fill", "flame.fill", "leaf.fill", "hare.fill",
    "bird.fill", "fish.fill", "ant.fill", "tortoise.fill"
  ]

  static func generate() -> CardFlipDetectionChallenge {
    let originals = Array(symbolPool.shuffled().prefix(4))
    let changedIndex = Int.random(in: 0..<4)
    let replacementPool = symbolPool.filter { !originals.contains($0) }
    let replacement = replacementPool.randomElement() ?? "sparkles"

    var swapped = originals
    swapped[changedIndex] = replacement

    return CardFlipDetectionChallenge(
      originalSymbols: originals,
      swappedSymbols: swapped,
      changedIndex: changedIndex
    )
  }
}
