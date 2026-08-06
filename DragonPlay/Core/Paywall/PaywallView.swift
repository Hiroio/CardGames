//
//  PaywallView.swift
//  DragonPlay
//

import SwiftUI

struct PaywallView: View {
  @Environment(StoreKitManager.self) private var store
  @Environment(\.dismiss) private var dismiss
  @Environment(\.openURL) private var openURL

  var body: some View {
    ZStack {
      AppBackgroundView(showsAmbientSuits: false)

      VStack(spacing: 0) {
        ScrollView {
          VStack(spacing: AppDesign.spacingL) {
            header
            featuresCard

            if let message = store.statusMessage, !message.isEmpty {
              Text(message)
                .font(.caption)
                .foregroundStyle(store.isPremium ? AppDesign.accentSecondary : AppDesign.secondaryText)
                .multilineTextAlignment(.center)
                .padding(.horizontal, AppDesign.spacingM)
            }

            legalFooter
          }
          .padding(.horizontal, AppDesign.screenPadding)
          .padding(.top, AppDesign.spacingM)
          .padding(.bottom, AppDesign.spacingM)
        }

        VStack(spacing: AppDesign.spacingM) {
          if store.isPremium {
            premiumActiveSection
          } else {
            purchaseSection
          }
        }
        .padding(.horizontal, AppDesign.screenPadding)
        .padding(.top, AppDesign.spacingM)
        .padding(.bottom, AppDesign.spacingL)
        .background(AppDesign.background.opacity(0.98))
      }
    }
    .task { await store.preparePaywall() }
  }

  private var header: some View {
    VStack(spacing: AppDesign.spacingM) {
      ZStack(alignment: .topTrailing) {
        Circle()
          .fill(
            LinearGradient(
              colors: [AppDesign.accent.opacity(0.28), AppDesign.accentSecondary.opacity(0.12)],
              startPoint: .topLeading,
              endPoint: .bottomTrailing
            )
          )
          .frame(width: 88, height: 88)
        LaunchBrandMark(size: 64)
          .frame(width: 88, height: 88)
        Image(systemName: "crown.fill")
          .font(.caption2.weight(.bold))
          .foregroundStyle(AppDesign.ctaTextOnAccent)
          .padding(6)
          .background(AppDesign.accent, in: Circle())
          .padding(AppDesign.spacingS)
      }
      .frame(width: 88, height: 88)

      VStack(spacing: 6) {
        Text(AppDesign.appName)
          .font(.subheadline.weight(.semibold))
          .foregroundStyle(AppDesign.secondaryText)
        Text("Premium")
          .font(.title2.weight(.bold))
          .foregroundStyle(AppDesign.primaryText)
        Text("One-time unlock · no subscription")
          .font(.subheadline.weight(.medium))
          .foregroundStyle(AppDesign.secondaryText)
      }
    }
    .frame(maxWidth: .infinity)
  }

  private var featuresCard: some View {
    VStack(alignment: .leading, spacing: AppDesign.spacingM) {
      ForEach(PremiumFeature.allCases) { feature in
        HStack(alignment: .center, spacing: 12) {
          SFSymbolBadge(systemName: feature.icon, size: 34, iconSize: 14)

          Text(feature.title)
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(AppDesign.primaryText)

          Spacer(minLength: 0)

          Image(systemName: "checkmark")
            .font(.caption.weight(.bold))
            .foregroundStyle(AppDesign.accent)
        }
      }
    }
    .cardPanel()
  }

  private var premiumActiveSection: some View {
    VStack(spacing: AppDesign.spacingM) {
      Label("Premium active", systemImage: "checkmark.seal.fill")
        .font(.headline.weight(.bold))
        .foregroundStyle(AppDesign.accentSecondary)

      Button("Continue") {
        store.showingPaywall = false
        dismiss()
      }
      .spiritAccentButton()
    }
  }

  private var purchaseSection: some View {
    VStack(spacing: AppDesign.spacingM) {
      Button {
        Task { await store.purchasePremium() }
      } label: {
        Group {
          if store.isPurchasing {
            ProgressView()
              .tint(AppDesign.ctaTextOnAccent)
          } else if store.isLoadingProducts {
            ProgressView()
              .tint(AppDesign.ctaTextOnAccent)
          } else {
            VStack(spacing: 2) {
              Label("Unlock Premium", systemImage: "sparkles")
                .font(.headline.weight(.bold))
              Text(store.premiumPriceText)
                .font(.caption.weight(.semibold))
                .opacity(0.85)
            }
          }
        }
        .frame(maxWidth: .infinity)
      }
      .spiritAccentButton()
      .disabled(store.isPurchasing || store.isLoadingProducts)

      Button {
        Task { await store.restorePurchases() }
      } label: {
        Group {
          if store.isRestoring {
            ProgressView()
          } else {
            Label("Restore Purchases", systemImage: "arrow.clockwise")
          }
        }
        .frame(maxWidth: .infinity)
      }
      .font(.subheadline.weight(.semibold))
      .foregroundStyle(AppDesign.primaryText)
      .padding(.vertical, 14)
      .background(AppDesign.surface, in: RoundedRectangle(cornerRadius: AppDesign.buttonCorner, style: .continuous))
      .overlay {
        RoundedRectangle(cornerRadius: AppDesign.buttonCorner, style: .continuous)
          .stroke(AppDesign.cardBorder.opacity(0.35), lineWidth: 1)
      }
      .disabled(store.isRestoring || store.isPurchasing)

      Button("Continue Free") {
        store.showingPaywall = false
        dismiss()
      }
      .font(.subheadline.weight(.medium))
      .foregroundStyle(AppDesign.tertiaryText)
    }
  }

  private var legalFooter: some View {
    VStack(spacing: 6) {
      Text("Payment is charged to your Apple ID. Premium is a one-time purchase tied to your account.")
        .font(.caption2)
        .foregroundStyle(AppDesign.tertiaryText)
        .multilineTextAlignment(.center)

      HStack(spacing: AppDesign.spacingM) {
        Button("Privacy") { openURL(AppLinks.privacyPolicy) }
        Text("·").foregroundStyle(AppDesign.tertiaryText)
        Button("Terms") { openURL(AppLinks.termsOfService) }
      }
      .font(.caption.weight(.semibold))
      .foregroundStyle(AppDesign.secondaryText)
    }
    .padding(.top, AppDesign.spacingS)
  }
}
