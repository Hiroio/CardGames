//
//  CardRhythmFlashTestView.swift
//  DragonPlay
//

import SwiftUI

struct CardRhythmFlashTestView: View {
  @Environment(NavigationManager.self) private var navigation

  @State private var viewModel = CardRhythmFlashTestViewModel()
  @State private var showsDrop = false

  var body: some View {
    CardSessionShell(
      title: TestType.cardRhythmFlash.title,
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
      return [
        ("Step", "\(viewModel.userProgress)/\(viewModel.challenge?.sequence.count ?? AppLimits.rhythmFlashSequenceLength)"),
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
        CardThumbnailView(symbol: "metronome.fill")
      }

    case .demo, .playing:
      NeonStageFrame {
        CardDeckGridView(
          columns: 2,
          spacing: AppDesign.spacingM,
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
        .padding(AppDesign.spacingS)
      }
      .padding(.horizontal, AppDesign.screenPadding)
      .frame(maxWidth: .infinity, maxHeight: .infinity)

    case .summary:
      sessionSummaryStage(
        score: viewModel.finalScore,
        metricText: viewModel.wasSuccessful
          ? "Sequence in \(TimeFormat.secondsLabel(ms: viewModel.replayMs))"
          : "First wrong tap ends the round",
        metrics: [
          ("Result", viewModel.wasSuccessful ? "Hit" : "Miss"),
          ("Replay", TimeFormat.secondsLabel(ms: viewModel.replayMs)),
          ("Score", "\(viewModel.finalScore)%"),
        ],
        isPositive: viewModel.wasSuccessful
      )
    }
  }

  @ViewBuilder
  private var footerContent: some View {
    switch viewModel.phase {
    case .idle:
      sessionIdleBottom(
        steps: [
          "Four cards flash a rhythm in order.",
          "Watch each step — then replay the sequence.",
          "One wrong tap ends the round.",
        ],
        onStart: { viewModel.start() }
      )

    case .demo, .playing:
      EmptyView()

    case .summary:
      sessionSummaryFooter(
        onAgain: { viewModel.reset(); viewModel.start() },
        onDone: { navigation.closeTest() }
      )
    }
  }
}
