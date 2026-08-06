//
//  TestType.swift
//  DragonPlay
//

import Foundation

enum TestType: String, CaseIterable, Identifiable {
  case cardTwinScan
  case cardFlipDetection
  case cardOddOut
  case cardRhythmFlash

  var id: String { rawValue }

  var title: String {
    switch self {
    case .cardTwinScan: "Card Twin Scan"
    case .cardFlipDetection: "Card Flip Detection"
    case .cardOddOut: "Card Odd Out"
    case .cardRhythmFlash: "Card Rhythm Flash"
    }
  }

  var subtitle: String {
    switch self {
    case .cardTwinScan: "Find the duplicate · 3×3 · 1 round"
    case .cardFlipDetection: "Spot the swap · 1 round"
    case .cardOddOut: "Tap the odd card · 1 round"
    case .cardRhythmFlash: "Repeat the flash · 1 round"
    }
  }

  var icon: String {
    switch self {
    case .cardTwinScan: "rectangle.on.rectangle"
    case .cardFlipDetection: "eye.trianglebadge.exclamationmark"
    case .cardOddOut: "square.grid.3x1.below.line.grid.1x2"
    case .cardRhythmFlash: "metronome.fill"
    }
  }

  var thumbnailSymbol: String {
    switch self {
    case .cardTwinScan: "star.fill"
    case .cardFlipDetection: "suit.spade.fill"
    case .cardOddOut: "cloud.rain.fill"
    case .cardRhythmFlash: "bolt.fill"
    }
  }
}
