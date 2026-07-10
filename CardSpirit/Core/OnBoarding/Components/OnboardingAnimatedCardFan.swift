//
//  OnboardingAnimatedCardFan.swift
//  CardSpirit
//

import SwiftUI

struct OnboardingAnimatedCardFan: View {
  private let sampleCards: [DeckCard] = [
    DeckCard(suit: .spades, rank: .ace),
    DeckCard(suit: .hearts, rank: .king),
    DeckCard(suit: .diamonds, rank: .queen),
    DeckCard(suit: .clubs, rank: .jack),
    DeckCard(suit: .spades, rank: .ten),
  ]

  @State private var faceUpIndices: Set<Int> = []
  @State private var animationTask: Task<Void, Never>?

  var body: some View {
    ZStack {
      ForEach(Array(sampleCards.enumerated()), id: \.offset) { index, card in
        CardView(
          state: faceUpIndices.contains(index) ? .faceUp : .faceDown,
          deckCard: card,
          isInteractive: false
        )
        .frame(width: 52, height: 78)
        .rotationEffect(.degrees(Double(index - 2) * 14))
        .offset(x: CGFloat(index - 2) * 18, y: CGFloat(abs(index - 2) * 4))
        .zIndex(Double(index))
      }
    }
    .frame(height: 120)
    .onAppear { startAnimation() }
    .onDisappear { animationTask?.cancel() }
  }

  private func startAnimation() {
    animationTask?.cancel()
    faceUpIndices = []

    animationTask = Task { @MainActor in
      while !Task.isCancelled {
        for index in sampleCards.indices {
          guard !Task.isCancelled else { return }
          faceUpIndices.insert(index)
          try? await Task.sleep(for: .milliseconds(180))
        }
        try? await Task.sleep(for: .milliseconds(700))
        faceUpIndices = []
        try? await Task.sleep(for: .milliseconds(450))
      }
    }
  }
}
