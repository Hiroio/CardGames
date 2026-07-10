//
//  CardOddOutTestViewModel.swift
//  CardSpirit
//

import Foundation

enum CardOddOutPhase: Equatable {
  case idle
  case dealing
  case playing
  case summary
}

@MainActor
@Observable
final class CardOddOutTestViewModel {
  var session = CardRoundSession()
  var phase: CardOddOutPhase = .idle
  var challenge: CardOddOutChallenge?
  var revealedIndices: Set<Int> = []
  var reactionMs = 0
  var wasCorrect = false

  private var startTime: Date?
  private var dealTask: Task<Void, Never>?
  private var timerTask: Task<Void, Never>?
  private var tickTask: Task<Void, Never>?
  private var timerTick = 0
  private var answered = false
  private var acceptsInput = false

  private let cardCount = 4

  var isSessionActive: Bool { phase == .dealing || phase == .playing }
  var answerFlash: AnswerFlashKind? { session.answerFlash }
  var finalScore: Int { session.sessionScore }

  var timerProgress: CGFloat {
    _ = timerTick
    guard phase == .playing, let startTime else { return 0 }
    let elapsed = Date().timeIntervalSince(startTime)
    return min(1, CGFloat(elapsed / (Double(AppLimits.oddOutTimeLimitMs) / 1000)))
  }

  var statusText: String {
    switch phase {
    case .idle: "Find the card that does not belong"
    case .dealing: "Cards turning face up…"
    case .playing: "Tap the odd one out"
    case .summary: wasCorrect ? "Clean category read" : "Wrong pick"
    }
  }

  func cardState(at index: Int) -> CardFaceState {
    revealedIndices.contains(index) ? .faceUp : .faceDown
  }

  func symbol(at index: Int) -> String? {
    guard revealedIndices.contains(index), let challenge else { return nil }
    return challenge.symbols[index]
  }

  func isInteractive(at index: Int) -> Bool {
    phase == .playing && acceptsInput && !answered
  }

  func start() {
    guard SessionManager.shared.tryStartTest() else { return }
    SessionManager.shared.consumeTestSession()

    cancelTasks()
    challenge = CardOddOutGenerator.generate()
    revealedIndices = []
    wasCorrect = false
    reactionMs = 0
    answered = false
    acceptsInput = false
    startTime = nil
    session.begin()
    phase = .dealing
    runDealIn()
  }

  func reset() {
    cancelTasks()
    session.reset()
    phase = .idle
    challenge = nil
    revealedIndices = []
    wasCorrect = false
    reactionMs = 0
    answered = false
    acceptsInput = false
    startTime = nil
  }

  func tap(index: Int) {
    guard phase == .playing, acceptsInput, let challenge, !answered else { return }
    finish(correct: index == challenge.oddIndex)
  }

  private func runDealIn() {
    dealTask = Task {
      for index in 0..<cardCount {
        try? await Task.sleep(for: .milliseconds(AppLimits.oddOutDealStaggerMs))
        guard !Task.isCancelled, phase == .dealing else { return }
        revealedIndices.insert(index)
        SoundManager.playCardFlip()
      }

      try? await Task.sleep(for: .milliseconds(AppLimits.cardDealSettleMs))
      guard !Task.isCancelled, phase == .dealing else { return }
      beginPlayingWindow()
    }
  }

  private func beginPlayingWindow() {
    phase = .playing
    acceptsInput = true
    startTime = .now
    startTimerTicks()

    timerTask = Task {
      try? await Task.sleep(for: .milliseconds(AppLimits.oddOutTimeLimitMs))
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
      reactionMs = Int(Date().timeIntervalSince(startTime) * 1000)
    } else {
      reactionMs = AppLimits.oddOutTimeLimitMs
    }

    wasCorrect = correct
    let score = SpiritScoreEngine.oddOutScore(correct: correct, reactionMs: reactionMs)
    session.sessionScore = score
    session.primaryMetric = Double(reactionMs)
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
      activityType: TestType.cardOddOut.rawValue,
      score: score,
      primaryMetric: Double(reactionMs),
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
    dealTask?.cancel()
    timerTask?.cancel()
    tickTask?.cancel()
    dealTask = nil
    timerTask = nil
    tickTask = nil
  }
}
