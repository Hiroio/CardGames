//
//  CardSpeedPokerGameViewModel.swift
//  CardSpirit
//

import Foundation
import SwiftUI

enum CardSpeedPokerPhase: Equatable {
  case idle
  case playing
  case revealing
  case summary
}

@MainActor
@Observable
final class CardSpeedPokerGameViewModel {
  var session = CardRoundSession()
  var phase: CardSpeedPokerPhase = .idle
  var config: SpeedPokerSessionConfig?
  var roundIndex = 0
  var correctCount = 0
  var won = false
  var selectedDifficulty: CardDifficulty = .easy
  var rightRevealed = false
  var rightPipVisible = false
  var lastChoiceCorrect = false

  private var timerTask: Task<Void, Never>?
  private var tickTask: Task<Void, Never>?
  private var advanceTask: Task<Void, Never>?
  private var pipRevealTask: Task<Void, Never>?
  private var timerTick = 0
  private var decisionStart: Date?
  private var isBusy = false

  var isSessionActive: Bool { phase == .playing || phase == .revealing }
  var answerFlash: AnswerFlashKind? { session.answerFlash }
  var finalScore: Int { session.sessionScore }

  var currentRound: SpeedPokerRound? {
    guard let config, roundIndex < config.rounds.count else { return nil }
    return config.rounds[roundIndex]
  }

  var progressText: String {
    guard let config else { return "0/0" }
    return "\(min(roundIndex + 1, config.decisionCount))/\(config.decisionCount)"
  }

  var timerProgress: CGFloat {
    _ = timerTick
    guard phase == .playing, let config, let limit = config.timerMs, let decisionStart else { return 0 }
    let elapsed = Date().timeIntervalSince(decisionStart)
    return min(1, CGFloat(elapsed / (Double(limit) / 1000)))
  }

  var statusText: String {
    switch phase {
    case .idle:
      return "Call higher or lower before the reveal"
    case .playing:
      if config?.usesBetweenLogic == true {
        return "Is the hidden card inside or outside the range?"
      }
      return "Will the hidden card beat the left pip?"
    case .revealing:
      return lastChoiceCorrect ? "Sharp read" : "Missed the line"
    case .summary:
      return won ? "Accuracy above the line" : "Need 70% to win"
    }
  }

  var availableChoices: [SpeedPokerChoice] {
    if config?.usesBetweenLogic == true {
      return [.inside, .outside]
    }
    return [.higher, .lower]
  }

  func start(difficulty: CardDifficulty) {
    guard SessionManager.shared.tryStartGame() else { return }
    SessionManager.shared.consumeGameSession()

    cancelTasks()
    selectedDifficulty = difficulty
    let resolved = resolvedDifficulty(difficulty)
    config = SpeedPokerSessionConfig.make(difficulty: resolved)
    roundIndex = 0
    correctCount = 0
    won = false
    rightRevealed = false
    rightPipVisible = false
    lastChoiceCorrect = false
    isBusy = false
    session.begin()
    phase = .playing
    beginDecisionWindow()
  }

  func reset() {
    cancelTasks()
    session.reset()
    phase = .idle
    config = nil
    roundIndex = 0
    correctCount = 0
    won = false
    rightRevealed = false
    rightPipVisible = false
    lastChoiceCorrect = false
    isBusy = false
    decisionStart = nil
  }

  func choose(_ choice: SpeedPokerChoice) {
    guard phase == .playing, !isBusy, let round = currentRound else { return }
    resolve(choice: choice, round: round)
  }

  private func beginDecisionWindow() {
    cancelTimerOnly()
    rightRevealed = false
    rightPipVisible = false
    decisionStart = .now
    startTimerTicks()

    guard let limit = config?.timerMs else { return }
    timerTask = Task {
      try? await Task.sleep(for: .milliseconds(limit))
      guard !Task.isCancelled, phase == .playing, !isBusy else { return }
      guard let round = currentRound else { return }
      resolve(choice: nil, round: round)
    }
  }

  private func resolve(choice: SpeedPokerChoice?, round: SpeedPokerRound) {
    isBusy = true
    cancelTimerOnly()

    let correct: Bool
    if let choice {
      correct = round.isCorrect(choice: choice)
    } else {
      correct = false
    }

    lastChoiceCorrect = correct
    if correct { correctCount += 1 }

    phase = .revealing
    rightRevealed = true
    rightPipVisible = false

    pipRevealTask?.cancel()
    pipRevealTask = Task {
      try? await Task.sleep(for: .milliseconds(AppLimits.speedPokerPipRevealDelayMs))
      guard !Task.isCancelled else { return }
      rightPipVisible = true
    }

    if correct {
      session.flash(.correct)
      SoundManager.playSuccess()
      HapticManager.success()
    } else {
      session.flash(.wrong)
      SoundManager.playWrong()
      HapticManager.error()
    }

    advanceTask = Task {
      try? await Task.sleep(for: .milliseconds(AppLimits.speedPokerRevealMs))
      guard !Task.isCancelled else { return }
      advanceRound()
    }
  }

  private func advanceRound() {
    guard let config else { return }
    roundIndex += 1
    isBusy = false

    if roundIndex >= config.decisionCount {
      completeSession()
      return
    }

    phase = .playing
    beginDecisionWindow()
  }

  private func completeSession() {
    cancelTasks()
    guard let config else { return }

    let score = SpiritScoreEngine.speedPokerScore(correct: correctCount, total: config.decisionCount)
    won = score >= SpeedPokerEngine.winAccuracyThreshold
    session.sessionScore = won ? score : score
    session.primaryMetric = Double(correctCount)
    phase = .summary
    session.phase = .summary

    if won {
      SoundManager.playGameComplete()
      HapticManager.success()
    } else {
      session.flash(.wrong)
      HapticManager.medium()
    }

    session.droppedCard = SessionFinisher.finish(
      activityType: GameType.cardSpeedPoker.rawValue,
      score: won ? score : score,
      primaryMetric: Double(correctCount),
      secondaryMetric: Double(config.decisionCount)
    )
  }

  private func startTimerTicks() {
    tickTask = Task {
      while !Task.isCancelled, phase == .playing {
        timerTick &+= 1
        try? await Task.sleep(for: .milliseconds(50))
      }
    }
  }

  private func cancelTimerOnly() {
    timerTask?.cancel()
    tickTask?.cancel()
    timerTask = nil
    tickTask = nil
  }

  private func cancelTasks() {
    cancelTimerOnly()
    advanceTask?.cancel()
    pipRevealTask?.cancel()
    advanceTask = nil
    pipRevealTask = nil
    decisionStart = nil
  }

  private func resolvedDifficulty(_ difficulty: CardDifficulty) -> CardDifficulty {
    if difficulty == .hard && !StoreKitManager.shared.isPremium { return .medium }
    return difficulty
  }
}
