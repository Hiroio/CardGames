//
//  SoundManager.swift
//  CardSpirit
//

import AudioToolbox
import Foundation

enum SoundManager {
  /// Softer chime — replace `success_soft.caf` in bundle to use a custom win sound.
  private static let successFallback: SystemSoundID = 1394
  /// Gentle completion tone (was 1025 fanfare).
  private static let completeFallback: SystemSoundID = 1103

  static func playTap() {
    playSystem(1104)
  }

  static func playCardFlip() {
    playSystem(1104)
  }

  static func playSuccess() {
    playNamed("success_soft", fallback: successFallback)
  }

  static func playWrong() {
    playSystem(1053)
  }

  static func playGameComplete() {
    playNamed("complete_soft", fallback: completeFallback)
  }

  static func playCardDrop() {
    playSystem(1054)
  }

  static func playLimitBlocked() {
    playSystem(1102)
  }

  private static func playSystem(_ id: SystemSoundID) {
    guard AppStorageManager.shared.isSoundEnabled else { return }
    AudioServicesPlaySystemSound(id)
  }

  private static func playNamed(_ resource: String, fallback: SystemSoundID) {
    guard AppStorageManager.shared.isSoundEnabled else { return }

    let url =
      Bundle.main.url(forResource: resource, withExtension: "caf")
      ?? Bundle.main.url(forResource: resource, withExtension: "wav")

    guard let url else {
      AudioServicesPlaySystemSound(fallback)
      return
    }

    var soundID: SystemSoundID = 0
    let status = AudioServicesCreateSystemSoundID(url as CFURL, &soundID)
    guard status == kAudioServicesNoError else {
      AudioServicesPlaySystemSound(fallback)
      return
    }

    AudioServicesPlaySystemSound(soundID)
    DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
      AudioServicesDisposeSystemSoundID(soundID)
    }
  }
}
