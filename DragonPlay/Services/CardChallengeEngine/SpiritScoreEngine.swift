//
//  SpiritScoreEngine.swift
//  DragonPlay
//

import Foundation

enum SpiritScoreEngine {
  static let successScoreFloor = 58

  static func twinScanScore(correct: Bool, findMs: Int) -> Int {
    guard correct else { return 0 }
    return gentleSuccess(100 - Double(findMs - 400) / 20)
  }

  static func flipDetectionScore(correct: Bool, detectionMs: Int) -> Int {
    guard correct else { return 0 }
    return gentleSuccess(100 - Double(detectionMs - 500) / 25)
  }

  static func oddOutScore(correct: Bool, reactionMs: Int) -> Int {
    guard correct else { return 0 }
    return gentleSuccess(100 - Double(reactionMs - 300) / 15)
  }

  static func rhythmFlashScore(success: Bool, replayMs: Int) -> Int {
    guard success else { return 0 }
    return gentleSuccess(100 - Double(replayMs - 800) / 30)
  }

  static func pairMatchingScore(won: Bool, moves: Int, parMoves: Int) -> Int {
    guard won else { return 0 }
    let extraMoves = max(0, moves - parMoves)
    return gentleSuccess(100 - Double(extraMoves) * 5)
  }

  static func stackSortScore(correct: Int, total: Int, mistakes: Int) -> Int {
    StackSortEngine.score(correct: correct, total: total, mistakes: mistakes)
  }

  static func speedPokerScore(correct: Int, total: Int) -> Int {
    SpeedPokerEngine.score(correct: correct, total: total)
  }

  static func shiftingScore(correct: Bool, reactionMs: Int) -> Int {
    guard correct else { return 0 }
    return gentleSuccess(100 - Double(max(0, reactionMs - 1200)) / 40)
  }

  static func aggregateSpiritScore(from results: [TrainingResult]) -> Int {
    guard !results.isEmpty else { return 0 }
    let recent = results.prefix(20)
    let avg = recent.map(\.score).reduce(0, +) / recent.count
    let collectionBonus = CollectionStore.uniqueCount * 2
    let streakBonus = SessionManager.shared.currentStreak * 3
    return min(1000, avg * 6 + collectionBonus + streakBonus)
  }

  static func caption(for score: Int) -> String {
    switch score {
    case 0..<350: return "Learning the deck"
    case 350..<650: return "Neon eye"
    case 650..<850: return "Sharp dragon"
    default: return "Card master"
    }
  }

  private static func gentleSuccess(_ raw: Double) -> Int {
    min(100, max(successScoreFloor, Int(raw.rounded())))
  }
}
