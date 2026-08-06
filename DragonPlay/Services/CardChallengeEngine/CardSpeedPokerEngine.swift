//
//  CardSpeedPokerEngine.swift
//  DragonPlay
//

import Foundation

enum SpeedPokerChoice: String, CaseIterable {
  case higher
  case lower
  case inside
  case outside

  var title: String {
    rawValue.uppercased()
  }

  var icon: String {
    switch self {
    case .higher: "arrow.up.circle.fill"
    case .lower: "arrow.down.circle.fill"
    case .inside: "arrow.left.and.right.circle.fill"
    case .outside: "arrow.up.left.and.arrow.down.right.circle.fill"
    }
  }
}

struct SpeedPokerRound: Identifiable {
  let id = UUID()
  let leftPip: Int
  let centerPip: Int?
  let rightPip: Int
  let usesBetweenLogic: Bool

  func isCorrect(choice: SpeedPokerChoice) -> Bool {
    if usesBetweenLogic, let centerPip {
      let low = min(leftPip, centerPip)
      let high = max(leftPip, centerPip)
      switch choice {
      case .inside: return rightPip > low && rightPip < high
      case .outside: return rightPip < low || rightPip > high
      default: return false
      }
    }

    switch choice {
    case .higher: return rightPip > leftPip
    case .lower: return rightPip < leftPip
    default: return false
    }
  }
}

struct SpeedPokerSessionConfig {
  let decisionCount: Int
  let timerMs: Int?
  let usesBetweenLogic: Bool
  let rounds: [SpeedPokerRound]

  static func make(difficulty: CardDifficulty) -> SpeedPokerSessionConfig {
    switch difficulty {
    case .easy:
      return build(decisions: 15, timerMs: nil, usesBetweenLogic: false)
    case .medium:
      return build(decisions: 25, timerMs: AppLimits.speedPokerDecisionMs, usesBetweenLogic: false)
    case .hard:
      return build(decisions: 20, timerMs: AppLimits.speedPokerDecisionMs, usesBetweenLogic: true)
    }
  }

  private static func build(
    decisions: Int,
    timerMs: Int?,
    usesBetweenLogic: Bool
  ) -> SpeedPokerSessionConfig {
    let rounds = (0..<decisions).map { _ in
      if usesBetweenLogic {
        return makeBetweenRound()
      }
      return makeCompareRound()
    }
    return SpeedPokerSessionConfig(
      decisionCount: decisions,
      timerMs: timerMs,
      usesBetweenLogic: usesBetweenLogic,
      rounds: rounds
    )
  }

  private static func makeCompareRound() -> SpeedPokerRound {
    let left = Int.random(in: 1...10)
    var right = Int.random(in: 1...10)
    if right == left {
      right = left == 10 ? left - 1 : left + 1
    }
    return SpeedPokerRound(leftPip: left, centerPip: nil, rightPip: right, usesBetweenLogic: false)
  }

  private static func makeBetweenRound() -> SpeedPokerRound {
    let left = Int.random(in: 1...10)
    var center = Int.random(in: 1...10)
    while abs(left - center) < 2 {
      center = Int.random(in: 1...10)
    }

    let low = min(left, center)
    let high = max(left, center)
    let inside = Bool.random()
    let right: Int
    if inside {
      right = Int.random(in: (low + 1)..<high)
    } else {
      right = Bool.random()
        ? Int.random(in: 1...low)
        : Int.random(in: high...10)
    }

    return SpeedPokerRound(
      leftPip: left,
      centerPip: center,
      rightPip: right,
      usesBetweenLogic: true
    )
  }
}

enum SpeedPokerEngine {
  static let winAccuracyThreshold = 70

  static func score(correct: Int, total: Int) -> Int {
    guard total > 0 else { return 0 }
    let raw = (correct * 100) / total
    guard correct > 0 else { return 0 }
    return max(SpiritScoreEngine.successScoreFloor, min(100, raw))
  }
}
