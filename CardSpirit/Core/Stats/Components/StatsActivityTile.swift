//
//  StatsActivityTile.swift
//  CardSpirit
//

import SwiftUI

struct StatsActivityTile: View {
  let row: StatsActivityRow
  var showsChart = true

  var body: some View {
    VStack(alignment: .leading, spacing: AppDesign.spacingS) {
      HStack(spacing: 8) {
        Image(systemName: row.icon)
          .font(.caption.weight(.bold))
          .foregroundStyle(AppDesign.accentSecondary)
          .frame(width: 24, height: 24)
          .background(AppDesign.accentMuted, in: RoundedRectangle(cornerRadius: 6, style: .continuous))

        Text(row.title)
          .font(.caption.weight(.bold))
          .foregroundStyle(AppDesign.primaryText)
          .lineLimit(1)

        Spacer(minLength: 0)

        Text("\(row.sessions)")
          .font(.caption2.weight(.bold).monospacedDigit())
          .foregroundStyle(AppDesign.tertiaryText)
      }

      Text(row.bestText)
        .font(.title3.weight(.bold).monospacedDigit())
        .foregroundStyle(AppDesign.accent)
        .lineLimit(1)
        .minimumScaleFactor(0.75)

      Text(row.metricLabel)
        .font(.caption2)
        .foregroundStyle(AppDesign.tertiaryText)
        .lineLimit(1)

      HStack {
        VStack(alignment: .leading, spacing: 2) {
          Text("Last")
            .font(.system(size: 9, weight: .bold))
            .foregroundStyle(AppDesign.tertiaryText)
          Text(row.lastText)
            .font(.caption.weight(.semibold).monospacedDigit())
            .foregroundStyle(AppDesign.secondaryText)
            .lineLimit(1)
        }
        Spacer()
        Text(row.avgScoreText)
          .font(.caption2.weight(.semibold))
          .foregroundStyle(AppDesign.tertiaryText)
      }

      if showsChart && !row.sparkValues.isEmpty {
        VStack(alignment: .leading, spacing: 4) {
          Text(row.chartPeriodLabel.uppercased())
            .font(.system(size: 8, weight: .bold))
            .foregroundStyle(AppDesign.tertiaryText)
            .tracking(0.4)

          StatsSquareBarChart(
            values: row.sparkValues,
            compact: row.sparkValues.count > 14,
            showsDayLabels: false
          )
        }
        .padding(.top, 2)
      }
    }
    .padding(AppDesign.spacingM)
    .frame(maxWidth: .infinity, minHeight: 108, alignment: .leading)
    .background(AppDesign.surface.opacity(0.85), in: RoundedRectangle(cornerRadius: AppDesign.panelCorner, style: .continuous))
    .overlay {
      RoundedRectangle(cornerRadius: AppDesign.panelCorner, style: .continuous)
        .stroke(AppDesign.cardBorder.opacity(0.3), lineWidth: 1)
    }
  }
}

struct StatsRecentRow: View {
  let result: TrainingResult

  var body: some View {
    HStack(spacing: AppDesign.spacingM) {
      Image(systemName: ActivityCatalog.icon(for: result.activityType))
        .font(.caption.weight(.semibold))
        .foregroundStyle(AppDesign.accentSecondary)
        .frame(width: 28, height: 28)
        .background(AppDesign.backgroundElevated, in: RoundedRectangle(cornerRadius: 6, style: .continuous))

      VStack(alignment: .leading, spacing: 2) {
        Text(ActivityCatalog.title(for: result.activityType))
          .font(.caption.weight(.semibold))
          .foregroundStyle(AppDesign.primaryText)
          .lineLimit(1)
        Text(result.date.formatted(date: .abbreviated, time: .shortened))
          .font(.system(size: 10, weight: .medium))
          .foregroundStyle(AppDesign.tertiaryText)
      }

      Spacer(minLength: 0)

      Text("\(result.score)%")
        .font(.subheadline.weight(.bold).monospacedDigit())
        .foregroundStyle(result.score >= 70 ? AppDesign.accentSecondary : AppDesign.secondaryText)
    }
    .padding(.horizontal, AppDesign.spacingM)
    .padding(.vertical, 10)
  }
}
