//
//  SessionViewHelpers.swift
//  DragonPlay
//

import SwiftUI

@ViewBuilder
func sessionIdlePreview<Content: View>(@ViewBuilder content: () -> Content) -> some View {
  content()
    .frame(maxWidth: .infinity)
    .allowsHitTesting(false)
}

@ViewBuilder
func sessionSummaryStage(
  score: Int,
  metricText: String,
  metrics: [(label: String, value: String)] = [],
  isPositive: Bool = true
) -> some View {
  SessionSummaryCard(
    score: score,
    caption: metricText,
    metrics: metrics,
    isPositive: isPositive
  )
}

@ViewBuilder
func sessionIdleDifficulty(
  selection: Binding<CardDifficulty>,
  isPremium: Bool = false,
  onRequirePremium: (() -> Void)? = nil
) -> some View {
  GameDifficultyPicker(
    selection: selection,
    isPremium: isPremium,
    onHardLocked: { onRequirePremium?() }
  )
}

@ViewBuilder
func sessionIdleBottom(
  steps: [String],
  onStart: @escaping () -> Void
) -> some View {
  VStack(spacing: AppDesign.spacingM) {
    VStack(alignment: .leading, spacing: 6) {
      ForEach(Array(steps.prefix(3).enumerated()), id: \.offset) { _, step in
        HStack(alignment: .top, spacing: 8) {
          Circle()
            .fill(AppDesign.accent)
            .frame(width: 4, height: 4)
            .padding(.top, 6)
          Text(step)
            .font(.caption)
            .foregroundStyle(AppDesign.secondaryText)
        }
      }
    }
    .frame(maxWidth: 340, alignment: .leading)
    .frame(maxWidth: .infinity, alignment: .center)

    Button(action: onStart) {
      Label("Start", systemImage: "play.fill")
        .frame(maxWidth: .infinity)
    }
    .spiritAccentButton()
  }
}

@ViewBuilder
func sessionSummaryFooter(onAgain: (() -> Void)? = nil, onDone: @escaping () -> Void) -> some View {
  HStack(spacing: AppDesign.spacingM) {
    if let onAgain {
      Button(action: onAgain) {
        Label("Again", systemImage: "arrow.clockwise")
          .frame(maxWidth: .infinity)
      }
      .font(.subheadline.weight(.semibold))
      .foregroundStyle(AppDesign.primaryText)
      .padding(.vertical, 14)
      .background(AppDesign.surface, in: RoundedRectangle(cornerRadius: AppDesign.buttonCorner, style: .continuous))
      .overlay {
        RoundedRectangle(cornerRadius: AppDesign.buttonCorner, style: .continuous)
          .stroke(AppDesign.cardBorder.opacity(0.35), lineWidth: 1)
      }
    }

    Button(action: onDone) {
      Label("Done", systemImage: "checkmark")
        .frame(maxWidth: .infinity)
    }
    .spiritAccentButton()
  }
}
