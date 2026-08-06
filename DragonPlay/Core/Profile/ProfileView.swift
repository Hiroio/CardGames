//
//  ProfileView.swift
//  DragonPlay
//

import SwiftUI

struct ProfileView: View {
  @Environment(StoreKitManager.self) private var store
  @Environment(AppStorageManager.self) private var appStorage
  @Environment(NavigationManager.self) private var navigation
  @Environment(\.openURL) private var openURL
  @State private var viewModel = ProfileViewModel()

  var body: some View {
    ScrollView {
      VStack(alignment: .leading, spacing: AppDesign.spacingL) {
        ScreenHeaderView(
          title: "Profile",
          subtitle: "Settings, Premium & legal",
          icon: "person.fill"
        )

        ProfileSection(title: "Activity") {
          ProfileMetricsBar(
            testsPlayed: viewModel.testsPlayed,
            gamesPlayed: viewModel.gamesPlayed,
            todayStreak: viewModel.todayStreak
          )
        }

        ProfileSection(title: "Premium") {
          if store.isPremium {
            PremiumActiveCard()
          } else {
            PremiumUpgradeCard(priceText: store.premiumPriceText) {
              store.presentPaywall()
            }
          }

          if let message = store.statusMessage, !message.isEmpty {
            Text(message)
              .font(.caption)
              .foregroundStyle(AppDesign.secondaryText)
              .padding(.top, AppDesign.spacingXS)
          }
        }

        ProfileSection(title: "System") {
          VStack(spacing: 0) {
            ProfileToggleRow(
              title: "Sound",
              subtitle: "Card flips and session feedback",
              systemName: "speaker.wave.2.fill",
              isOn: Binding(
                get: { appStorage.isSoundEnabled },
                set: { appStorage.isSoundEnabled = $0 }
              )
            )
            profileDivider
            ProfileToggleRow(
              title: "Haptics",
              subtitle: "Tactile taps and results",
              systemName: "iphone.radiowaves.left.and.right",
              isOn: Binding(
                get: { appStorage.isHapticEnabled },
                set: { appStorage.isHapticEnabled = $0 }
              )
            )
          }
          .cardPanel(padding: 0)
        }

        ProfileSection(title: "Legal") {
          VStack(spacing: 0) {
            ProfileLinkRow(
              title: "Restore Purchases",
              subtitle: "Sync Premium with your Apple ID",
              systemName: "arrow.clockwise.circle.fill",
              showsChevron: false
            ) {
              Task { await store.restorePurchases() }
            }
            profileDivider
            ProfileLinkRow(
              title: "Privacy Policy",
              subtitle: "How Dragon Play handles your data",
              systemName: "hand.raised.fill"
            ) {
              openURL(AppLinks.privacyPolicy)
            }
            profileDivider
            ProfileLinkRow(
              title: "Terms of Service",
              subtitle: "Usage terms for Dragon Play",
              systemName: "doc.text.fill"
            ) {
              openURL(AppLinks.termsOfService)
            }
            profileDivider
            ProfileLinkRow(
              title: "Contact Support",
              subtitle: AppLinks.supportEmail,
              systemName: "envelope.fill"
            ) {
              openURL(AppLinks.supportMailto)
            }
          }
          .cardPanel(padding: 0)
        }

        HStack(spacing: AppDesign.spacingS) {
          LaunchBrandMark(size: 28)
            .frame(width: 32, height: 32)
          Text(viewModel.appVersionText)
            .font(.caption)
            .foregroundStyle(AppDesign.tertiaryText)
            .lineLimit(1)
            .minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity, alignment: .center)
        .padding(.top, AppDesign.spacingS)
      }
      .padding(.horizontal, AppDesign.screenPadding)
      .padding(.top, AppDesign.spacingM)
      .padding(.bottom, AppDesign.spacingXL)
    }
    .cardTransparentScroll()
    .onAppear { viewModel.refresh() }
    .onChange(of: navigation.activityOverlayToken) { _, token in
      if token == "none" { viewModel.refresh() }
    }
    .task { await store.preparePaywall() }
  }

  private var profileDivider: some View {
    Rectangle()
      .fill(AppDesign.cardBorder.opacity(0.18))
      .frame(height: 1)
      .padding(.leading, 60)
  }
}
