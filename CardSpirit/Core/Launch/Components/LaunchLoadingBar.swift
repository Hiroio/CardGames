//
//  LaunchLoadingBar.swift
//  CardSpirit
//

import SwiftUI

struct LaunchLoadingBar: View {
  let progress: CGFloat
  var segments = 12

  var body: some View {
    VStack(spacing: AppDesign.spacingS) {
      HStack(spacing: 4) {
        ForEach(0..<segments, id: \.self) { index in
          let threshold = CGFloat(index + 1) / CGFloat(segments)
          let isFilled = progress >= threshold
          RoundedRectangle(cornerRadius: 3, style: .continuous)
            .fill(
              isFilled
                ? LinearGradient(
                  colors: [AppDesign.accent, AppDesign.accentSecondary.opacity(0.85)],
                  startPoint: .top,
                  endPoint: .bottom
                )
                : LinearGradient(
                  colors: [AppDesign.timerTrack, AppDesign.timerTrack],
                  startPoint: .top,
                  endPoint: .bottom
                )
            )
            .frame(width: 12, height: 18)
            .overlay {
              RoundedRectangle(cornerRadius: 3, style: .continuous)
                .stroke(AppDesign.cardBorder.opacity(isFilled ? 0.5 : 0.15), lineWidth: 1)
            }
            .scaleEffect(isFilled ? 1 : 0.86)
            .animation(
              AppDesign.smoothAnimation.delay(Double(index) * 0.02),
              value: isFilled
            )
        }
      }

      GeometryReader { geo in
        ZStack(alignment: .leading) {
          Capsule()
            .fill(AppDesign.timerTrack)
            .frame(height: 4)
          Capsule()
            .fill(
              LinearGradient(
                colors: [AppDesign.accent, AppDesign.accentSecondary],
                startPoint: .leading,
                endPoint: .trailing
              )
            )
            .frame(width: max(0, geo.size.width * progress), height: 4)
            .animation(AppDesign.smoothAnimation, value: progress)
        }
      }
      .frame(height: 4)
    }
    .frame(maxWidth: 220)
  }
}
