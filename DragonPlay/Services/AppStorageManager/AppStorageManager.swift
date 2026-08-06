//
//  AppStorageManager.swift
//  DragonPlay
//

import Foundation

@MainActor
@Observable
final class AppStorageManager {
  static let shared = AppStorageManager()

  private enum Keys {
    static let onboarding = "dragonplay.hasCompletedOnboarding"
    static let sound = "dragonplay.isSoundEnabled"
    static let haptic = "dragonplay.isHapticEnabled"
    static let difficulty = "dragonplay.selectedGameDifficulty"
  }

  var hasCompletedOnboarding: Bool {
    didSet { UserDefaults.standard.set(hasCompletedOnboarding, forKey: Keys.onboarding) }
  }

  var isSoundEnabled: Bool {
    didSet { UserDefaults.standard.set(isSoundEnabled, forKey: Keys.sound) }
  }

  var isHapticEnabled: Bool {
    didSet { UserDefaults.standard.set(isHapticEnabled, forKey: Keys.haptic) }
  }

  var selectedGameDifficulty: CardDifficulty {
    didSet {
      UserDefaults.standard.set(selectedGameDifficulty.rawValue, forKey: Keys.difficulty)
    }
  }

  func clampDifficultyIfNeeded(isPremium: Bool) {
    if selectedGameDifficulty == .hard && !isPremium {
      selectedGameDifficulty = .medium
    }
  }

  private init() {
    let defaults = UserDefaults.standard
    hasCompletedOnboarding = defaults.bool(forKey: Keys.onboarding)
    isSoundEnabled = defaults.object(forKey: Keys.sound) as? Bool ?? true
    isHapticEnabled = defaults.object(forKey: Keys.haptic) as? Bool ?? true
    if let raw = defaults.string(forKey: Keys.difficulty),
       let difficulty = CardDifficulty(rawValue: raw) {
      selectedGameDifficulty = difficulty
    } else {
      selectedGameDifficulty = .easy
    }
  }
}
