//
//  CardView.swift
//  DragonPlay
//

import SwiftUI

struct CardView: View {
  var state: CardFaceState = .faceUp
  var symbol: String?
  var deckCard: DeckCard?
  var rankLabel: String?
  var isInteractive = true
  var usesDrawingGroup = false
  var onTap: (() -> Void)?

  @Environment(\.accessibilityReduceMotion) private var reduceMotion
  @State private var isPressed = false

  private var isFaceUp: Bool {
    switch state {
    case .faceUp, .selected, .highlight, .matched, .wrong:
      true
    default:
      false
    }
  }

  var body: some View {
    Group {
      if reduceMotion {
        flatCard
      } else {
        flippingCard
      }
    }
    .aspectRatio(2 / 3, contentMode: .fit)
    .scaleEffect(isPressed ? 0.96 : 1)
    .opacity(state == .matched ? 0.35 : 1)
    .animation(AppDesign.cardTapSpring, value: isPressed)
    .allowsHitTesting(isInteractive)
    .contentShape(RoundedRectangle(cornerRadius: AppDesign.cardCorner, style: .continuous))
    .onTapGesture {
      guard isInteractive, state != .empty, state != .disabled, state != .matched else { return }
      withAnimation(AppDesign.cardTapSpring) { isPressed = true }
      onTap?()
      DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) {
        isPressed = false
      }
    }
    .accessibilityAddTraits(isInteractive ? .isButton : [])
  }

  private var flatCard: some View {
    cardShell {
      if state == .empty {
        emptyMark
      } else if isFaceUp {
        faceContent
      } else {
        cardBackContent
      }
    }
    .animation(AppDesign.cardFlip, value: isFaceUp)
  }

  @ViewBuilder
  private var flippingCard: some View {
    let stack = ZStack {
      cardShell { cardBackContent }
        .opacity(isFaceUp ? 0 : 1)
        .rotation3DEffect(.degrees(isFaceUp ? 180 : 0), axis: (0, 1, 0), perspective: 0.55)

      cardShell { faceLayer }
        .opacity(isFaceUp ? 1 : 0)
        .rotation3DEffect(.degrees(isFaceUp ? 0 : -180), axis: (0, 1, 0), perspective: 0.55)
    }
    .animation(AppDesign.cardFlip, value: isFaceUp)

    if usesDrawingGroup {
      stack.drawingGroup()
    } else {
      stack
    }
  }

  @ViewBuilder
  private var faceLayer: some View {
    if state == .empty {
      emptyMark
    } else {
      faceContent
    }
  }

  private func cardShell<Content: View>(@ViewBuilder content: () -> Content) -> some View {
    ZStack {
      RoundedRectangle(cornerRadius: AppDesign.cardCorner, style: .continuous)
        .fill(backgroundFill)
        .overlay {
          RoundedRectangle(cornerRadius: AppDesign.cardCorner, style: .continuous)
            .stroke(borderColor, lineWidth: borderWidth)
        }
      content()
    }
  }

  private var emptyMark: some View {
    RoundedRectangle(cornerRadius: AppDesign.cardCorner, style: .continuous)
      .strokeBorder(style: StrokeStyle(lineWidth: 1, dash: [4, 4]))
      .foregroundStyle(AppDesign.cardBorder.opacity(0.25))
  }

  @ViewBuilder
  private var faceContent: some View {
    if let deckCard {
      VStack(spacing: 4) {
        Text(deckCard.rank.label)
          .font(.caption.weight(.bold))
          .foregroundStyle(deckCard.suit.tintMagenta ? AppDesign.accent : AppDesign.primaryText)
        Text(deckCard.suit.symbol)
          .font(.title2.weight(.bold))
          .foregroundStyle(deckCard.suit.tintMagenta ? AppDesign.accent : AppDesign.primaryText)
      }
    } else if let symbol {
      Image(systemName: symbol)
        .font(.title2.weight(.semibold))
        .foregroundStyle(AppDesign.accentSecondary)
        .minimumScaleFactor(0.4)
    } else if let rankLabel {
      Text(rankLabel)
        .font(.title.weight(.bold).monospacedDigit())
        .foregroundStyle(AppDesign.primaryText)
    }
  }

  private var cardBackContent: some View {
    ZStack {
      LinearGradient(
        colors: [AppDesign.cardBack, AppDesign.cardBack.opacity(0.8)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
      )
      .clipShape(RoundedRectangle(cornerRadius: AppDesign.cardCorner, style: .continuous))

      Image(systemName: "suit.spade.fill")
        .font(.title3)
        .foregroundStyle(AppDesign.cardBackPattern)
    }
  }

  private var backgroundFill: Color {
    switch state {
    case .faceDown: AppDesign.cardBack
    case .highlight: AppDesign.accentMuted
    case .wrong: AppDesign.warning.opacity(0.2)
    case .empty: .clear
    default: AppDesign.cardFace
    }
  }

  private var borderColor: Color {
    switch state {
    case .selected, .highlight: AppDesign.cardBorderSelected
    case .wrong: AppDesign.warning
    case .empty: .clear
    default: AppDesign.cardBorder
    }
  }

  private var borderWidth: CGFloat {
    switch state {
    case .selected, .highlight: 2
    default: 1.5
    }
  }
}
