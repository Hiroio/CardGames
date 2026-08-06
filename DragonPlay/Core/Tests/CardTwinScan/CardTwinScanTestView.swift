//
//  CardTwinScanTestView.swift
//  DragonPlay
//

import SwiftUI

struct CardTwinScanTestView: View {
  @Environment(NavigationManager.self) private var navigation

  @State private var viewModel = CardTwinScanTestViewModel()
  @State private var showsDrop = false

  var body: some View {
    CardSessionShell(
      title: TestType.cardTwinScan.title,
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
    case .dealing:
      return [("Status", "Dealing")]
    case .playing:
      return [("Time", TimeFormat.secondsLabel(ms: Int(max(0, Double(AppLimits.twinScanTimeLimitMs) - Double(viewModel.timerProgress) * Double(AppLimits.twinScanTimeLimitMs)))))]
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
        VStack(spacing: AppDesign.spacingS) {
          ForEach(0..<3, id: \.self) { _ in
            HStack(spacing: AppDesign.spacingS) {
              ForEach(0..<3, id: \.self) { _ in
                CardView(state: .faceDown, isInteractive: false)
                  .frame(width: 44)
              }
            }
          }
        }
      }

    case .dealing, .playing:
      if let challenge = viewModel.challenge {
        VStack(spacing: AppDesign.spacingS) {
          NeonStageFrame {
            CardDeckGridView(
              columns: CardTwinScanGenerator.columns,
              spacing: AppDesign.spacingS,
              items: challenge.symbols.enumerated().map { index, symbol in
                let faceUp = viewModel.revealedIndices.contains(index)
                return CardDeckGridView.CardGridItem(
                  id: index,
                  state: viewModel.cardState(at: index),
                  symbol: faceUp ? symbol : nil,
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
              .transition(.opacity.combined(with: .move(edge: .bottom)))
          } else {
            CardDealHintRow(revealed: viewModel.revealedIndices.count, total: challenge.symbols.count)
              .padding(.horizontal, AppDesign.screenPadding)
              .transition(.opacity)
          }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .animation(AppDesign.smoothAnimation, value: viewModel.phase)
      }

    case .summary:
      sessionSummaryStage(
        score: viewModel.finalScore,
        metricText: viewModel.wasCorrect ? "Found in \(TimeFormat.secondsLabel(ms: viewModel.findMs))" : "No match in time",
        metrics: [
          ("Result", viewModel.wasCorrect ? "Hit" : "Miss"),
          ("Time", TimeFormat.secondsLabel(ms: viewModel.findMs)),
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
          "Nine cards flip face up — then the clock starts.",
          "Find the only duplicate pair and tap it.",
          "You get one try — 4 seconds max.",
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

private struct CardDealHintRow: View {
  let revealed: Int
  let total: Int

  var body: some View {
    HStack(spacing: AppDesign.spacingS) {
      Image(systemName: "arrow.triangle.2.circlepath")
        .font(.caption.weight(.bold))
        .foregroundStyle(AppDesign.accentSecondary)
        .symbolEffect(.pulse, options: .repeating)
      Text("Revealing \(revealed)/\(total)")
        .font(.caption.weight(.semibold))
        .foregroundStyle(AppDesign.secondaryText)
      Spacer()
    }
  }
}
