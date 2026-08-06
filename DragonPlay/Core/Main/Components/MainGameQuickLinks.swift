//
//  MainGameQuickLinks.swift
//  DragonPlay
//

import SwiftUI

struct MainGameQuickLinks: View {
  @Environment(NavigationManager.self) private var navigation
  @Environment(StoreKitManager.self) private var store

  private let columns = [
    GridItem(.flexible(), spacing: AppDesign.spacingS),
    GridItem(.flexible(), spacing: AppDesign.spacingS),
  ]

  var body: some View {
    VStack(alignment: .leading, spacing: AppDesign.spacingS) {
      Text("QUICK PLAY")
        .font(.caption.weight(.bold))
        .foregroundStyle(AppDesign.tertiaryText)
        .tracking(0.6)

      LazyVGrid(columns: columns, spacing: AppDesign.spacingS) {
        ForEach(GameType.allCases) { game in
          Button {
            if store.requireAccess(to: game) {
              navigation.openGame(game)
            }
          } label: {
            quickLinkCell(for: game)
          }
          .contentShape(Rectangle())
          .buttonStyle(.plain)
        }
      }
    }
  }

  private func quickLinkCell(for game: GameType) -> some View {
    HStack(spacing: AppDesign.spacingS) {
      Image(systemName: game.thumbnailSymbol)
        .font(.caption.weight(.bold))
        .foregroundStyle(AppDesign.accentSecondary)
        .frame(width: 28, height: 28)
        .background(AppDesign.accentMuted, in: RoundedRectangle(cornerRadius: 6, style: .continuous))

      VStack(alignment: .leading, spacing: 2) {
        HStack(spacing: 4) {
          Text(shortTitle(game.title))
            .font(.caption.weight(.bold))
            .foregroundStyle(AppDesign.primaryText)
            .lineLimit(1)
          if game.isPremium && !store.isPremium {
            Image(systemName: "lock.fill")
              .font(.system(size: 8, weight: .bold))
              .foregroundStyle(AppDesign.accent)
          }
        }
        Text("Play now")
          .font(.system(size: 10, weight: .medium))
          .foregroundStyle(AppDesign.tertiaryText)
      }

      Spacer(minLength: 0)

      Image(systemName: "play.fill")
        .font(.system(size: 9, weight: .bold))
        .foregroundStyle(AppDesign.tertiaryText)
    }
    .padding(AppDesign.spacingM)
    .frame(maxWidth: .infinity, minHeight: 56, alignment: .leading)
    .background(AppDesign.surface.opacity(0.85), in: RoundedRectangle(cornerRadius: AppDesign.panelCorner, style: .continuous))
    .overlay {
      RoundedRectangle(cornerRadius: AppDesign.panelCorner, style: .continuous)
        .stroke(AppDesign.cardBorder.opacity(0.32), lineWidth: 1)
    }
  }

  private func shortTitle(_ title: String) -> String {
    title.replacingOccurrences(of: "Card ", with: "")
  }
}
