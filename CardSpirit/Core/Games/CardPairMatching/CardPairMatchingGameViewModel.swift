//
//  CardPairMatchingGameViewModel.swift
//  CardSpirit
//

import Foundation
import SwiftUI

enum CardPairMatchingPhase: Equatable {
  case idle
  case dealing
  case playing
  case summary
}

@MainActor
@Observable
final class CardPairMatchingGameViewModel {
  var session = CardRoundSession()
  var phase: CardPairMatchingPhase = .idle
  var board: PairMatchingBoard?
  var faceStates: [CardFaceState] = []
  var dealtIndices: Set<Int> = []
  var firstPick: Int?
  var moves = 0
  var matchedPairs = 0
  var won = false
  var selectedDifficulty: CardDifficulty = .easy

  private var startedAt: Date?
  private var isBusy = false
  private var dealTask: Task<Void, Never>?

  var isSessionActive: Bool { phase == .dealing || phase == .playing }
  var answerFlash: AnswerFlashKind? { session.answerFlash }
  var finalScore: Int { session.sessionScore }

  var statusText: String {
    switch phase {
    case .idle: "Clear the table by matching pairs"
    case .dealing: "Dealing cards…"
    case .playing: "Flip two cards at a time"
    case .summary: won ? "Table cleared" : "Out of moves"
    }
  }

  func start(difficulty: CardDifficulty) {
    guard SessionManager.shared.tryStartGame() else { return }
    SessionManager.shared.consumeGameSession()

    selectedDifficulty = difficulty
    let resolved = resolvedDifficulty(difficulty)
    let newBoard = PairMatchingBoard.make(difficulty: resolved)
    board = newBoard
    faceStates = Array(repeating: .faceDown, count: newBoard.cellCount)
    dealtIndices = []
    firstPick = nil
    moves = 0
    matchedPairs = 0
    won = false
    isBusy = true
    startedAt = nil
    session.begin()
    phase = .dealing
    runDealIn(count: newBoard.cellCount)
  }

  func reset() {
    dealTask?.cancel()
    dealTask = nil
    session.reset()
    phase = .idle
    board = nil
    faceStates = []
    dealtIndices = []
    firstPick = nil
    moves = 0
    matchedPairs = 0
    won = false
    isBusy = false
    startedAt = nil
  }

  func tap(index: Int) {
    guard phase == .playing, let board, !isBusy else { return }
    guard dealtIndices.contains(index) else { return }
    guard faceStates.indices.contains(index) else { return }
    guard faceStates[index] == .faceDown else { return }

    SoundManager.playCardFlip()
    HapticManager.light()

    if let first = firstPick {
      moves += 1
      faceStates[index] = .faceUp
      isBusy = true

      if board.symbols[first] == board.symbols[index] {
        matchedPairs += 1
        SoundManager.playSuccess()
        HapticManager.success()

        Task {
          try? await Task.sleep(for: .milliseconds(450))
          guard phase == .playing else { return }
          faceStates[first] = .matched
          faceStates[index] = .matched
          firstPick = nil
          isBusy = false

          try? await Task.sleep(for: .milliseconds(280))
          guard phase == .playing else { return }
          faceStates[first] = .empty
          faceStates[index] = .empty

          if matchedPairs == board.pairCount {
            completeWin()
          }
        }
      } else {
        Task {
          try? await Task.sleep(for: .milliseconds(AppLimits.pairMatchingMismatchPauseMs))
          guard phase == .playing else { return }
          session.flash(.wrong)
          SoundManager.playWrong()
          HapticManager.error()

          try? await Task.sleep(for: .milliseconds(AppLimits.pairMatchingMismatchHideMs))
          guard phase == .playing else { return }
          faceStates[first] = .faceDown
          faceStates[index] = .faceDown
          firstPick = nil
          isBusy = false

          if selectedDifficulty == .hard, moves >= 40 {
            completeLoss()
          }
        }
      }
    } else {
      faceStates[index] = .faceUp
      firstPick = index
    }
  }

  private func runDealIn(count: Int) {
    dealTask = Task {
      for index in 0..<count {
        try? await Task.sleep(for: .milliseconds(AppLimits.pairMatchingDealStaggerMs))
        guard !Task.isCancelled, phase == .dealing else { return }
        dealtIndices.insert(index)
        if index.isMultiple(of: 4) {
          SoundManager.playCardFlip()
        }
      }

      try? await Task.sleep(for: .milliseconds(AppLimits.cardDealSettleMs + 1_000))
      guard !Task.isCancelled, phase == .dealing else { return }
      startedAt = .now
      isBusy = false
      phase = .playing
    }
  }

  private func completeWin() {
    guard let board else { return }
    let elapsed = Int((startedAt.map { Date().timeIntervalSince($0) } ?? 0) * 1000)
    let score = SpiritScoreEngine.pairMatchingScore(
      won: true,
      moves: moves,
      parMoves: board.pairCount
    )
    won = true
    session.sessionScore = score
    session.primaryMetric = Double(moves)
    phase = .summary
    session.phase = .summary
    session.flash(.correct)
    SoundManager.playGameComplete()
    HapticManager.success()
    session.droppedCard = SessionFinisher.finish(
      activityType: GameType.cardPairMatching.rawValue,
      score: score,
      primaryMetric: Double(moves),
      secondaryMetric: Double(elapsed)
    )
  }

  private func completeLoss() {
    let elapsed = Int((startedAt.map { Date().timeIntervalSince($0) } ?? 0) * 1000)
    won = false
    session.sessionScore = 0
    session.primaryMetric = Double(moves)
    phase = .summary
    session.phase = .summary
    session.flash(.wrong)
    session.droppedCard = SessionFinisher.finish(
      activityType: GameType.cardPairMatching.rawValue,
      score: 0,
      primaryMetric: Double(moves),
      secondaryMetric: Double(elapsed)
    )
  }

  private func resolvedDifficulty(_ difficulty: CardDifficulty) -> CardDifficulty {
    if difficulty == .hard && !StoreKitManager.shared.isPremium { return .medium }
    return difficulty
  }
}
