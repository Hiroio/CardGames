//
//  SecondaryView.swift
//  DragonPlay
//

import SwiftUI

struct SecondaryView: View {
  @Environment(NavigationManager.self) private var navigation

  var body: some View {
    ZStack {
      if navigation.secondaryScreen == .stats {
        StatsOverlayView()
          .zIndex(1)
          .transition(AppTransitions.overlay)
      }

      if let test = navigation.activeTest {
        TestPlayView(type: test)
          .zIndex(2)
          .transition(AppTransitions.overlay)
      }

      if let game = navigation.activeGame {
        GamePlayView(type: game)
          .zIndex(2)
          .transition(AppTransitions.overlay)
      }
    }
    .animation(AppDesign.overlayAnimation, value: navigation.activityOverlayToken)
    .allowsHitTesting(navigation.activeTest != nil || navigation.activeGame != nil || navigation.secondaryScreen != nil)
  }
}

struct TestPlayView: View {
  let type: TestType

  var body: some View {
    switch type {
    case .cardTwinScan:
      CardTwinScanTestView()
    case .cardFlipDetection:
      CardFlipDetectionTestView()
    case .cardOddOut:
      CardOddOutTestView()
    case .cardRhythmFlash:
      CardRhythmFlashTestView()
    }
  }
}

struct GamePlayView: View {
  let type: GameType

  var body: some View {
    switch type {
    case .cardPairMatching:
      CardPairMatchingGameView()
    case .cardStackSort:
      CardStackSortGameView()
    case .cardSpeedPoker:
      CardSpeedPokerGameView()
    case .cardShifting:
      CardShiftingGameView()
    }
  }
}
