//
//  ScreenHeaderView.swift
//  DragonPlay
//

import SwiftUI

struct ScreenHeaderView: View {
  let title: String
  let subtitle: String
  let icon: String

  var body: some View {
    HStack(alignment: .top, spacing: AppDesign.spacingM) {
      ZStack {
        RoundedRectangle(cornerRadius: AppDesign.chipCorner, style: .continuous)
          .fill(AppDesign.accentMuted)
          .frame(width: 44, height: 44)
        Image(systemName: icon)
          .font(.system(size: 18, weight: .semibold))
          .foregroundStyle(AppDesign.accent)
      }

      VStack(alignment: .leading, spacing: 4) {
        Text(title)
          .font(.title2.weight(.bold))
          .foregroundStyle(AppDesign.primaryText)
        Text(subtitle)
          .font(.subheadline.weight(.medium))
          .foregroundStyle(AppDesign.secondaryText)
      }

      Spacer(minLength: 0)
    }
  }
}
