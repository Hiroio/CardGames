//
//  CardDeckGridView.swift
//  DragonPlay
//

import SwiftUI

struct CardDeckGridView: View {
  let columns: Int
  let spacing: CGFloat
  let items: [CardGridItem]

  /// Playing-card aspect (width / height).
  private let cardAspect: CGFloat = 2.0 / 3.0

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

  private var columnCount: Int { max(columns, 1) }

  private var rowCount: Int {
    max(1, Int(ceil(Double(items.count) / Double(columnCount))))
  }

  /// Whole-grid width/height so the board fits portrait and landscape without clipping.
  private var gridAspect: CGFloat {
    let cols = CGFloat(columnCount)
    let rows = CGFloat(rowCount)
    // Treat spacing as a fraction of card width for a stable aspect estimate.
    let gap = spacing / 56
    let widthUnits = cols + max(cols - 1, 0) * gap
    let heightUnits = rows / cardAspect + max(rows - 1, 0) * gap
    return max(0.01, widthUnits / heightUnits)
  }

  var body: some View {
    GeometryReader { geo in
      let hGaps = spacing * CGFloat(max(columnCount - 1, 0))
      let vGaps = spacing * CGFloat(max(rowCount - 1, 0))
      let maxCardWidth = max(0, (geo.size.width - hGaps) / CGFloat(columnCount))
      let maxCardHeight = max(0, (geo.size.height - vGaps) / CGFloat(rowCount))
      let cardWidth = min(maxCardWidth, maxCardHeight * cardAspect)
      let cardHeight = cardWidth / cardAspect

      let gridItems = Array(repeating: GridItem(.flexible(), spacing: spacing), count: columnCount)

      LazyVGrid(columns: gridItems, spacing: spacing) {
        ForEach(items) { item in
          CardView(
            state: item.state,
            symbol: item.symbol,
            deckCard: item.deckCard,
            isInteractive: item.isInteractive,
            onTap: item.onTap
          )
          .frame(width: cardWidth, height: cardHeight)
          .opacity(item.isVisible ? 1 : 0)
          .scaleEffect(item.isVisible ? 1 : 0.72)
          .animation(AppDesign.cardFlip, value: item.isVisible)
        }
      }
      .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
    }
    .aspectRatio(gridAspect, contentMode: .fit)
    .frame(maxWidth: .infinity, maxHeight: .infinity)
  }
}
