//
//  CardStackSortGameViewModel.swift
//  CardSpirit
//

import Foundation
import SwiftUI

enum CardStackSortPhase: Equatable {
  case idle
  case playing
  case summary
}

@MainActor
@Observable
final class CardStackSortGameViewModel {
  var session = CardRoundSession()
  var phase: CardStackSortPhase = .idle
  var config: StackSortSessionConfig?
  var receiverOrder: [StackSortCategoryKind] = []
  var deckIndex = 0
  var correctCount = 0
  var mistakes = 0
  var lives = 0
  var won = false
  var selectedDifficulty: CardDifficulty = .easy
  var isSwappingReceivers = false
  var latestSymbolByCategory: [StackSortCategoryKind: String] = [:]

  private var timerTask: Task<Void, Never>?
  private var tickTask: Task<Void, Never>?
  private var swapTask: Task<Void, Never>?
  private var timerTick = 0
  private var cardShownAt: Date?

  var isSessionActive: Bool { phase == .playing }
  var canTapReceivers: Bool { phase == .playing && !isSwappingReceivers }
  var answerFlash: AnswerFlashKind? { session.answerFlash }
  var finalScore: Int { session.sessionScore }

  var currentCard: StackSortCard? {
    guard let config, deckIndex < config.deck.count else { return nil }
    return config.deck[deckIndex]
  }

  var progressText: String {
    guard let config else { return "0/0" }
    return "\(deckIndex)/\(config.deck.count)"
  }

  var timerProgress: CGFloat {
    _ = timerTick
    guard phase == .playing, let limit = config?.timerPerCardMs, let cardShownAt else { return 0 }
    let elapsed = Date().timeIntervalSince(cardShownAt)
    return min(1, CGFloat(elapsed / (Double(limit) / 1000)))
  }

  var statusText: String {
    switch phase {
    case .idle:
      return "Sort each card into the right column"
    case .playing:
      if isSwappingReceivers { return "Columns shifting — track the labels" }
      if config?.lives != nil { return "Tap the matching receiver · \(lives) lives left" }
      return "Tap the matching receiver"
    case .summary:
      return won ? "Deck sorted" : "Out of lives"
    }
  }

  func receiverCategory(at displayIndex: Int) -> StackSortCategoryKind? {
    guard receiverOrder.indices.contains(displayIndex) else { return nil }
    return receiverOrder[displayIndex]
  }

  func placedSymbol(for displayIndex: Int) -> String? {
    guard let category = receiverCategory(at: displayIndex) else { return nil }
    return latestSymbolByCategory[category]
  }

  func start(difficulty: CardDifficulty) {
    guard SessionManager.shared.tryStartGame() else { return }
    SessionManager.shared.consumeGameSession()

    cancelTasks()
    selectedDifficulty = difficulty
    let resolved = resolvedDifficulty(difficulty)
    let newConfig = StackSortSessionConfig.make(difficulty: resolved)
    config = newConfig
    receiverOrder = newConfig.categories
    deckIndex = 0
    correctCount = 0
    mistakes = 0
    lives = newConfig.lives ?? 0
    won = false
    isSwappingReceivers = false
    latestSymbolByCategory = [:]
    session.begin()
    phase = .playing
    beginCardTimer()
  }

  func reset() {
    cancelTasks()
    session.reset()
    phase = .idle
    config = nil
    receiverOrder = []
    deckIndex = 0
    correctCount = 0
    mistakes = 0
    lives = 0
    won = false
    isSwappingReceivers = false
    latestSymbolByCategory = [:]
    cardShownAt = nil
  }

  func tapReceiver(displayIndex: Int) {
    guard canTapReceivers, let card = currentCard else { return }
    guard let slotCategory = receiverCategory(at: displayIndex) else { return }

    cancelTimerOnly()

    if slotCategory == card.category {
      handleCorrect(category: slotCategory, symbol: card.symbol)
    } else {
      handleWrong()
    }
  }

  private func handleCorrect(category: StackSortCategoryKind, symbol: String) {
    latestSymbolByCategory[category] = symbol
    correctCount += 1
    deckIndex += 1
    session.flash(.correct)
    SoundManager.playSuccess()
    HapticManager.success()

    guard let config else { return }

    if deckIndex >= config.deck.count {
      completeWin()
      return
    }

    if let swapEvery = config.swapEvery, correctCount.isMultiple(of: swapEvery) {
      runReceiverSwap { [weak self] in
        self?.beginCardTimer()
      }
    } else {
      beginCardTimer()
    }
  }

  private func handleWrong() {
    mistakes += 1
    session.flash(.wrong)
    SoundManager.playWrong()
    HapticManager.error()

    if let config, config.lives != nil {
      lives = max(0, lives - 1)
      if lives == 0 {
        completeLoss()
        return
      }
    }

    beginCardTimer()
  }

  private func handleTimeout() {
    mistakes += 1
    session.flash(.wrong)
    SoundManager.playWrong()
    HapticManager.error()

    if let config, config.lives != nil {
      lives = max(0, lives - 1)
      if lives == 0 {
        completeLoss()
        return
      }
    }

    beginCardTimer()
  }

  private func runReceiverSwap(completion: @escaping () -> Void) {
    isSwappingReceivers = true
    SoundManager.playCardFlip()
    HapticManager.medium()

    swapTask?.cancel()
    swapTask = Task { @MainActor [weak self] in
      try? await Task.sleep(for: .milliseconds(180))
      if let self, phase == .playing {
        receiverOrder.shuffle()
        try? await Task.sleep(for: .milliseconds(520))
      }
      guard let self else { return }
      isSwappingReceivers = false
      completion()
    }
  }

  private func beginCardTimer() {
    cancelTimerOnly()
    cardShownAt = .now
    startTimerTicks()

    guard let limit = config?.timerPerCardMs else { return }
    timerTask = Task { @MainActor [weak self] in
      try? await Task.sleep(for: .milliseconds(limit))
      guard let self, !Task.isCancelled, phase == .playing, canTapReceivers else { return }
      handleTimeout()
    }
  }

  private func completeWin() {
    cancelTasks()
    guard let config else { return }
    let score = SpiritScoreEngine.stackSortScore(
      correct: correctCount,
      total: config.deck.count,
      mistakes: mistakes
    )
    won = true
    session.sessionScore = score
    session.primaryMetric = Double(correctCount)
    phase = .summary
    session.phase = .summary
    SoundManager.playGameComplete()
    HapticManager.success()
    session.droppedCard = SessionFinisher.finish(
      activityType: GameType.cardStackSort.rawValue,
      score: score,
      primaryMetric: Double(correctCount),
      secondaryMetric: Double(mistakes)
    )
  }

  private func completeLoss() {
    cancelTasks()
    won = false
    session.sessionScore = 0
    session.primaryMetric = Double(correctCount)
    phase = .summary
    session.phase = .summary
    session.flash(.wrong)
    session.droppedCard = SessionFinisher.finish(
      activityType: GameType.cardStackSort.rawValue,
      score: 0,
      primaryMetric: Double(correctCount),
      secondaryMetric: Double(mistakes)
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
    swapTask?.cancel()
    swapTask = nil
    cardShownAt = nil
    isSwappingReceivers = false
  }

  private func resolvedDifficulty(_ difficulty: CardDifficulty) -> CardDifficulty {
    if difficulty == .hard && !StoreKitManager.shared.isPremium { return .medium }
    return difficulty
  }
}
