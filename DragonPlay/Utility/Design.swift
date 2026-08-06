//
//  Design.swift
//  DragonPlay
//
//  Dragon Play — black field, fire gold → orange → red (DRAGON SLOTS–inspired).
//

import SwiftUI

enum AppDesign {
  static let appName = "Dragon Play"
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

  static let background = Color.black
  static let backgroundElevated = Color(red: 18 / 255, green: 8 / 255, blue: 6 / 255)
  static let surface = Color(red: 28 / 255, green: 12 / 255, blue: 10 / 255).opacity(0.94)

  static let primaryText = Color.white
  static let secondaryText = Color.white.opacity(0.72)
  static let tertiaryText = Color.white.opacity(0.48)

  /// Fire orange (primary CTA)
  static let accent = Color(red: 1.0, green: 0.42, blue: 0.08)
  /// Deep fire red
  static let accentSecondary = Color(red: 0.85, green: 0.12, blue: 0.1)
  /// Golden yellow tip of the flame
  static let accentSpark = Color(red: 1.0, green: 0.82, blue: 0.16)
  static let accentMuted = Color(red: 1.0, green: 0.42, blue: 0.08).opacity(0.2)
  static let ctaTextOnAccent = Color.white

  static let fireGradient = LinearGradient(
    colors: [
      Color(red: 1.0, green: 0.85, blue: 0.2),
      Color(red: 1.0, green: 0.45, blue: 0.08),
      Color(red: 0.85, green: 0.1, blue: 0.08),
    ],
    startPoint: .top,
    endPoint: .bottom
  )

  static let cardFace = Color(red: 22 / 255, green: 10 / 255, blue: 8 / 255)
  static let cardBack = Color(red: 14 / 255, green: 6 / 255, blue: 5 / 255)
  static let cardBackPattern = Color(red: 1.0, green: 0.42, blue: 0.08).opacity(0.2)
  static let cardBorder = Color(red: 1.0, green: 0.55, blue: 0.15).opacity(0.7)
  static let cardBorderSelected = Color(red: 1.0, green: 0.82, blue: 0.16)

  static let success = Color(red: 1.0, green: 0.72, blue: 0.2)
  static let warning = Color(red: 1.0, green: 0.3, blue: 0.35)
  static let timerTrack = Color.white.opacity(0.12)
  static let timerFill = Color(red: 1.0, green: 0.42, blue: 0.08)
  static let stageFrame = Color(red: 1.0, green: 0.55, blue: 0.15).opacity(0.45)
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
