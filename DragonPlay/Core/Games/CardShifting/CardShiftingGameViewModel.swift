//
//  CardShiftingGameViewModel.swift
//  DragonPlay
//

import Foundation
import SwiftUI

enum CardShiftingPhase: Equatable {
  case idle
  case memorizing
  case hiding
  case shifting
  case querying
  case summary
}

@MainActor
@Observable
final class CardShiftingGameViewModel {
  var session = CardRoundSession()
  var phase: CardShiftingPhase = .idle
  var board: CardShiftBoard?
  var displaySymbols: [String] = []
  var faceStates: [CardFaceState] = []
  var shiftHighlight: ShiftOperation?
  var won = false
  var reactionMs = 0
  var attemptsLeft = AppLimits.shiftingAttempts
  var selectedDifficulty: CardDifficulty = .easy

  private var flowTask: Task<Void, Never>?
  private var wrongLockTask: Task<Void, Never>?
  private var queryReadyAt: Date?
  private var acceptsInput = false

  var isSessionActive: Bool {
    switch phase {
    case .memorizing, .hiding, .shifting, .querying: true
    default: false
    }
  }

  var answerFlash: AnswerFlashKind? { session.answerFlash }
  var finalScore: Int { session.sessionScore }

  var statusText: String {
    switch phase {
    case .idle:
      return "Track cards after the grid shifts"
    case .memorizing:
      return "Memorize every symbol"
    case .hiding:
      return "Cards flipping face down…"
    case .shifting:
      return shiftStatusText
    case .querying:
      if !acceptsInput { return "Wrong cell — locked" }
      return "Where is this symbol now? · \(attemptsLeft) left"
    case .summary:
      return won ? "You tracked the shift" : "Out of attempts"
    }
  }

  private var shiftStatusText: String {
    guard let shiftHighlight else { return "Grid shifting…" }
    switch shiftHighlight {
    case .rowRight(let row): return "Row \(row + 1) slides right"
    case .columnDown(let col): return "Column \(col + 1) slides down"
    }
  }

  func cardState(at index: Int) -> CardFaceState {
    guard faceStates.indices.contains(index) else { return .faceDown }
    return faceStates[index]
  }

  func symbol(at index: Int) -> String? {
    guard displaySymbols.indices.contains(index) else { return nil }
    let state = cardState(at: index)
    guard state == .faceUp || state == .highlight || state == .selected || state == .wrong else { return nil }
    return displaySymbols[index]
  }

  func isInteractive(at index: Int) -> Bool {
    phase == .querying && acceptsInput && faceStates[index] == .faceDown
  }

  func start(difficulty: CardDifficulty) {
    guard SessionManager.shared.tryStartGame() else { return }
    SessionManager.shared.consumeGameSession()

    cancelFlow()
    selectedDifficulty = difficulty
    let resolved = resolvedDifficulty(difficulty)
    let newBoard = CardShiftBoard.make(difficulty: resolved)
    board = newBoard
    displaySymbols = newBoard.symbols
    faceStates = Array(repeating: .faceUp, count: newBoard.cellCount)
    shiftHighlight = nil
    won = false
    reactionMs = 0
    attemptsLeft = AppLimits.shiftingAttempts
    acceptsInput = false
    queryReadyAt = nil
    session.begin()
    phase = .memorizing
    runFlow()
  }

  func reset() {
    cancelFlow()
    session.reset()
    phase = .idle
    board = nil
    displaySymbols = []
    faceStates = []
    shiftHighlight = nil
    won = false
    reactionMs = 0
    attemptsLeft = AppLimits.shiftingAttempts
    acceptsInput = false
    queryReadyAt = nil
  }

  func tap(index: Int) {
    guard phase == .querying, acceptsInput, let board else { return }
    guard faceStates[index] == .faceDown else { return }

    acceptsInput = false

    if index == board.answerIndex {
      reactionMs = elapsedSinceQueryReady()
      faceStates[index] = .highlight
      SoundManager.playCardFlip()
      session.flash(.correct)
      SoundManager.playSuccess()
      HapticManager.success()

      wrongLockTask = Task {
        try? await Task.sleep(for: .milliseconds(AppLimits.shiftingWinFinishMs))
        guard !Task.isCancelled, phase == .querying else { return }
        completeWin()
      }
      return
    }

    faceStates[index] = .wrong
    attemptsLeft -= 1
    session.flash(.wrong)
    SoundManager.playWrong()
    HapticManager.error()

    if attemptsLeft == 0 {
      reactionMs = elapsedSinceQueryReady()
      if board.answerIndex < faceStates.count {
        faceStates[board.answerIndex] = .highlight
      }
      completeLoss()
      return
    }

    wrongLockTask = Task {
      try? await Task.sleep(for: .milliseconds(AppLimits.shiftingWrongLockMs))
      guard !Task.isCancelled, phase == .querying else { return }
      acceptsInput = true
    }
  }

  private func elapsedSinceQueryReady() -> Int {
    Int(Date().timeIntervalSince(queryReadyAt ?? .now) * 1000)
  }

  private func completeWin() {
    cancelWrongLock()
    won = true
    let score = SpiritScoreEngine.shiftingScore(correct: true, reactionMs: reactionMs)
    session.sessionScore = score
    session.primaryMetric = Double(reactionMs)
    phase = .summary
    session.phase = .summary

    session.droppedCard = SessionFinisher.finish(
      activityType: GameType.cardShifting.rawValue,
      score: score,
      primaryMetric: Double(reactionMs),
      secondaryMetric: 1
    )
  }

  private func completeLoss() {
    cancelWrongLock()
    won = false
    session.sessionScore = 0
    session.primaryMetric = Double(reactionMs)
    phase = .summary
    session.phase = .summary

    session.droppedCard = SessionFinisher.finish(
      activityType: GameType.cardShifting.rawValue,
      score: 0,
      primaryMetric: Double(reactionMs),
      secondaryMetric: 0
    )
  }

  private func runFlow() {
    flowTask = Task {
      try? await Task.sleep(for: .milliseconds(AppLimits.shiftingMemorizeMs))
      guard !Task.isCancelled, phase == .memorizing else { return }
      await hideCards()

      guard !Task.isCancelled, let board else { return }
      await runShifts(board: board)

      guard !Task.isCancelled else { return }
      phase = .querying
      queryReadyAt = .now
      acceptsInput = true
    }
  }

  private func hideCards() async {
    phase = .hiding
    guard let board else { return }

    for index in 0..<board.cellCount {
      try? await Task.sleep(for: .milliseconds(AppLimits.shiftingHideStaggerMs))
      guard !Task.isCancelled, phase == .hiding else { return }
      faceStates[index] = .faceDown
      if index.isMultiple(of: 3) {
        SoundManager.playCardFlip()
      }
    }

    try? await Task.sleep(for: .milliseconds(AppLimits.cardDealSettleMs))
  }

  private func runShifts(board: CardShiftBoard) async {
    phase = .shifting
    var current = displaySymbols

    for move in board.moves {
      shiftHighlight = move
      SoundManager.playCardFlip()
      HapticManager.medium()

      withAnimation(AppDesign.cardTapSpring) {
        current = CardShiftBoard.permute(current, columns: board.columns, rows: board.rows, move: move)
        displaySymbols = current
      }

      try? await Task.sleep(for: .milliseconds(AppLimits.shiftingShiftStepMs))
      guard !Task.isCancelled, phase == .shifting else { return }
    }

    shiftHighlight = nil
    try? await Task.sleep(for: .milliseconds(180))
  }

  private func cancelWrongLock() {
    wrongLockTask?.cancel()
    wrongLockTask = nil
  }

  private func cancelFlow() {
    flowTask?.cancel()
    flowTask = nil
    cancelWrongLock()
  }

  private func resolvedDifficulty(_ difficulty: CardDifficulty) -> CardDifficulty {
    if difficulty == .hard && !StoreKitManager.shared.isPremium { return .medium }
    return difficulty
  }
}
