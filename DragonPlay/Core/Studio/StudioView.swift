//
//  StudioView.swift
//  DragonPlay
//

import SwiftUI

struct StudioView: View {
  @Environment(NavigationManager.self) private var navigation
  @Environment(StoreKitManager.self) private var store
  @Environment(SessionManager.self) private var session
  @State private var viewModel = StudioViewModel()
  @State private var refreshToken = UUID()

  private let gameColumns = [
    GridItem(.flexible(), spacing: AppDesign.spacingM),
    GridItem(.flexible(), spacing: AppDesign.spacingM),
  ]

  var body: some View {
    ScrollView {
      VStack(alignment: .leading, spacing: AppDesign.spacingL) {
        ScreenHeaderView(
          title: "Studio",
          subtitle: headerSubtitle,
          icon: "suit.spade.fill"
        )

        StudioSegmentedControl(selection: $viewModel.segment)

        switch viewModel.segment {
        case .tests:
          testsSection
        case .games:
          gamesSection
        }
      }
      .padding(.horizontal, AppDesign.screenPadding)
      .padding(.top, AppDesign.spacingM)
      .padding(.bottom, AppDesign.spacingXL)
      .animation(AppDesign.segmentAnimation, value: viewModel.segment)
    }
    .cardTransparentScroll()
    .onChange(of: navigation.activityOverlayToken) { _, token in
      if token == "none" { refreshToken = UUID() }
    }
  }

  private var headerSubtitle: String {
    _ = refreshToken
    if store.isPremium {
      switch viewModel.segment {
      case .tests: return "Unlimited test sessions · Premium active"
      case .games: return "Unlimited game sessions · Hard mode unlocked"
      }
    } else {
      switch viewModel.segment {
      case .tests: return "\(session.testsLeftToday) of \(AppLimits.freeTestsPerDay) free tests left today"
      case .games: return "\(session.gamesLeftToday) of \(AppLimits.freeGamesPerDay) free games left today"
      }
    }
  }

  private var testsSection: some View {
    LazyVStack(spacing: AppDesign.spacingM) {
      ForEach(TestType.allCases) { test in
        StudioActivityRow(
          symbol: test.thumbnailSymbol,
          title: test.title,
          subtitle: test.subtitle
        ) {
          navigation.openTest(test)
        }
      }
    }
  }

  private var gamesSection: some View {
    LazyVGrid(columns: gameColumns, spacing: AppDesign.spacingM) {
      ForEach(GameType.allCases) { game in
        StudioGameTile(
          symbol: game.thumbnailSymbol,
          title: game.title,
          subtitle: game.subtitle,
          isLocked: game.isPremium && !store.isPremium
        ) {
          if store.requireAccess(to: game) {
            navigation.openGame(game)
          }
        }
      }
    }
  }
}

struct StudioGameTile: View {
  let symbol: String
  let title: String
  let subtitle: String
  var isLocked = false
  let action: () -> Void

  var body: some View {
    Button(action: action) {
      VStack(alignment: .leading, spacing: AppDesign.spacingM) {
        CardThumbnailView(symbol: symbol)
        VStack(alignment: .leading, spacing: 4) {
          HStack {
            Text(title)
              .font(.subheadline.weight(.bold))
              .foregroundStyle(AppDesign.primaryText)
            if isLocked {
              Image(systemName: "lock.fill")
                .font(.caption2)
                .foregroundStyle(AppDesign.accent)
            }
          }
          Text(subtitle)
            .font(.caption)
            .foregroundStyle(AppDesign.secondaryText)
            .lineLimit(2)
        }
        Spacer(minLength: 0)
      }
      .frame(maxWidth: .infinity, minHeight: 150, alignment: .topLeading)
      .cardPanel(padding: AppDesign.spacingM)
    }
    .contentShape(Rectangle())
    .buttonStyle(.plain)
  }
}
