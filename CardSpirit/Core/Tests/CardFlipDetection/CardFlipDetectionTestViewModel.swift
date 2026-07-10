//
//  CardFlipDetectionTestViewModel.swift
//  CardSpirit
//

import Foundation

enum CardFlipDetectionPhase: Equatable {
  case idle
  case dealing
  case memorizing
  case hiding
  case revealing
  case playing
  case summary
}

@MainActor
@Observable
final class CardFlipDetectionTestViewModel {
  var session = CardRoundSession()
  var phase: CardFlipDetectionPhase = .idle
  var challenge: CardFlipDetectionChallenge?
  var displaySymbols: [String] = []
  var revealedIndices: Set<Int> = []
  var faceUpIndices: Set<Int> = []
  var detectionMs = 0
  var wasCorrect = false

  private var startTime: Date?
  private var flowTask: Task<Void, Never>?
  private var timerTask: Task<Void, Never>?
  private var tickTask: Task<Void, Never>?
  private var timerTick = 0
  private var answered = false
  private var acceptsInput = false

  private let cardCount = 4

  var isSessionActive: Bool {
    switch phase {
    case .dealing, .memorizing, .hiding, .revealing, .playing: true
    default: false
    }
  }

  var answerFlash: AnswerFlashKind? { session.answerFlash }
  var finalScore: Int { session.sessionScore }

  var timerProgress: CGFloat {
    _ = timerTick
    guard phase == .playing, let startTime else { return 0 }
    let elapsed = Date().timeIntervalSince(startTime)
    return min(1, CGFloat(elapsed / (Double(AppLimits.flipDetectTimeLimitMs) / 1000)))
  }

  var statusText: String {
    switch phase {
    case .idle: "Spot the card that changed"
    case .dealing: "Cards turning face up…"
    case .memorizing: "Memorize these four cards"
    case .hiding: "Look away…"
    case .revealing: "Something changed…"
    case .playing: "Tap the swapped card"
    case .summary: wasCorrect ? "Sharp memory" : "Missed the swap"
    }
  }

  func cardState(at index: Int) -> CardFaceState {
    if faceUpIndices.contains(index) { return .faceUp }
    if revealedIndices.contains(index) { return .faceDown }
    return .faceDown
  }

  func symbol(at index: Int) -> String? {
    guard faceUpIndices.contains(index) else { return nil }
    guard displaySymbols.indices.contains(index) else { return nil }
    return displaySymbols[index]
  }

  func isInteractive(at index: Int) -> Bool {
    phase == .playing && acceptsInput && !answered
  }

  func start() {
    guard SessionManager.shared.tryStartTest() else { return }
    SessionManager.shared.consumeTestSession()

    cancelTasks()
    let generated = CardFlipDetectionGenerator.generate()
    challenge = generated
    displaySymbols = generated.originalSymbols
    revealedIndices = []
    faceUpIndices = []
    wasCorrect = false
    detectionMs = 0
    answered = false
    acceptsInput = false
    startTime = nil
    session.begin()
    phase = .dealing
    runFlow()
  }

  func reset() {
    cancelTasks()
    session.reset()
    phase = .idle
    challenge = nil
    displaySymbols = []
    revealedIndices = []
    faceUpIndices = []
    wasCorrect = false
    detectionMs = 0
    answered = false
    acceptsInput = false
    startTime = nil
  }

  func tap(index: Int) {
    guard phase == .playing, acceptsInput, let challenge, !answered else { return }
    finish(correct: index == challenge.changedIndex)
  }

  private func runFlow() {
    flowTask = Task {
      for index in 0..<cardCount {
        try? await Task.sleep(for: .milliseconds(AppLimits.cardDealStaggerMs))
        guard !Task.isCancelled, phase == .dealing else { return }
        revealedIndices.insert(index)
        faceUpIndices.insert(index)
        SoundManager.playCardFlip()
      }

      try? await Task.sleep(for: .milliseconds(AppLimits.cardDealSettleMs))
      guard !Task.isCancelled else { return }
      phase = .memorizing

      try? await Task.sleep(for: .milliseconds(AppLimits.flipDetectMemorizeMs))
      guard !Task.isCancelled, phase == .memorizing else { return }

      phase = .hiding
      faceUpIndices = []
      SoundManager.playCardFlip()

      try? await Task.sleep(for: .milliseconds(AppLimits.flipDetectHideMs))
      guard !Task.isCancelled, phase == .hiding else { return }

      // Swap symbol while cards are face down — user sees the change on reveal.
      if let challenge {
        displaySymbols = challenge.swappedSymbols
      }

      phase = .revealing
      faceUpIndices = Set(0..<cardCount)
      SoundManager.playCardFlip()

      try? await Task.sleep(for: .milliseconds(AppLimits.cardDealSettleMs))
      guard !Task.isCancelled, phase == .revealing else { return }
      beginPlayingWindow()
    }
  }

  private func beginPlayingWindow() {
    phase = .playing
    acceptsInput = true
    startTime = .now
    startTimerTicks()

    timerTask = Task {
      try? await Task.sleep(for: .milliseconds(AppLimits.flipDetectTimeLimitMs))
      guard !Task.isCancelled, phase == .playing, !answered else { return }
      finish(correct: false)
    }
  }

  private func finish(correct: Bool) {
    guard !answered else { return }
    answered = true
    acceptsInput = false
    cancelTasks()

    if let startTime {
      detectionMs = Int(Date().timeIntervalSince(startTime) * 1000)
    } else {
      detectionMs = AppLimits.flipDetectTimeLimitMs
    }

    wasCorrect = correct
    let score = SpiritScoreEngine.flipDetectionScore(correct: correct, detectionMs: detectionMs)
    session.sessionScore = score
    session.primaryMetric = Double(detectionMs)
    phase = .summary
    session.phase = .summary

    if correct {
      session.flash(.correct)
      SoundManager.playSuccess()
      HapticManager.success()
    } else {
      session.flash(.wrong)
      SoundManager.playWrong()
      HapticManager.error()
    }

    session.droppedCard = SessionFinisher.finish(
      activityType: TestType.cardFlipDetection.rawValue,
      score: score,
      primaryMetric: Double(detectionMs),
      secondaryMetric: correct ? 1 : 0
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

  private func cancelTasks() {
    flowTask?.cancel()
    timerTask?.cancel()
    tickTask?.cancel()
    flowTask = nil
    timerTask = nil
    tickTask = nil
  }
}
