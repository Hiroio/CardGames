//
//  CollectionView.swift
//  CardSpirit
//

import SwiftUI

struct CollectionView: View {
  @Environment(NavigationManager.self) private var navigation
  @State private var refreshToken = UUID()

  private let columns = [
    GridItem(.flexible(), spacing: AppDesign.spacingM),
    GridItem(.flexible(), spacing: AppDesign.spacingM),
    GridItem(.flexible(), spacing: AppDesign.spacingM),
  ]

  var body: some View {
    ScrollView {
      VStack(alignment: .leading, spacing: AppDesign.spacingL) {
        ScreenHeaderView(
          title: "Deck",
          subtitle: "\(CollectionStore.uniqueCount)/36 unique · \(CollectionStore.totalCount) total",
          icon: "rectangle.stack.fill"
        )
        .id(refreshToken)

        LazyVGrid(columns: columns, spacing: AppDesign.spacingM) {
          ForEach(DeckCard.galleryOrder) { card in
            CollectionCardCell(card: card, count: CollectionStore.count(for: card))
          }
        }
        .id(refreshToken)
      }
      .padding(.horizontal, AppDesign.screenPadding)
      .padding(.top, AppDesign.spacingM)
      .padding(.bottom, AppDesign.spacingXL)
    }
    .cardTransparentScroll()
    .onAppear { refreshCollection() }
    .onChange(of: navigation.activityOverlayToken) { _, token in
      if token == "none" { refreshCollection() }
    }
  }

  private func refreshCollection() {
    refreshToken = UUID()
  }
}

private struct CollectionCardCell: View {
  let card: DeckCard
  let count: Int

  private var isOwned: Bool { count > 0 }

  var body: some View {
    ZStack(alignment: .topTrailing) {
      if isOwned {
        CardView(
          state: .faceUp,
          deckCard: card,
          isInteractive: false
        )
      } else {
        unownedCard
      }

      if count > 1 {
        Text("×\(count)")
          .font(.caption2.weight(.bold))
          .foregroundStyle(AppDesign.ctaTextOnAccent)
          .padding(.horizontal, 6)
          .padding(.vertical, 2)
          .background(AppDesign.accentSpark, in: Capsule())
          .offset(x: 4, y: -4)
      }
    }
  }

  private var unownedCard: some View {
    ZStack {
      RoundedRectangle(cornerRadius: AppDesign.cardCorner, style: .continuous)
        .fill(AppDesign.cardFace)
        .aspectRatio(2 / 3, contentMode: .fit)
        .overlay {
          RoundedRectangle(cornerRadius: AppDesign.cardCorner, style: .continuous)
            .stroke(AppDesign.cardBorder.opacity(0.5), lineWidth: 1.5)
        }

      VStack(spacing: 4) {
        Text(card.rank.label)
          .font(.caption.weight(.bold))
          .foregroundStyle(AppDesign.primaryText.opacity(0.22))
        Text(card.suit.symbol)
          .font(.title3.weight(.bold))
          .foregroundStyle(AppDesign.accentSecondary.opacity(0.18))
      }
    }
    .opacity(0.72)
  }
}
