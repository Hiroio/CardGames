//
//  CardRhythmFlashTestViewModel.swift
//  DragonPlay
//

import Foundation

enum CardRhythmFlashPhase: Equatable {
  case idle
  case demo
  case playing
  case summary
}

@MainActor
@Observable
final class CardRhythmFlashTestViewModel {
  var session = CardRoundSession()
  var phase: CardRhythmFlashPhase = .idle
  var challenge: CardRhythmFlashChallenge?
  var activeIndex: Int?
  var userProgress = 0
  var replayMs = 0
  var wasSuccessful = false

  private var demoTask: Task<Void, Never>?
  private var tapFlashTask: Task<Void, Never>?
  private var replayStartTime: Date?
  private var answered = false
  private var acceptsInput = false

  private let cellCount = 4

  var isSessionActive: Bool { phase == .demo || phase == .playing }
  var answerFlash: AnswerFlashKind? { session.answerFlash }
  var finalScore: Int { session.sessionScore }

  var statusText: String {
    switch phase {
    case .idle: "Watch the flash, then replay it"
    case .demo: "Memorize the rhythm…"
    case .playing: "Tap the same order (\(userProgress)/\(challenge?.sequence.count ?? 0))"
    case .summary: wasSuccessful ? "Sequence replayed" : "Wrong step"
    }
  }

  func cardState(at index: Int) -> CardFaceState {
    guard let activeIndex, activeIndex == index else { return .faceDown }
    switch phase {
    case .demo: return .highlight
    case .playing: return .selected
    default: return .faceDown
    }
  }

  func symbol(at index: Int) -> String? {
    guard activeIndex == index, let challenge else { return nil }
    return challenge.symbols[index]
  }

  func isInteractive(at index: Int) -> Bool {
    phase == .playing && acceptsInput && !answered
  }

  func start() {
    guard SessionManager.shared.tryStartTest() else { return }
    SessionManager.shared.consumeTestSession()

    cancelTasks()
    challenge = CardRhythmFlashGenerator.generate()
    activeIndex = nil
    userProgress = 0
    replayMs = 0
    wasSuccessful = false
    answered = false
    acceptsInput = false
    replayStartTime = nil
    session.begin()
    phase = .demo
    runDemo()
  }

  func reset() {
    cancelTasks()
    session.reset()
    phase = .idle
    challenge = nil
    activeIndex = nil
    userProgress = 0
    replayMs = 0
    wasSuccessful = false
    answered = false
    acceptsInput = false
    replayStartTime = nil
  }

  func tap(index: Int) {
    guard phase == .playing, acceptsInput, let challenge, !answered else { return }

    if replayStartTime == nil {
      replayStartTime = .now
    }

    guard index == challenge.sequence[userProgress] else {
      finish(success: false)
      return
    }

    userProgress += 1
    flashCell(index)

    if userProgress >= challenge.sequence.count {
      finish(success: true)
    }
  }

  private func runDemo() {
    guard let challenge else { return }

    demoTask = Task {
      try? await Task.sleep(for: .milliseconds(AppLimits.cardDealSettleMs))
      guard !Task.isCancelled, phase == .demo else { return }

      for stepIndex in challenge.sequence {
        activeIndex = stepIndex
        SoundManager.playCardFlip()
        HapticManager.light()

        try? await Task.sleep(for: .milliseconds(AppLimits.rhythmFlashFlipInMs))
        guard !Task.isCancelled, phase == .demo else { return }

        try? await Task.sleep(for: .milliseconds(AppLimits.rhythmFlashStepFaceUpMs))
        guard !Task.isCancelled, phase == .demo else { return }

        activeIndex = nil

        try? await Task.sleep(for: .milliseconds(AppLimits.rhythmFlashFlipOutMs))
        guard !Task.isCancelled, phase == .demo else { return }

        try? await Task.sleep(for: .milliseconds(AppLimits.rhythmFlashStepGapMs))
        guard !Task.isCancelled, phase == .demo else { return }
      }

      beginReplay()
    }
  }

  private func beginReplay() {
    phase = .playing
    acceptsInput = true
    userProgress = 0
    activeIndex = nil
    replayStartTime = nil
  }

  private func flashCell(_ index: Int) {
    tapFlashTask?.cancel()
    activeIndex = index
    SoundManager.playCardFlip()
    HapticManager.light()

    tapFlashTask = Task {
      try? await Task.sleep(for: .milliseconds(AppLimits.rhythmFlashUserTapFlashMs))
      guard !Task.isCancelled, phase == .playing else { return }
      if activeIndex == index {
        activeIndex = nil
      }
    }
  }

  private func finish(success: Bool) {
    guard !answered else { return }
    answered = true
    acceptsInput = false
    cancelTasks()
    activeIndex = nil

    if let replayStartTime {
      replayMs = Int(Date().timeIntervalSince(replayStartTime) * 1000)
    }

    wasSuccessful = success
    let score = SpiritScoreEngine.rhythmFlashScore(success: success, replayMs: replayMs)
    session.sessionScore = score
    session.primaryMetric = Double(replayMs)
    phase = .summary
    session.phase = .summary

    if success {
      session.flash(.correct)
      SoundManager.playSuccess()
      HapticManager.success()
    } else {
      session.flash(.wrong)
      SoundManager.playWrong()
      HapticManager.error()
    }

    session.droppedCard = SessionFinisher.finish(
      activityType: TestType.cardRhythmFlash.rawValue,
      score: score,
      primaryMetric: Double(replayMs),
      secondaryMetric: success ? 1 : 0
    )
  }

  private func cancelTasks() {
    demoTask?.cancel()
    tapFlashTask?.cancel()
    demoTask = nil
    tapFlashTask = nil
  }
}
