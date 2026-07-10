//
//  StatsOverlayView.swift
//  CardSpirit
//

import SwiftUI

struct StatsOverlayView: View {
  @Environment(NavigationManager.self) private var navigation

  var body: some View {
    ZStack {
      AppDesign.background.ignoresSafeArea()

      VStack(spacing: 0) {
        HStack {
          Button {
            navigation.closeSecondary()
          } label: {
            Image(systemName: "xmark")
              .font(.body.weight(.semibold))
              .foregroundStyle(AppDesign.primaryText)
              .frame(width: 40, height: 40)
              .background(AppDesign.surface, in: RoundedRectangle(cornerRadius: AppDesign.chipCorner, style: .continuous))
          }
          Spacer()
          Text("Stats")
            .font(.headline.weight(.bold))
            .foregroundStyle(AppDesign.primaryText)
          Spacer()
          Color.clear.frame(width: 40, height: 40)
        }
        .padding(.horizontal, AppDesign.screenPadding)
        .padding(.top, AppDesign.spacingS)
        .padding(.bottom, AppDesign.spacingS)

        StatsView(showsHeader: false)
      }
    }
  }
}
