//
//  View+AppModifiers.swift
//  DragonPlay
//

import SwiftUI

extension View {
  func cardTransparentScroll() -> some View {
    scrollIndicators(.hidden)
  }

  func cardPanel(padding inset: CGFloat = AppDesign.spacingL) -> some View {
    padding(inset)
      .background(AppDesign.surface, in: RoundedRectangle(cornerRadius: AppDesign.panelCorner, style: .continuous))
      .overlay {
        RoundedRectangle(cornerRadius: AppDesign.panelCorner, style: .continuous)
          .stroke(AppDesign.cardBorder.opacity(0.35), lineWidth: 1)
      }
  }

  func spiritAccentButton() -> some View {
    buttonStyle(SpiritAccentButtonStyle())
  }
}

struct SpiritAccentButtonStyle: ButtonStyle {
  func makeBody(configuration: Configuration) -> some View {
    configuration.label
      .font(.headline.weight(.semibold))
      .foregroundStyle(AppDesign.ctaTextOnAccent)
      .padding(.vertical, 16)
      .frame(maxWidth: .infinity)
      .background(AppDesign.accent, in: RoundedRectangle(cornerRadius: AppDesign.buttonCorner, style: .continuous))
      .contentShape(Rectangle())
      .opacity(configuration.isPressed ? 0.92 : 1)
      .scaleEffect(configuration.isPressed ? 0.98 : 1)
      .animation(AppDesign.cardTapSpring, value: configuration.isPressed)
  }
}
