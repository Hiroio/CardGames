//
//  CardShiftingGameView.swift
//  DragonPlay
//

import SwiftUI

struct CardShiftingGameView: View {
  @Environment(NavigationManager.self) private var navigation
  @Environment(StoreKitManager.self) private var store
  @Environment(AppStorageManager.self) private var appStorage

  @State private var viewModel = CardShiftingGameViewModel()
  @State private var difficulty: CardDifficulty = .easy
  @State private var showsDrop = false

  var body: some View {
    CardSessionShell(
      title: GameType.cardShifting.title,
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
    switch viewModel.phase {
    case .memorizing, .hiding, .shifting:
      if let board = viewModel.board {
        return [("Grid", "\(board.columns)×\(board.rows)")]
      }
      return []
    case .querying:
      return [
        ("Tries", "\(viewModel.attemptsLeft)"),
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
        CardDeckGridView(
          columns: 3,
          spacing: AppDesign.spacingS,
          items: (0..<9).map { index in
            CardDeckGridView.CardGridItem(
              id: index,
              state: index == 4 ? .highlight : .faceUp,
              symbol: ["star.fill", "heart.fill", "bolt.fill", "moon.fill", "flame.fill", "leaf.fill", "sun.max.fill", "cloud.rain.fill", "hare.fill"][index],
              deckCard: nil,
              isInteractive: false,
              onTap: nil
            )
          }
        )
        .frame(maxWidth: 220)
      }

    case .memorizing, .hiding, .shifting, .querying:
      if let board = viewModel.board {
        VStack(spacing: AppDesign.spacingS) {
          if viewModel.phase == .querying {
            queryPrompt(symbol: board.querySymbol)
          }

          NeonStageFrame {
            CardDeckGridView(
              columns: board.columns,
              spacing: AppDesign.spacingS,
              items: (0..<board.cellCount).map { index in
                CardDeckGridView.CardGridItem(
                  id: index,
                  state: viewModel.cardState(at: index),
                  symbol: viewModel.symbol(at: index),
                  deckCard: nil,
                  isInteractive: viewModel.isInteractive(at: index),
                  onTap: { viewModel.tap(index: index) }
                )
              }
            )
            .padding(AppDesign.spacingS)
            .animation(AppDesign.cardTapSpring, value: viewModel.displaySymbols)
          }
          .padding(.horizontal, AppDesign.screenPadding)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
      }

    case .summary:
      sessionSummaryStage(
        score: viewModel.finalScore,
        metricText: viewModel.won
          ? "Found in \(TimeFormat.secondsLabel(ms: viewModel.reactionMs))"
          : "Watch how rows and columns slide",
        metrics: [
          ("Result", viewModel.won ? "Hit" : "Miss"),
          ("Time", TimeFormat.secondsLabel(ms: viewModel.reactionMs)),
          ("Score", "\(viewModel.finalScore)%"),
        ],
        isPositive: viewModel.won
      )
    }
  }

  private func queryPrompt(symbol: String) -> some View {
    HStack(spacing: AppDesign.spacingM) {
      Image(systemName: symbol)
        .font(.title2.weight(.semibold))
        .foregroundStyle(AppDesign.accentSecondary)
        .frame(width: 48, height: 48)
        .background(AppDesign.surface, in: RoundedRectangle(cornerRadius: AppDesign.chipCorner, style: .continuous))

      Text("Where is it now?")
        .font(.headline.weight(.bold))
        .foregroundStyle(AppDesign.primaryText)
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
          "Memorize the open grid for four seconds.",
          "Cards hide, then rows or columns shift.",
          "Tap where the symbol landed — three tries, wrong picks stay open.",
        ],
        onStart: {
          appStorage.selectedGameDifficulty = difficulty
          viewModel.start(difficulty: difficulty)
        }
      )

    case .memorizing, .hiding, .shifting, .querying:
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
