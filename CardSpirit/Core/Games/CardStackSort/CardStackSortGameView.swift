//
//  CardStackSortGameView.swift
//  CardSpirit
//

import SwiftUI

struct CardStackSortGameView: View {
  @Environment(NavigationManager.self) private var navigation
  @Environment(StoreKitManager.self) private var store
  @Environment(AppStorageManager.self) private var appStorage

  @State private var viewModel = CardStackSortGameViewModel()
  @State private var difficulty: CardDifficulty = .easy
  @State private var showsDrop = false

  var body: some View {
    CardSessionShell(
      title: GameType.cardStackSort.title,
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
    case .playing:
      var items = [
        ("Card", viewModel.progressText),
        ("Hits", "\(viewModel.correctCount)"),
      ]
      if viewModel.config?.lives != nil {
        items.append(("Lives", "\(viewModel.lives)"))
      }
      return items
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
        VStack(spacing: AppDesign.spacingM) {
          CardView(state: .faceUp, symbol: "triangle.fill", isInteractive: false)
            .frame(width: 72)
          HStack(spacing: AppDesign.spacingM) {
            receiverPreview(symbol: "triangle.fill")
            receiverPreview(symbol: "cloud.rain.fill")
          }
        }
      }

    case .playing:
      VStack(spacing: AppDesign.spacingL) {
        NeonStageFrame {
          VStack(spacing: AppDesign.spacingL) {
            if let card = viewModel.currentCard {
              CardView(state: .faceUp, symbol: card.symbol, isInteractive: false)
                .frame(maxWidth: 120)
                .padding(.top, AppDesign.spacingM)
            }

            if viewModel.config?.timerPerCardMs != nil {
              CardAnimatedTimerBar(progress: viewModel.timerProgress)
            }

            receiverRow
          }
          .padding(AppDesign.spacingM)
        }
        .padding(.horizontal, AppDesign.screenPadding)
        .animation(AppDesign.tabAnimation, value: viewModel.receiverOrder)
      }

    case .summary:
      sessionSummaryStage(
        score: viewModel.finalScore,
        metricText: viewModel.won
          ? "Sorted with \(viewModel.mistakes) mistake\(viewModel.mistakes == 1 ? "" : "s")"
          : "Watch the column labels on Hard",
        metrics: [
          ("Sorted", "\(viewModel.correctCount)"),
          ("Mistakes", "\(viewModel.mistakes)"),
          ("Score", "\(viewModel.finalScore)%"),
        ],
        isPositive: viewModel.won
      )
    }
  }

  private var receiverRow: some View {
    HStack(spacing: AppDesign.spacingS) {
      ForEach(Array(viewModel.receiverOrder.indices), id: \.self) { displayIndex in
        let category = viewModel.receiverCategory(at: displayIndex)
        Button {
          viewModel.tapReceiver(displayIndex: displayIndex)
        } label: {
          VStack(spacing: AppDesign.spacingS) {
            receiverSlot(
              symbol: viewModel.placedSymbol(for: displayIndex) ?? category?.headerSymbol ?? "questionmark",
              showsPlacedCard: viewModel.placedSymbol(for: displayIndex) != nil
            )

            Text("Sort")
              .font(.caption2.weight(.semibold))
              .foregroundStyle(AppDesign.tertiaryText)
          }
          .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(!viewModel.canTapReceivers)
      }
    }
  }

  private func receiverSlot(symbol: String, showsPlacedCard: Bool) -> some View {
    RoundedRectangle(cornerRadius: AppDesign.cardCorner, style: .continuous)
      .fill(AppDesign.cardFace)
      .aspectRatio(2 / 3, contentMode: .fit)
      .overlay {
        RoundedRectangle(cornerRadius: AppDesign.cardCorner, style: .continuous)
          .stroke(
            showsPlacedCard ? AppDesign.cardBorderSelected : AppDesign.cardBorder,
            lineWidth: showsPlacedCard ? 2 : 1.5
          )
      }
      .overlay {
        Image(systemName: symbol)
          .font(.title3.weight(.semibold))
          .foregroundStyle(AppDesign.accentSecondary)
      }
      .allowsHitTesting(false)
      .animation(AppDesign.cardFlip, value: symbol)
  }

  private func receiverPreview(symbol: String) -> some View {
    ZStack {
      RoundedRectangle(cornerRadius: AppDesign.cardCorner, style: .continuous)
        .fill(AppDesign.cardFace)
        .frame(width: 52, height: 78)
        .overlay {
          RoundedRectangle(cornerRadius: AppDesign.cardCorner, style: .continuous)
            .stroke(AppDesign.cardBorder, lineWidth: 1.5)
        }
      Image(systemName: symbol)
        .font(.body.weight(.semibold))
        .foregroundStyle(AppDesign.accentSecondary)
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
          "A face-up card appears in the deal zone.",
          "Tap the receiver column that matches its category.",
          "Medium and Hard add a timer and lives.",
        ],
        onStart: {
          appStorage.selectedGameDifficulty = difficulty
          viewModel.start(difficulty: difficulty)
        }
      )

    case .playing:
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
