//
//  CardDeckGridView.swift
//  CardSpirit
//

import SwiftUI

struct CardDeckGridView: View {
  let columns: Int
  let spacing: CGFloat
  let items: [CardGridItem]

  struct CardGridItem: Identifiable {
    let id: Int
    let state: CardFaceState
    let symbol: String?
    let deckCard: DeckCard?
    let isInteractive: Bool
    var isVisible: Bool = true
    let onTap: (() -> Void)?
  }

  init(columns: Int, spacing: CGFloat = AppDesign.spacingM, items: [CardGridItem]) {
    self.columns = columns
    self.spacing = spacing
    self.items = items
  }

  var body: some View {
    let gridItems = Array(repeating: GridItem(.flexible(), spacing: spacing), count: columns)

    LazyVGrid(columns: gridItems, spacing: spacing) {
      ForEach(items) { item in
        CardView(
          state: item.state,
          symbol: item.symbol,
          deckCard: item.deckCard,
          isInteractive: item.isInteractive,
          onTap: item.onTap
        )
        .opacity(item.isVisible ? 1 : 0)
        .scaleEffect(item.isVisible ? 1 : 0.72)
        .animation(AppDesign.cardFlip, value: item.isVisible)
      }
    }
  }
}
