//
//  SpiritScoreCard.swift
//  CardSpirit
//

import SwiftUI

struct SpiritScoreCard: View {
  let score: Int
  let caption: String
  var showsStatsHint = false

  var body: some View {
    VStack(alignment: .leading, spacing: AppDesign.spacingM) {
      HStack(spacing: AppDesign.spacingM) {
        VStack(alignment: .leading, spacing: 4) {
          Text("SPIRIT SCORE")
            .font(.caption.weight(.bold))
            .foregroundStyle(AppDesign.tertiaryText)
          Text("\(score)")
            .font(.system(.title, design: .rounded).weight(.bold).monospacedDigit())
            .foregroundStyle(AppDesign.primaryText)
          Text(caption)
            .font(.caption.weight(.medium))
            .foregroundStyle(AppDesign.secondaryText)
        }

        Spacer(minLength: 0)

        HStack(spacing: -14) {
          miniCard(symbol: "suit.spade.fill", rotation: -10)
          miniCard(symbol: "heart.fill", rotation: 0)
          miniCard(symbol: "suit.diamond.fill", rotation: 10)
        }
      }

      if showsStatsHint {
        HStack(spacing: AppDesign.spacingS) {
          Image(systemName: "chart.bar.fill")
            .font(.caption.weight(.bold))
            .foregroundStyle(AppDesign.accentSecondary)
          Text("View full stats")
            .font(.caption.weight(.semibold))
            .foregroundStyle(AppDesign.accentSecondary)
          Spacer()
          Image(systemName: "chevron.right")
            .font(.caption.weight(.bold))
            .foregroundStyle(AppDesign.tertiaryText)
        }
        .padding(.horizontal, AppDesign.spacingS)
        .padding(.vertical, 8)
        .background(AppDesign.backgroundElevated, in: RoundedRectangle(cornerRadius: AppDesign.chipCorner, style: .continuous))
      }
    }
    .cardPanel(padding: AppDesign.spacingM)
    .overlay {
      if showsStatsHint {
        RoundedRectangle(cornerRadius: AppDesign.panelCorner, style: .continuous)
          .stroke(AppDesign.accentSecondary.opacity(0.35), lineWidth: 1)
      }
    }
  }

  private func miniCard(symbol: String, rotation: Double) -> some View {
    ZStack {
      RoundedRectangle(cornerRadius: 6, style: .continuous)
        .fill(AppDesign.cardFace)
        .frame(width: 30, height: 45)
        .overlay {
          RoundedRectangle(cornerRadius: 6, style: .continuous)
            .stroke(AppDesign.cardBorder, lineWidth: 1)
        }
      Image(systemName: symbol)
        .font(.caption2)
        .foregroundStyle(AppDesign.accentSecondary)
    }
    .rotationEffect(.degrees(rotation))
  }
}
