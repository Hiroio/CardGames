//
//  CardRhythmFlashGenerator.swift
//  CardSpirit
//

import Foundation

struct CardRhythmFlashChallenge: Identifiable {
  let id = UUID()
  let symbols: [String]
  let sequence: [Int]
}

enum CardRhythmFlashGenerator {
  private static let symbolPool = [
    "suit.spade.fill",
    "suit.heart.fill",
    "suit.diamond.fill",
    "suit.club.fill",
    "bolt.fill",
    "star.fill",
    "moon.fill",
    "flame.fill",
  ]

  static func generate(length: Int = AppLimits.rhythmFlashSequenceLength) -> CardRhythmFlashChallenge {
    let symbols = Array(symbolPool.shuffled().prefix(4))
    let sequence = (0..<length).map { _ in Int.random(in: 0..<4) }
    return CardRhythmFlashChallenge(symbols: symbols, sequence: sequence)
  }
}
