//
//  MainView.swift
//  CardSpirit
//

import SwiftUI

struct MainView: View {
  @Environment(NavigationManager.self) private var navigation
  @Environment(StoreKitManager.self) private var store
  @State private var viewModel = MainViewModel()

  var body: some View {
    ScrollView {
      VStack(alignment: .leading, spacing: AppDesign.spacingL) {
        ScreenHeaderView(
          title: AppDesign.appName,
          subtitle: AppDesign.tagline,
          icon: "suit.spade.fill"
        )

        Button {
          navigation.openStats()
        } label: {
          SpiritScoreCard(
            score: viewModel.spiritScore,
            caption: viewModel.spiritCaption,
            showsStatsHint: true
          )
        }
        .buttonStyle(.plain)

        TodaySpiritStrip(
          streak: viewModel.streak,
          testsLeft: store.isPremium ? "∞" : "\(viewModel.testsLeft)",
          gamesLeft: store.isPremium ? "∞" : "\(viewModel.gamesLeft)",
          uniqueCards: viewModel.uniqueCards
        )

        Button {
          navigation.selectTab(.collection)
        } label: {
          CollectionProgressRing(uniqueCount: viewModel.uniqueCards, totalCards: 36)
        }
        .buttonStyle(.plain)

        Button {
          navigation.selectTab(.studio)
        } label: {
          Label("Open Studio", systemImage: "play.fill")
            .frame(maxWidth: .infinity)
        }
        .spiritAccentButton()

        MainGameQuickLinks()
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
  }
}
