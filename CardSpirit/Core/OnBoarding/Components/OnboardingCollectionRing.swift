//
//  OnboardingCollectionRing.swift
//  CardSpirit
//

import SwiftUI

struct OnboardingCollectionRing: View {
  @State private var progress: CGFloat = 0.12
  @State private var animationTask: Task<Void, Never>?

  private let targetProgress: CGFloat = 14 / 36

  var body: some View {
    ZStack {
      Circle()
        .stroke(AppDesign.timerTrack, lineWidth: 8)
        .frame(width: 112, height: 112)

      Circle()
        .trim(from: 0, to: progress)
        .stroke(
          AppDesign.accentSecondary,
          style: StrokeStyle(lineWidth: 8, lineCap: .round)
        )
        .rotationEffect(.degrees(-90))
        .frame(width: 112, height: 112)

      VStack(spacing: 4) {
        Text("\(Int(progress * 36))/36")
          .font(.headline.weight(.bold).monospacedDigit())
          .foregroundStyle(AppDesign.primaryText)
        Text("UNIQUE")
          .font(.system(size: 9, weight: .bold))
          .foregroundStyle(AppDesign.tertiaryText)
      }

      ForEach(0..<3, id: \.self) { index in
        CardThumbnailView(symbol: ["suit.spade.fill", "suit.heart.fill", "suit.diamond.fill"][index])
          .scaleEffect(0.85)
          .offset(
            x: [44, -44, 0][index],
            y: [28, 28, -48][index]
          )
          .opacity(progress > CGFloat(index + 1) * 0.12 ? 1 : 0.35)
      }
    }
    .frame(height: 168)
    .onAppear { startAnimation() }
    .onDisappear { animationTask?.cancel() }
  }

  private func startAnimation() {
    animationTask?.cancel()
    progress = 0.08

    animationTask = Task { @MainActor in
      while !Task.isCancelled {
        withAnimation(.easeInOut(duration: 1.4)) {
          progress = targetProgress
        }
        try? await Task.sleep(for: .milliseconds(1600))
        withAnimation(.easeInOut(duration: 0.5)) {
          progress = 0.08
        }
        try? await Task.sleep(for: .milliseconds(700))
      }
    }
  }
}
