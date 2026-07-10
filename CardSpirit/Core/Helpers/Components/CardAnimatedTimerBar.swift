//
//  CardAnimatedTimerBar.swift
//  CardSpirit
//

import SwiftUI

struct CardAnimatedTimerBar: View {
  let progress: CGFloat
  var segments = 20

  var body: some View {
    HStack(spacing: 3) {
      ForEach(0..<segments, id: \.self) { index in
        let filled = CGFloat(index) / CGFloat(segments) < progress
        RoundedRectangle(cornerRadius: 2, style: .continuous)
          .fill(filled ? AppDesign.timerFill : AppDesign.timerTrack)
          .frame(height: 8)
      }
    }
    .animation(.easeOut(duration: 0.08), value: progress)
  }
}
