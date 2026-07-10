//
//  StatsSquareBarChart.swift
//  CardSpirit
//

import SwiftUI

struct StatsSquareBarChart: View {
  let values: [CGFloat]
  var compact = false
  var showsDayLabels = true

  private var dayLabels: [String] {
    let formatter = DateFormatter()
    formatter.locale = Locale(identifier: "en_US_POSIX")
    formatter.dateFormat = "EEE"
    let calendar = Calendar.current
    let count = values.count
    return (0..<count).reversed().compactMap { offset in
      guard let day = calendar.date(byAdding: .day, value: -offset, to: .now) else { return nil }
      if compact { return "" }
      return String(formatter.string(from: day).prefix(1))
    }
  }

  var body: some View {
    GeometryReader { geo in
      let count = max(values.count, 1)
      let spacing: CGFloat = compact ? 1.5 : 4
      let barWidth = max(3, (geo.size.width - spacing * CGFloat(count - 1)) / CGFloat(count))

      HStack(alignment: .bottom, spacing: spacing) {
        ForEach(Array(values.enumerated()), id: \.offset) { index, value in
          VStack(spacing: 4) {
            RoundedRectangle(cornerRadius: compact ? 1.5 : 2, style: .continuous)
              .fill(value > 0 ? AppDesign.accent : AppDesign.timerTrack)
              .frame(width: barWidth, height: max(4, (compact ? 32 : 36) * value))

            if showsDayLabels && !compact {
              Text(dayLabels[safe: index] ?? "")
                .font(.system(size: 9, weight: .bold))
                .foregroundStyle(AppDesign.tertiaryText)
            }
          }
          .frame(maxWidth: .infinity)
        }
      }
    }
    .frame(height: compact ? 40 : 48)
  }
}

private extension Array {
  subscript(safe index: Int) -> Element? {
    indices.contains(index) ? self[index] : nil
  }
}
