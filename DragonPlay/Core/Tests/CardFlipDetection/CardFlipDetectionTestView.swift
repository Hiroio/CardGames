//
//  CardFlipDetectionTestView.swift
//  DragonPlay
//

import SwiftUI

struct CardFlipDetectionTestView: View {
  @Environment(NavigationManager.self) private var navigation

  @State private var viewModel = CardFlipDetectionTestViewModel()
  @State private var showsDrop = false

  var body: some View {
    CardSessionShell(
      title: TestType.cardFlipDetection.title,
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
      return [("Time", TimeFormat.secondsLabel(ms: Int(max(0, Double(AppLimits.flipDetectTimeLimitMs) - Double(viewModel.timerProgress) * Double(AppLimits.flipDetectTimeLimitMs)))))]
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
        HStack(spacing: AppDesign.spacingS) {
          ForEach(0..<4, id: \.self) { _ in
            CardView(state: .faceDown, isInteractive: false)
              .frame(width: 52)
          }
        }
      }

    case .dealing, .memorizing, .hiding, .revealing, .playing:
      VStack(spacing: AppDesign.spacingS) {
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
          .padding(AppDesign.spacingS)
        }
        .padding(.horizontal, AppDesign.screenPadding)

        if viewModel.phase == .playing {
          CardAnimatedTimerBar(progress: viewModel.timerProgress)
            .padding(.horizontal, AppDesign.screenPadding)
            .transition(.opacity)
        }
      }
      .frame(maxWidth: .infinity, maxHeight: .infinity)
      .animation(AppDesign.smoothAnimation, value: viewModel.phase)

    case .summary:
      let detail: String = {
        guard let challenge = viewModel.challenge else { return "No match in time" }
        if viewModel.wasCorrect {
          let idx = challenge.changedIndex
          return "Spotted in \(TimeFormat.secondsLabel(ms: viewModel.detectionMs)) · card \(idx + 1) changed"
        }
        let idx = challenge.changedIndex
        return "Card \(idx + 1) changed after hide"
      }()

      sessionSummaryStage(
        score: viewModel.finalScore,
        metricText: detail,
        metrics: [
          ("Result", viewModel.wasCorrect ? "Hit" : "Miss"),
          ("Time", TimeFormat.secondsLabel(ms: viewModel.detectionMs)),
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
          "Memorize four face-up cards.",
          "They hide, then return — one symbol is swapped.",
          "Tap the changed card before time runs out.",
        ],
        onStart: { viewModel.start() }
      )

    case .dealing, .memorizing, .hiding, .revealing, .playing:
      EmptyView()

    case .summary:
      sessionSummaryFooter(
        onAgain: { viewModel.reset(); viewModel.start() },
        onDone: { navigation.closeTest() }
      )
    }
  }
}
