//
//  TodaySpiritStrip.swift
//  CardSpirit
//

import SwiftUI

struct TodaySpiritStrip: View {
  let streak: Int
  let testsLeft: String
  let gamesLeft: String
  let uniqueCards: Int

  var body: some View {
    HStack(spacing: AppDesign.spacingS) {
      stripCell(title: "streak", value: "\(streak)", icon: "flame.fill")
      stripCell(title: "tests", value: testsLeft, icon: "checklist")
      stripCell(title: "games", value: gamesLeft, icon: "gamecontroller.fill")
      stripCell(title: "cards", value: "\(uniqueCards)/36", icon: "suit.spade.fill")
    }
  }

  private func stripCell(title: String, value: String, icon: String) -> some View {
    VStack(spacing: 6) {
      Image(systemName: icon)
        .font(.caption.weight(.bold))
        .foregroundStyle(AppDesign.accentSecondary)
      Text(value)
        .font(.subheadline.weight(.bold).monospacedDigit())
        .foregroundStyle(AppDesign.primaryText)
      Text(title)
        .font(.caption2.weight(.semibold))
        .foregroundStyle(AppDesign.tertiaryText)
    }
    .frame(maxWidth: .infinity)
    .padding(.vertical, 12)
    .background(AppDesign.backgroundElevated, in: RoundedRectangle(cornerRadius: AppDesign.chipCorner, style: .continuous))
    .overlay {
      RoundedRectangle(cornerRadius: AppDesign.chipCorner, style: .continuous)
        .stroke(AppDesign.cardBorder.opacity(0.3), lineWidth: 1)
    }
  }
}
