//
//  MainNavigationView.swift
//  DragonPlay
//

import SwiftUI

struct MainNavigationView: View {
  @Environment(NavigationManager.self) private var navigation

  var body: some View {
    ZStack(alignment: .bottom) {
      ZStack {
        tabContent(for: .main)
        tabContent(for: .studio)
        tabContent(for: .collection)
        tabContent(for: .profile)
      }

      if navigation.activeTest == nil && navigation.activeGame == nil && navigation.secondaryScreen == nil {
        CustomTabBar()
      }
    }
  }

  @ViewBuilder
  private func tabContent(for screen: MainScreensEnum) -> some View {
    Group {
      switch screen {
      case .main: MainView()
      case .studio: StudioView()
      case .collection: CollectionView()
      case .profile: ProfileView()
      }
    }
    .opacity(navigation.mainScreen == screen ? 1 : 0)
    .allowsHitTesting(navigation.mainScreen == screen)
    .animation(AppDesign.tabAnimation, value: navigation.mainScreen)
  }
}
