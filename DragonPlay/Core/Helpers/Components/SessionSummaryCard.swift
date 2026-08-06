//
//  SessionSummaryCard.swift
//  DragonPlay
//

import SwiftUI

struct SessionSummaryCard: View {
  let score: Int
  let caption: String
  let metrics: [(label: String, value: String)]
  var isPositive: Bool = true

  @Environment(\.verticalSizeClass) private var verticalSizeClass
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


  private var isLandscapeCompact: Bool { verticalSizeClass == .compact }
  private var ringSize: CGFloat { isLandscapeCompact ? 72 : 104 }
  private var scoreFontSize: CGFloat { isLandscapeCompact ? 26 : 36 }
  private var stackSpacing: CGFloat { isLandscapeCompact ? AppDesign.spacingS : AppDesign.spacingL }
  private var displayMetrics: [(label: String, value: String)] {
    metrics.filter { $0.label.caseInsensitiveCompare("Result") != .orderedSame }
  }

  var body: some View {
    VStack(spacing: stackSpacing) {
      outcomeBadge

      ZStack {
        Circle()
          .stroke(AppDesign.timerTrack, lineWidth: 6)
          .frame(width: ringSize, height: ringSize)

        Circle()
          .trim(from: 0, to: ringProgress)
          .stroke(ringGradient, style: StrokeStyle(lineWidth: 6, lineCap: .round))
          .rotationEffect(.degrees(-90))
          .frame(width: ringSize, height: ringSize)
          .shadow(color: AppDesign.accent.opacity(score >= 70 ? 0.35 : 0.15), radius: 12)

        VStack(spacing: 4) {
          if score >= 70 {
            Image(systemName: "sparkles")
              .font(.caption.weight(.bold))
              .foregroundStyle(AppDesign.accentSecondary)
              .symbolEffect(.pulse, options: .repeating.speed(0.6))
          }
          Text("\(score)%")
            .font(.system(size: scoreFontSize, weight: .bold, design: .rounded).monospacedDigit())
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

      if !displayMetrics.isEmpty {
        metricsGrid
      }
    }
    .padding(isLandscapeCompact ? AppDesign.spacingM : AppDesign.spacingL)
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

  @ViewBuilder
  private var metricsGrid: some View {
    let items = displayMetrics
    let useGrid = items.count > 3 || (isLandscapeCompact && items.count > 2)

    Group {
      if useGrid {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
          ForEach(Array(items.enumerated()), id: \.offset) { _, metric in
            metricCell(metric)
              .padding(.vertical, 6)
              .background(AppDesign.backgroundElevated.opacity(0.45), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
          }
        }
      } else {
        HStack(spacing: 0) {
          ForEach(Array(items.enumerated()), id: \.offset) { index, metric in
            metricCell(metric)
              .frame(maxWidth: .infinity)

            if index < items.count - 1 {
              Rectangle()
                .fill(AppDesign.cardBorder.opacity(0.25))
                .frame(width: 1, height: isLandscapeCompact ? 24 : 32)
            }
          }
        }
        .padding(.vertical, AppDesign.spacingS)
        .padding(.horizontal, AppDesign.spacingXS)
        .background(AppDesign.backgroundElevated.opacity(0.65), in: RoundedRectangle(cornerRadius: AppDesign.chipCorner, style: .continuous))
      }
    }
  }

  private func metricCell(_ metric: (label: String, value: String)) -> some View {
    VStack(spacing: 4) {
      Text(metric.label.uppercased())
        .font(.system(size: 9, weight: .bold))
        .foregroundStyle(AppDesign.tertiaryText)
        .lineLimit(1)
        .minimumScaleFactor(0.8)
      Text(metric.value)
        .font(.subheadline.weight(.bold).monospacedDigit())
        .foregroundStyle(AppDesign.primaryText)
        .lineLimit(1)
        .minimumScaleFactor(0.7)
    }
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
