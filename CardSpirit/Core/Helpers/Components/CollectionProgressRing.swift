//
//  CollectionProgressRing.swift
//  CardSpirit
//

import SwiftUI

struct CollectionProgressRing: View {
  let uniqueCount: Int
  let totalCards: Int

  private var progress: CGFloat {
    guard totalCards > 0 else { return 0 }
    return CGFloat(uniqueCount) / CGFloat(totalCards)
  }

  var body: some View {
    HStack(spacing: AppDesign.spacingL) {
      ZStack {
        Circle()
          .stroke(AppDesign.timerTrack, lineWidth: 6)
          .frame(width: 72, height: 72)
        Circle()
          .trim(from: 0, to: progress)
          .stroke(AppDesign.accentSecondary, style: StrokeStyle(lineWidth: 6, lineCap: .round))
          .rotationEffect(.degrees(-90))
          .frame(width: 72, height: 72)
        Text("\(uniqueCount)/\(totalCards)")
          .font(.caption.weight(.bold).monospacedDigit())
          .foregroundStyle(AppDesign.primaryText)
      }

      VStack(alignment: .leading, spacing: 4) {
        Text("COLLECTION")
          .font(.caption.weight(.bold))
          .foregroundStyle(AppDesign.tertiaryText)
        Text("Unique cards collected")
          .font(.subheadline.weight(.semibold))
          .foregroundStyle(AppDesign.primaryText)
        Text("Score 70%+ to earn random drops")
          .font(.caption)
          .foregroundStyle(AppDesign.secondaryText)
      }

      Spacer(minLength: 0)

      Image(systemName: "chevron.right")
        .foregroundStyle(AppDesign.tertiaryText)
    }
    .cardPanel()
  }
}
