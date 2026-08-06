//
//  SessionSupport.swift
//  DragonPlay
//

import Foundation

enum CardSessionPhase: Equatable {
  case idle
  case playing
  case summary
}

enum AnswerFlashKind: Equatable {
  case correct
  case wrong
}

@MainActor
@Observable
final class CardRoundSession {
  var phase: CardSessionPhase = .idle
  var sessionScore = 0
  var primaryMetric: Double = 0
  var answerFlash: AnswerFlashKind?
  var droppedCard: DeckCard?

  func begin() {
    phase = .playing
    sessionScore = 0
    primaryMetric = 0
    answerFlash = nil
    droppedCard = nil
  }

  func reset() {
    phase = .idle
    sessionScore = 0
    primaryMetric = 0
    answerFlash = nil
    droppedCard = nil
  }

  func flash(_ kind: AnswerFlashKind) {
    answerFlash = kind
    Task {
      try? await Task.sleep(for: .milliseconds(180))
      answerFlash = nil
    }
  }
}

enum SessionFinisher {
  @MainActor
  static func finish(
    activityType: String,
    score: Int,
    primaryMetric: Double,
    secondaryMetric: Double? = nil
  ) -> DeckCard? {
    SwiftDataManager.shared.saveTrainingResult(
      activityType: activityType,
      score: score,
      primaryMetric: primaryMetric,
      secondaryMetric: secondaryMetric
    )
    SoundManager.playGameComplete()
    return CardDropEngine.grantIfEligible(sessionScore: score)
  }
}
