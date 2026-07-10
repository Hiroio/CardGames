//
//  CardDropRevealOverlay.swift
//  CardSpirit
//

import SwiftUI

struct CardDropRevealOverlay: View {
  let card: DeckCard
  let ownedCount: Int
  let onCollect: () -> Void

  @State private var appeared = false

  var body: some View {
    ZStack {
      Color.black.opacity(0.55).ignoresSafeArea()

      VStack(spacing: AppDesign.spacingL) {
        Label("New card", systemImage: "sparkles")
          .font(.headline.weight(.bold))
          .foregroundStyle(AppDesign.accentSpark)

        CardView(state: .faceUp, deckCard: card, isInteractive: false)
          .frame(width: 110)
          .scaleEffect(appeared ? 1 : 0.6)
          .shadow(color: AppDesign.accentSecondary.opacity(0.4), radius: 16)

        if ownedCount > 1 {
          Text("×\(ownedCount) owned")
            .font(.caption.weight(.bold))
            .foregroundStyle(AppDesign.secondaryText)
        }

        Button("Collect", action: onCollect)
          .spiritAccentButton()
          .padding(.horizontal, AppDesign.spacingXL)
      }
      .padding(AppDesign.spacingXL)
      .cardPanel()
      .padding(.horizontal, AppDesign.screenPadding)
    }
    .onAppear {
      withAnimation(AppDesign.cardFlip) { appeared = true }
      SoundManager.playCardDrop()
      HapticManager.success()
    }
  }
}
