//
//  CardSpeedPokerGameView.swift
//  DragonPlay
//

import SwiftUI

struct CardSpeedPokerGameView: View {
  @Environment(NavigationManager.self) private var navigation
  @Environment(StoreKitManager.self) private var store
  @Environment(AppStorageManager.self) private var appStorage

  @State private var viewModel = CardSpeedPokerGameViewModel()
  @State private var difficulty: CardDifficulty = .easy
  @State private var showsDrop = false

  var body: some View {
    CardSessionShell(
      title: GameType.cardSpeedPoker.title,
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
    guard let config = viewModel.config else { return [] }
    switch viewModel.phase {
    case .playing, .revealing:
      return [
        ("Round", viewModel.progressText),
        ("Hits", "\(viewModel.correctCount)"),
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
        HStack(spacing: AppDesign.spacingM) {
          CardView(state: .faceUp, rankLabel: "7", isInteractive: false)
            .frame(width: 64)
          CardView(state: .faceDown, isInteractive: false)
            .frame(width: 64)
        }
      }

    case .playing, .revealing:
      if let round = viewModel.currentRound {
        VStack(spacing: AppDesign.spacingL) {
          NeonStageFrame {
            HStack(spacing: AppDesign.spacingM) {
              pipCard(value: round.leftPip, state: .faceUp)

              if let center = round.centerPip {
                pipCard(value: center, state: .faceUp)
              }

              pipCard(
                value: viewModel.rightPipVisible ? round.rightPip : nil,
                state: viewModel.rightRevealed ? .faceUp : .faceDown
              )
            }
            .padding(AppDesign.spacingM)
          }
          .padding(.horizontal, AppDesign.screenPadding)

          if viewModel.config?.timerMs != nil, viewModel.phase == .playing {
            CardAnimatedTimerBar(progress: viewModel.timerProgress)
              .padding(.horizontal, AppDesign.screenPadding)
          }
        }
      }

    case .summary:
      sessionSummaryStage(
        score: viewModel.finalScore,
        metricText: viewModel.won
          ? "\(viewModel.correctCount) correct calls"
          : "Need \(SpeedPokerEngine.winAccuracyThreshold)% accuracy to win",
        metrics: [
          ("Hits", "\(viewModel.correctCount)/\(viewModel.config?.decisionCount ?? 0)"),
          ("Accuracy", "\(viewModel.finalScore)%"),
          ("Result", viewModel.won ? "Win" : "Lose"),
        ],
        isPositive: viewModel.won
      )
    }
  }

  private func pipCard(value: Int?, state: CardFaceState) -> some View {
    CardView(
      state: state,
      rankLabel: value.map { "\($0)" },
      isInteractive: false
    )
    .frame(maxWidth: viewModel.config?.usesBetweenLogic == true ? 88 : 100)
    .frame(maxHeight: 120)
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
          "Left card shows the pip count face up.",
          "Guess if the hidden card is higher or lower.",
          "Hard mode asks inside or outside a two-card range.",
        ],
        onStart: {
          appStorage.selectedGameDifficulty = difficulty
          viewModel.start(difficulty: difficulty)
        }
      )

    case .playing:
      choiceFooter

    case .revealing:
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

  private var choiceFooter: some View {
    HStack(spacing: AppDesign.spacingM) {
      ForEach(viewModel.availableChoices, id: \.self) { choice in
        Button {
          viewModel.choose(choice)
        } label: {
          Label(choice.title, systemImage: choice.icon)
            .font(.subheadline.weight(.bold))
            .frame(maxWidth: .infinity)
        }
        .spiritAccentButton()
      }
    }
    .padding(.horizontal, AppDesign.screenPadding)
  }
}
