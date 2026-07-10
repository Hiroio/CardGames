//
//  Design.swift
//  CardSpirit
//

import SwiftUI

enum AppDesign {
  static let appName = "CardSpirit"
  static let tagline = "Neon Cognition Deck"

  static let spacingXS: CGFloat = 4
  static let spacingS: CGFloat = 8
  static let spacingM: CGFloat = 12
  static let spacingL: CGFloat = 16
  static let spacingXL: CGFloat = 24
  static let spacingXXL: CGFloat = 32
  static let screenPadding: CGFloat = 20
  static let tabBarHeight: CGFloat = 56

  static let cardCorner: CGFloat = 10
  static let panelCorner: CGFloat = 14
  static let buttonCorner: CGFloat = 12
  static let tabBarCornerRadius: CGFloat = 22
  static let chipCorner: CGFloat = 8
  static let stageInset: CGFloat = 12
  static let headerHeight: CGFloat = 52
  static let footerHeight: CGFloat = 72
  static let cardAspect: CGFloat = 3 / 2

  static let background = Color(red: 0.071, green: 0.031, blue: 0.122)
  static let backgroundElevated = Color(red: 0.102, green: 0.055, blue: 0.18)
  static let surface = Color(red: 0.141, green: 0.071, blue: 0.22).opacity(0.92)

  static let primaryText = Color.white
  static let secondaryText = Color.white.opacity(0.72)
  static let tertiaryText = Color.white.opacity(0.48)

  static let accent = Color(red: 1.0, green: 0.176, blue: 0.608)
  static let accentSecondary = Color(red: 0.0, green: 0.898, blue: 1.0)
  static let accentSpark = Color(red: 1.0, green: 0.702, blue: 0.278)
  static let accentMuted = Color(red: 1.0, green: 0.176, blue: 0.608).opacity(0.18)
  static let ctaTextOnAccent = Color.white

  static let cardFace = Color(red: 0.165, green: 0.094, blue: 0.259)
  static let cardBack = Color(red: 0.118, green: 0.063, blue: 0.188)
  static let cardBackPattern = Color(red: 0.0, green: 0.898, blue: 1.0).opacity(0.22)
  static let cardBorder = Color(red: 0.0, green: 0.898, blue: 1.0).opacity(0.65)
  static let cardBorderSelected = Color(red: 1.0, green: 0.176, blue: 0.608)

  static let success = Color(red: 0.0, green: 0.898, blue: 1.0)
  static let warning = Color(red: 1.0, green: 0.302, blue: 0.431)
  static let timerTrack = Color.white.opacity(0.12)
  static let timerFill = Color(red: 1.0, green: 0.176, blue: 0.608)
  static let stageFrame = Color(red: 0.0, green: 0.898, blue: 1.0).opacity(0.45)
  static let ambientSuit = Color.white.opacity(0.04)

  static let tabAnimation: Animation = .easeInOut(duration: 0.22)
  static let springAnimation: Animation = .spring(response: 0.32, dampingFraction: 0.78)
  static let cardTapSpring: Animation = .spring(response: 0.32, dampingFraction: 0.78)
  static let cardFlip: Animation = .spring(response: 0.38, dampingFraction: 0.82)
  static let smoothAnimation: Animation = .spring(response: 0.55, dampingFraction: 0.86)
  static let phaseAnimation: Animation = .spring(response: 0.5, dampingFraction: 0.9)
  static let segmentAnimation: Animation = .spring(response: 0.34, dampingFraction: 0.82)
  static let overlayAnimation: Animation = .spring(response: 0.48, dampingFraction: 0.86)
}
