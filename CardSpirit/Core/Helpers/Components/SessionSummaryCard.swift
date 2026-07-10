//
//  SessionSummaryCard.swift
//  CardSpirit
//

import SwiftUI

struct SessionSummaryCard: View {
  let score: Int
  let caption: String
  let metrics: [(label: String, value: String)]
  var isPositive: Bool = true

  @State private var ringProgress: CGFloat = 0

  private var ringGradient: LinearGradient {
    if score >= 70 {
      return LinearGradient(
        colors: [AppDesign.accent, AppDesign.accentSecondary],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
      )
    }
    return LinearGradient(
      colors: [AppDesign.warning.opacity(0.9), AppDesign.accent.opacity(0.75)],
      startPoint: .topLeading,
      endPoint: .bottomTrailing
    )
  }

  private var outcomeIcon: String {
    isPositive ? "checkmark.seal.fill" : "xmark.circle.fill"
  }

  private var outcomeTint: Color {
    isPositive ? AppDesign.accentSecondary : AppDesign.warning
  }

  private var outcomeTitle: String {
    if metrics.contains(where: { $0.label == "Result" }) {
      return metrics.first(where: { $0.label == "Result" })?.value ?? (isPositive ? "Complete" : "Miss")
    }
    return isPositive ? "Complete" : "Try again"
  }

  var body: some View {
    VStack(spacing: AppDesign.spacingL) {
      outcomeBadge

      ZStack {
        Circle()
          .stroke(AppDesign.timerTrack, lineWidth: 6)
          .frame(width: 128, height: 128)

        Circle()
          .trim(from: 0, to: ringProgress)
          .stroke(ringGradient, style: StrokeStyle(lineWidth: 6, lineCap: .round))
          .rotationEffect(.degrees(-90))
          .frame(width: 128, height: 128)
          .shadow(color: AppDesign.accent.opacity(score >= 70 ? 0.35 : 0.15), radius: 12)

        VStack(spacing: 4) {
          if score >= 70 {
            Image(systemName: "sparkles")
              .font(.caption.weight(.bold))
              .foregroundStyle(AppDesign.accentSecondary)
              .symbolEffect(.pulse, options: .repeating.speed(0.6))
          }
          Text("\(score)%")
            .font(.system(size: 36, weight: .bold, design: .rounded).monospacedDigit())
            .foregroundStyle(AppDesign.primaryText)
        }
      }

      VStack(spacing: 6) {
        Label(caption, systemImage: isPositive ? "bolt.fill" : "lightbulb.fill")
          .font(.subheadline.weight(.semibold))
          .foregroundStyle(isPositive ? AppDesign.primaryText : AppDesign.secondaryText)
          .multilineTextAlignment(.center)
          .symbolRenderingMode(.hierarchical)
          .tint(outcomeTint)
      }
      .padding(.horizontal, AppDesign.spacingM)

      if !metrics.isEmpty {
        metricsGrid
      }
    }
    .padding(AppDesign.spacingL)
    .frame(maxWidth: .infinity)
    .background(summaryBackground, in: RoundedRectangle(cornerRadius: AppDesign.panelCorner, style: .continuous))
    .overlay {
      RoundedRectangle(cornerRadius: AppDesign.panelCorner, style: .continuous)
        .stroke(
          LinearGradient(
            colors: [
              AppDesign.cardBorder.opacity(0.55),
              AppDesign.accent.opacity(score >= 70 ? 0.35 : 0.15),
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
          ),
          lineWidth: 1.5
        )
    }
    .padding(.horizontal, AppDesign.screenPadding)
    .onAppear {
      withAnimation(AppDesign.smoothAnimation.delay(0.08)) {
        ringProgress = min(1, CGFloat(score) / 100)
      }
    }
  }

  private var outcomeBadge: some View {
    HStack(spacing: 6) {
      Image(systemName: outcomeIcon)
        .font(.caption.weight(.bold))
      Text(outcomeTitle.uppercased())
        .font(.caption.weight(.bold))
        .tracking(0.6)
    }
    .foregroundStyle(outcomeTint)
    .padding(.horizontal, 12)
    .padding(.vertical, 6)
    .background(outcomeTint.opacity(0.14), in: Capsule())
    .overlay {
      Capsule()
        .stroke(outcomeTint.opacity(0.35), lineWidth: 1)
    }
  }

  private var metricsGrid: some View {
    HStack(spacing: 0) {
      ForEach(Array(metrics.enumerated()), id: \.offset) { index, metric in
        VStack(spacing: 4) {
          Text(metric.label.uppercased())
            .font(.system(size: 9, weight: .bold))
            .foregroundStyle(AppDesign.tertiaryText)
          Text(metric.value)
            .font(.subheadline.weight(.bold).monospacedDigit())
            .foregroundStyle(AppDesign.primaryText)
            .lineLimit(1)
            .minimumScaleFactor(0.75)
        }
        .frame(maxWidth: .infinity)

        if index < metrics.count - 1 {
          Rectangle()
            .fill(AppDesign.cardBorder.opacity(0.2))
            .frame(width: 1, height: 32)
        }
      }
    }
    .padding(.vertical, AppDesign.spacingS)
    .padding(.horizontal, AppDesign.spacingXS)
    .background(AppDesign.backgroundElevated.opacity(0.65), in: RoundedRectangle(cornerRadius: AppDesign.chipCorner, style: .continuous))
  }

  private var summaryBackground: some ShapeStyle {
    LinearGradient(
      colors: [
        AppDesign.surface.opacity(0.98),
        AppDesign.accent.opacity(score >= 70 ? 0.08 : 0.04),
        AppDesign.backgroundElevated.opacity(0.92),
      ],
      startPoint: .topLeading,
      endPoint: .bottomTrailing
    )
  }
}
