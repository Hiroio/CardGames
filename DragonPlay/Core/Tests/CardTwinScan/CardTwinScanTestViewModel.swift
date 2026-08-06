//
//  CardTwinScanTestViewModel.swift
//  DragonPlay
//

import Foundation

enum CardTwinScanPhase: Equatable {
  case idle
  case dealing
  case playing
  case summary
}

@MainActor
@Observable
final class CardTwinScanTestViewModel {
  var session = CardRoundSession()
  var phase: CardTwinScanPhase = .idle
  var challenge: CardTwinScanChallenge?
  var revealedIndices: Set<Int> = []
  var findMs = 0
  var wasCorrect = false

  private var startTime: Date?
  private var dealTask: Task<Void, Never>?
  private var timerTask: Task<Void, Never>?
  private var tickTask: Task<Void, Never>?
  private var timerTick = 0
  private var answered = false
  private var acceptsInput = false

  private let gridCount = CardTwinScanGenerator.gridSize
  private var showingSwappedSymbols = false

  var isSessionActive: Bool { phase == .dealing || phase == .playing }
  var answerFlash: AnswerFlashKind? { session.answerFlash }
  var finalScore: Int { session.sessionScore }

  var timerProgress: CGFloat {
    _ = timerTick
    guard phase == .playing, let startTime else { return 0 }
    let elapsed = Date().timeIntervalSince(startTime)
    return min(1, CGFloat(elapsed / (Double(AppLimits.twinScanTimeLimitMs) / 1000)))
  }

  var statusText: String {
    switch phase {
    case .idle: "Find the matching pair"
    case .dealing: "Cards turning face up…"
    case .playing: "Tap one of the twins"
    case .summary: wasCorrect ? "Sharp scan" : "Missed the pair"
    }
  }

  func cardState(at index: Int) -> CardFaceState {
    if revealedIndices.contains(index) {
      return .faceUp
    }
    return .faceDown
  }

  func isInteractive(at index: Int) -> Bool {
    phase == .playing && acceptsInput && !answered
  }

  func start() {
    guard SessionManager.shared.tryStartTest() else { return }
    SessionManager.shared.consumeTestSession()

    cancelTasks()
    challenge = CardTwinScanGenerator.generate()
    revealedIndices = []
    wasCorrect = false
    findMs = 0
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
    findMs = 0
    answered = false
    acceptsInput = false
    startTime = nil
  }

  func tap(index: Int) {
    guard phase == .playing, acceptsInput, let challenge, !answered else { return }
    let correct = challenge.duplicateIndices.contains(index)
    finish(correct: correct)
  }

  private func runDealIn() {
    dealTask = Task {
      for index in 0..<gridCount {
        try? await Task.sleep(for: .milliseconds(AppLimits.cardDealStaggerMs))
        guard !Task.isCancelled, phase == .dealing else { return }
        revealedIndices.insert(index)
        if index.isMultiple(of: 3) {
          SoundManager.playCardFlip()
        }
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
      try? await Task.sleep(for: .milliseconds(AppLimits.twinScanTimeLimitMs))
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
      findMs = Int(Date().timeIntervalSince(startTime) * 1000)
    } else {
      findMs = AppLimits.twinScanTimeLimitMs
    }

    wasCorrect = correct
    let score = SpiritScoreEngine.twinScanScore(correct: correct, findMs: findMs)
    session.sessionScore = score
    session.primaryMetric = Double(findMs)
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
      activityType: TestType.cardTwinScan.rawValue,
      score: score,
      primaryMetric: Double(findMs),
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
