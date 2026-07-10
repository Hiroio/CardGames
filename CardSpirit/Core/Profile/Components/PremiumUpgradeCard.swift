//
//  PremiumUpgradeCard.swift
//  CardSpirit
//

import SwiftUI

struct PremiumUpgradeCard: View {
  let priceText: String
  let onUpgrade: () -> Void

  var body: some View {
    VStack(alignment: .leading, spacing: AppDesign.spacingM) {
      HStack(spacing: AppDesign.spacingM) {
        ZStack {
          Circle()
            .fill(
              LinearGradient(
                colors: [AppDesign.accent.opacity(0.45), AppDesign.accentSecondary.opacity(0.2)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
              )
            )
            .frame(width: 44, height: 44)
          Image(systemName: "crown.fill")
            .font(.body.weight(.semibold))
            .foregroundStyle(AppDesign.ctaTextOnAccent)
        }

        VStack(alignment: .leading, spacing: 2) {
          Text("CardSpirit Premium")
            .font(.headline.weight(.bold))
            .foregroundStyle(AppDesign.primaryText)
          Text("One-time unlock · \(priceText)")
            .font(.caption)
            .foregroundStyle(AppDesign.secondaryText)
        }
      }

      VStack(alignment: .leading, spacing: 6) {
        premiumFeature("Unlimited daily sessions")
        premiumFeature("Hard mode on every game")
        premiumFeature("Card Shifting + full deck power")
        premiumFeature("30-day stats charts + CSV export")
      }

      Button(action: onUpgrade) {
        Label("Upgrade to Premium", systemImage: "sparkles")
          .frame(maxWidth: .infinity)
      }
      .font(.subheadline.weight(.semibold))
      .padding(.vertical, 12)
      .spiritAccentButton()
    }
    .padding(AppDesign.spacingM)
    .background(
      LinearGradient(
        colors: [
          AppDesign.accent.opacity(0.14),
          AppDesign.surface.opacity(0.95),
          AppDesign.accentSecondary.opacity(0.08),
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
      ),
      in: RoundedRectangle(cornerRadius: AppDesign.panelCorner, style: .continuous)
    )
    .overlay {
      RoundedRectangle(cornerRadius: AppDesign.panelCorner, style: .continuous)
        .stroke(
          LinearGradient(
            colors: [AppDesign.accent.opacity(0.65), AppDesign.accentSecondary.opacity(0.45)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
          ),
          lineWidth: 1.5
        )
    }
  }

  private func premiumFeature(_ text: String) -> some View {
    Label(text, systemImage: "checkmark.circle.fill")
      .font(.caption)
      .foregroundStyle(AppDesign.secondaryText)
      .symbolRenderingMode(.hierarchical)
      .tint(AppDesign.accentSecondary)
  }
}

struct PremiumActiveCard: View {
  var body: some View {
    HStack(spacing: AppDesign.spacingM) {
      SFSymbolBadge(systemName: "checkmark.seal.fill", size: 40, iconSize: 18, tint: AppDesign.accentSecondary)

      VStack(alignment: .leading, spacing: 4) {
        Text("Premium active")
          .font(.headline.weight(.bold))
          .foregroundStyle(AppDesign.primaryText)
        Text("Unlimited play, Hard mode, stats export")
          .font(.caption)
          .foregroundStyle(AppDesign.secondaryText)
      }

      Spacer(minLength: 0)
    }
    .cardPanel(padding: AppDesign.spacingM)
  }
}
