//
//  ProfileSection.swift
//  DragonPlay
//

import SwiftUI

struct ProfileSectionHeader: View {
  let title: String

  var body: some View {
    Text(title)
      .font(.caption.weight(.bold))
      .foregroundStyle(AppDesign.tertiaryText)
      .textCase(.uppercase)
      .tracking(0.8)
      .padding(.leading, 2)
  }
}

struct ProfileSection<Content: View>: View {
  let title: String
  @ViewBuilder var content: () -> Content

  var body: some View {
    VStack(alignment: .leading, spacing: AppDesign.spacingS) {
      ProfileSectionHeader(title: title)
      content()
    }
  }
}

struct ProfileLinkRow: View {
  let title: String
  let subtitle: String
  let systemName: String
  var showsChevron = true
  let action: () -> Void

  var body: some View {
    Button(action: action) {
      HStack(spacing: AppDesign.spacingM) {
        SFSymbolBadge(systemName: systemName, size: 36, iconSize: 15)

        VStack(alignment: .leading, spacing: 2) {
          Text(title)
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(AppDesign.primaryText)
          Text(subtitle)
            .font(.caption)
            .foregroundStyle(AppDesign.tertiaryText)
        }

        Spacer(minLength: 0)

        if showsChevron {
          Image(systemName: "arrow.up.right")
            .font(.caption.weight(.bold))
            .foregroundStyle(AppDesign.accentSecondary)
            .padding(8)
            .background(AppDesign.accentMuted, in: RoundedRectangle(cornerRadius: 6, style: .continuous))
        }
      }
      .padding(AppDesign.spacingM)
      .contentShape(Rectangle())
    }
    .buttonStyle(.plain)
  }
}

struct ProfileToggleRow: View {
  let title: String
  let subtitle: String
  let systemName: String
  @Binding var isOn: Bool

  var body: some View {
    HStack(spacing: AppDesign.spacingM) {
      SFSymbolBadge(systemName: systemName, size: 36, iconSize: 15)

      VStack(alignment: .leading, spacing: 2) {
        Text(title)
          .font(.subheadline.weight(.semibold))
          .foregroundStyle(AppDesign.primaryText)
        Text(subtitle)
          .font(.caption)
          .foregroundStyle(AppDesign.tertiaryText)
      }

      Spacer()

      Toggle("", isOn: $isOn)
        .labelsHidden()
        .tint(AppDesign.accent)
    }
    .padding(AppDesign.spacingM)
  }
}

struct ProfileMetricsBar: View {
  let testsPlayed: Int
  let gamesPlayed: Int
  let todayStreak: Int

  var body: some View {
    HStack(spacing: AppDesign.spacingS) {
      metricItem(icon: "checklist", title: "Tests", value: "\(testsPlayed)")
      metricItem(icon: "gamecontroller.fill", title: "Games", value: "\(gamesPlayed)")
      metricItem(icon: "flame.fill", title: "Streak", value: "\(todayStreak)", tint: AppDesign.accentSpark)
    }
    .padding(AppDesign.spacingM)
    .cardPanel(padding: AppDesign.spacingM)
  }

  private func metricItem(icon: String, title: String, value: String, tint: Color = AppDesign.accentSecondary) -> some View {
    VStack(spacing: 6) {
      Image(systemName: icon)
        .font(.caption.weight(.bold))
        .foregroundStyle(tint)
      Text(value)
        .font(.title3.weight(.bold).monospacedDigit())
        .foregroundStyle(AppDesign.primaryText)
      Text(title)
        .font(.caption2.weight(.semibold))
        .foregroundStyle(AppDesign.tertiaryText)
    }
    .frame(maxWidth: .infinity)
  }
}
