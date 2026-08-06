//
//  CardSessionShell.swift
//  DragonPlay
//

import SwiftUI

struct CardSessionShell<Stage: View, Footer: View, Accessory: View>: View {
  @Environment(NavigationManager.self) private var navigation
  @Environment(\.verticalSizeClass) private var verticalSizeClass

  let title: String
  let subtitle: String
  var chips: [(label: String, value: String)] = []
  var answerFlash: AnswerFlashKind?
  var isSessionActive = false
  var isCompactLayout = false
  var isSummaryLayout = false

  @ViewBuilder let accessory: () -> Accessory
  @ViewBuilder let stage: () -> Stage
  @ViewBuilder let footer: () -> Footer

  @State private var showsExitConfirmation = false
  @State private var preGameAppeared = false

  private var isLandscapeCompact: Bool {
    verticalSizeClass == .compact
  }

  var body: some View {
    ZStack {
      AppDesign.background.ignoresSafeArea()

      if isSummaryLayout {
        summaryLayout
          .transition(AppTransitions.sessionContent)
      } else if isCompactLayout {
        compactLayout
          .transition(AppTransitions.sessionContent)
      } else {
        standardLayout
          .transition(AppTransitions.sessionContent)
      }

      AnswerFlashController(kind: answerFlash)
    }
    .animation(AppDesign.phaseAnimation, value: isCompactLayout)
    .animation(AppDesign.phaseAnimation, value: isSummaryLayout)
    .onChange(of: isCompactLayout) { _, isCompact in
      if isCompact {
        preGameAppeared = false
        withAnimation(AppDesign.overlayAnimation) {
          preGameAppeared = true
        }
      } else {
        preGameAppeared = false
      }
    }
    .onAppear {
      guard isCompactLayout else { return }
      withAnimation(AppDesign.overlayAnimation) {
        preGameAppeared = true
      }
    }
    .alert("Leave session?", isPresented: $showsExitConfirmation) {
      Button("Stay", role: .cancel) {}
      Button("Leave", role: .destructive) { exitSession() }
    } message: {
      Text("Your current progress will be lost.")
    }
  }

  private var summaryLayout: some View {
    VStack(spacing: 0) {
      sessionHeader
      ScrollView {
        stage()
          .padding(.vertical, AppDesign.spacingM)
      }
      .scrollIndicators(.hidden)
      footer()
        .padding(.horizontal, AppDesign.screenPadding)
        .padding(.bottom, AppDesign.spacingXL)
    }
  }

  private var standardLayout: some View {
    VStack(spacing: isLandscapeCompact ? AppDesign.spacingS : AppDesign.spacingM) {
      sessionHeader
      if !isLandscapeCompact {
        subtitleView
      }
      if !chips.isEmpty { chipsRow }
      stage()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .layoutPriority(1)
      footer()
        .padding(.horizontal, AppDesign.screenPadding)
        .padding(.bottom, isLandscapeCompact ? AppDesign.spacingS : AppDesign.spacingM)
    }
  }

  private var compactLayout: some View {
    VStack(spacing: 0) {
      sessionHeader
      ScrollView {
        VStack(spacing: AppDesign.spacingL) {
          preGameCenter
          preGameBottom
            .padding(.horizontal, AppDesign.screenPadding)
        }
        .padding(.vertical, AppDesign.spacingS)
        .padding(.bottom, AppDesign.spacingL)
      }
      .scrollIndicators(.hidden)
    }
  }

  private var preGameCenter: some View {
    VStack(spacing: AppDesign.spacingL) {
      subtitleView
      stage()
      accessory()
    }
    .offset(y: preGameAppeared ? 0 : 22)
    .opacity(preGameAppeared ? 1 : 0)
  }

  private var preGameBottom: some View {
    footer()
      .offset(y: preGameAppeared ? 0 : 16)
      .opacity(preGameAppeared ? 1 : 0)
  }

  private var subtitleView: some View {
    Text(subtitle)
      .font(.subheadline.weight(.medium))
      .foregroundStyle(AppDesign.secondaryText)
      .multilineTextAlignment(.center)
      .padding(.horizontal, AppDesign.screenPadding)
  }

  private var chipsRow: some View {
    HStack(spacing: AppDesign.spacingS) {
      ForEach(Array(chips.enumerated()), id: \.offset) { _, chip in
        MetricChip(label: chip.label, value: chip.value)
      }
    }
    .frame(maxWidth: .infinity)
    .padding(.horizontal, AppDesign.screenPadding)
  }

  private var sessionHeader: some View {
    HStack {
      Button(action: handleBack) {
        Image(systemName: "xmark")
          .font(.body.weight(.semibold))
          .foregroundStyle(AppDesign.primaryText)
          .frame(width: 40, height: 40)
          .background(AppDesign.surface, in: RoundedRectangle(cornerRadius: AppDesign.chipCorner, style: .continuous))
          .contentShape(Rectangle())
      }
      Spacer()
      Text(title)
        .font(.headline.weight(.bold))
        .foregroundStyle(AppDesign.primaryText)
        .lineLimit(1)
        .minimumScaleFactor(0.75)
      Spacer()
      Color.clear.frame(width: 40, height: 40)
    }
    .padding(.horizontal, AppDesign.screenPadding)
    .padding(.top, AppDesign.spacingS)
  }

  private func handleBack() {
    if isSessionActive {
      showsExitConfirmation = true
    } else {
      exitSession()
    }
  }

  private func exitSession() {
    if navigation.activeTest != nil {
      navigation.closeTest()
    } else if navigation.activeGame != nil {
      navigation.closeGame()
    } else {
      navigation.closeSecondary()
    }
  }
}

extension CardSessionShell where Accessory == EmptyView {
  init(
    title: String,
    subtitle: String,
    chips: [(label: String, value: String)] = [],
    answerFlash: AnswerFlashKind? = nil,
    isSessionActive: Bool = false,
    isCompactLayout: Bool = false,
    isSummaryLayout: Bool = false,
    @ViewBuilder stage: @escaping () -> Stage,
    @ViewBuilder footer: @escaping () -> Footer
  ) {
    self.title = title
    self.subtitle = subtitle
    self.chips = chips
    self.answerFlash = answerFlash
    self.isSessionActive = isSessionActive
    self.isCompactLayout = isCompactLayout
    self.isSummaryLayout = isSummaryLayout
    self.accessory = { EmptyView() }
    self.stage = stage
    self.footer = footer
  }
}
