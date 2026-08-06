//
//  AppLimits.swift
//  DragonPlay
//

import Foundation

enum AppLimits {
  static let freeTestsPerDay = 6
  static let freeGamesPerDay = 5
  static let cardDropScoreThreshold = 70
  static let cardDealStaggerMs = 48
  static let cardDealSettleMs = 320

  // Tests (+1s vs TZ baseline)
  static let twinScanTimeLimitMs = 4_000
  static let flipDetectMemorizeMs = 1_500
  static let flipDetectHideMs = 500
  static let flipDetectTimeLimitMs = 4_000
  static let oddOutTimeLimitMs = 3_000
  static let oddOutDealStaggerMs = 40

  // Card Rhythm Flash
  static let rhythmFlashSequenceLength = 3
  static let rhythmFlashFlipInMs = 420
  static let rhythmFlashStepFaceUpMs = 720
  static let rhythmFlashFlipOutMs = 420
  static let rhythmFlashStepGapMs = 280
  static let rhythmFlashUserTapFlashMs = 520

  // Games
  static let pairMatchingMismatchPauseMs = 1_000
  static let pairMatchingMismatchHideMs = 500
  static let pairMatchingDealStaggerMs = 45
  static let stackSortTimerPerCardMs = 1_800
  static let stackSortSwapInterval = 5
  static let speedPokerDecisionMs = 1_500
  static let speedPokerPipRevealDelayMs = 260
  static let speedPokerRevealMs = 900
  static let shiftingMemorizeMs = 4_000
  static let shiftingShiftStepMs = 520
  static let shiftingHideStaggerMs = 35
  static let shiftingAttempts = 3
  static let shiftingWrongLockMs = 1_200
  static let shiftingWinFinishMs = 1_500
}
