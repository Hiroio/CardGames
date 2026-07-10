//
//  CardOddOutTestView.swift
//  CardSpirit
//

import SwiftUI

struct CardOddOutTestView: View {
  @Environment(NavigationManager.self) private var navigation

  @State private var viewModel = CardOddOutTestViewModel()
  @State private var showsDrop = false

  var body: some View {
    CardSessionShell(
      title: TestType.cardOddOut.title,
      subtitle: viewModel.statusText,
      chips: chips,
      answerFlash: viewModel.answerFlash,
      isSessionActive: viewModel.isSessionActive,
      isCompactLayout: viewModel.phase == .idle,
      isSummaryLayout: viewModel.phase == .summary,
      stage: { stageContent },
      footer: { footerContent }
    )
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
    case .playing:
      return [("Time", String(format: "%.1fs", max(0, Double(AppLimits.oddOutTimeLimitMs) / 1000 - Double(viewModel.timerProgress) * Double(AppLimits.oddOutTimeLimitMs) / 1000)))]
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
        CardThumbnailView(symbol: "cloud.rain.fill")
      }

    case .dealing, .playing:
      VStack(spacing: AppDesign.spacingM) {
        NeonStageFrame {
          CardDeckGridView(
            columns: 4,
            spacing: AppDesign.spacingS,
            items: (0..<4).map { index in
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
          .padding(AppDesign.spacingM)
        }
        .padding(.horizontal, AppDesign.screenPadding)

        if viewModel.phase == .playing {
          CardAnimatedTimerBar(progress: viewModel.timerProgress)
            .padding(.horizontal, AppDesign.screenPadding)
        }
      }

    case .summary:
      sessionSummaryStage(
        score: viewModel.finalScore,
        metricText: viewModel.wasCorrect
          ? "Odd card in \(viewModel.reactionMs) ms"
          : "Look for the category mismatch",
        metrics: [
          ("Result", viewModel.wasCorrect ? "Hit" : "Miss"),
          ("Time", "\(viewModel.reactionMs) ms"),
          ("Score", "\(viewModel.finalScore)%"),
        ],
        isPositive: viewModel.wasCorrect
      )
    }
  }

  @ViewBuilder
  private var footerContent: some View {
    switch viewModel.phase {
    case .idle:
      sessionIdleBottom(
        steps: [
          "Three cards share a theme — one does not.",
          "Cards flip face up, then the clock starts.",
          "Tap the odd card within 3 seconds.",
        ],
        onStart: { viewModel.start() }
      )

    case .dealing, .playing:
      EmptyView()

    case .summary:
      sessionSummaryFooter(
        onAgain: { viewModel.reset(); viewModel.start() },
        onDone: { navigation.closeTest() }
      )
    }
  }
}
