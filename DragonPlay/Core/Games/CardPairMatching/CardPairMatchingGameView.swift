//
//  CardPairMatchingGameView.swift
//  DragonPlay
//

import SwiftUI

struct CardPairMatchingGameView: View {
  @Environment(NavigationManager.self) private var navigation
  @Environment(StoreKitManager.self) private var store
  @Environment(AppStorageManager.self) private var appStorage

  @State private var viewModel = CardPairMatchingGameViewModel()
  @State private var difficulty: CardDifficulty = .easy
  @State private var showsDrop = false

  var body: some View {
    CardSessionShell(
      title: GameType.cardPairMatching.title,
      subtitle: viewModel.statusText,
      chips: chips,
      answerFlash: viewModel.answerFlash,
      isSessionActive: viewModel.isSessionActive,
      isCompactLayout: viewModel.phase == .idle,
      isSummaryLayout: viewModel.phase == .summary,
      accessory: { idleAccessory },
      stage: { stageContent },
      footer: { footerContent }
    )
    .onAppear {
      appStorage.clampDifficultyIfNeeded(isPremium: store.isPremium)
      difficulty = appStorage.selectedGameDifficulty
    }
    .overlay {
      if showsDrop, let card = viewModel.session.droppedCard {
        CardDropRevealOverlay(
          card: card,
          ownedCount: CollectionStore.count(for: card),
          onCollect: { showsDrop = false }
        )
      }
    }
    .onChange(of: viewModel.phase) { _, newPhase in
      if newPhase == .summary, viewModel.session.droppedCard != nil {
        showsDrop = true
      }
    }
    .onDisappear { viewModel.reset() }
  }

  private var chips: [(label: String, value: String)] {
    guard let board = viewModel.board else { return [] }
    switch viewModel.phase {
    case .dealing, .playing:
      return [
        ("Moves", "\(viewModel.moves)"),
        ("Pairs", "\(viewModel.matchedPairs)/\(board.pairCount)"),
      ]
    case .summary:
      return []
    default:
      return []
    }
  }

  @ViewBuilder
  private var stageContent: some View {
    switch viewModel.phase {
    case .idle:
      sessionIdlePreview {
        HStack(spacing: -12) {
          CardView(state: .faceDown, isInteractive: false)
            .frame(width: 56)
          CardView(state: .faceDown, isInteractive: false)
            .frame(width: 56)
        }
      }

    case .dealing, .playing:
      if let board = viewModel.board {
        NeonStageFrame {
          CardDeckGridView(
            columns: board.columns,
            items: board.symbols.indices.map { index in
              let isDealt = viewModel.dealtIndices.contains(index)
              let state = viewModel.faceStates.indices.contains(index) ? viewModel.faceStates[index] : .faceDown
              let showSymbol = state == .faceUp || state == .selected || state == .matched
              return CardDeckGridView.CardGridItem(
                id: index,
                state: isDealt ? (state == .matched ? .empty : state) : .faceDown,
                symbol: showSymbol ? board.symbols[index] : nil,
                deckCard: nil,
                isInteractive: viewModel.phase == .playing && state == .faceDown,
                isVisible: isDealt,
                onTap: { viewModel.tap(index: index) }
              )
            }
          )
          .padding(AppDesign.spacingS)
        }
        .padding(.horizontal, AppDesign.screenPadding)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
      }

    case .summary:
      sessionSummaryStage(
        score: viewModel.finalScore,
        metricText: viewModel.won ? "Cleared in \(viewModel.moves) moves" : "Try again for a cleaner run",
        metrics: [
          ("Moves", "\(viewModel.moves)"),
          ("Score", "\(viewModel.finalScore)%"),
        ],
        isPositive: viewModel.won
      )
    }
  }

  @ViewBuilder
  private var idleAccessory: some View {
    if viewModel.phase == .idle {
      sessionIdleDifficulty(
        selection: $difficulty,
        isPremium: store.isPremium,
        onRequirePremium: { store.presentPaywall() }
      )
    }
  }

  @ViewBuilder
  private var footerContent: some View {
    switch viewModel.phase {
    case .idle:
      sessionIdleBottom(
        steps: [
          "All cards start face down.",
          "Flip two cards — matches stay, misses flip back.",
          "Clear every pair to finish.",
        ],
        onStart: {
          appStorage.selectedGameDifficulty = difficulty
          viewModel.start(difficulty: difficulty)
        }
      )

    case .dealing, .playing:
      EmptyView()

    case .summary:
      sessionSummaryFooter(
        onAgain: {
          let d = difficulty
          viewModel.reset()
          difficulty = d
          viewModel.start(difficulty: d)
        },
        onDone: { navigation.closeGame() }
      )
    }
  }
}
