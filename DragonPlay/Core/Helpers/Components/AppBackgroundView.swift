//
//  AppBackgroundView.swift
//  DragonPlay
//

import SwiftUI

struct AppBackgroundView: View {
  var showsAmbientSuits = true
  var showsWings = true

  var body: some View {
    ZStack {
      AppDesign.background.ignoresSafeArea()

      RadialGradient(
        colors: [AppDesign.accent.opacity(0.16), .clear],
        center: .top,
        startRadius: 0,
        endRadius: 380
      )
      .ignoresSafeArea()

      RadialGradient(
        colors: [AppDesign.accentSecondary.opacity(0.12), .clear],
        center: .bottomTrailing,
        startRadius: 0,
        endRadius: 360
      )
      .ignoresSafeArea()

      if showsAmbientSuits {
        AmbientSuitPattern()
          .ignoresSafeArea()
      }

      if showsWings {
        SoftWingField()
          .ignoresSafeArea()
      }
    }
  }
}

/// A few faint wing silhouettes — atmosphere only.
private struct SoftWingField: View {
  @State private var phase: CGFloat = 0

  private let wings: [(x: CGFloat, y: CGFloat, size: CGFloat, flip: Bool, rot: Double, delay: CGFloat)] = [
    (0.1, 0.2, 36, true, -8, 0),
    (0.88, 0.26, 28, false, 10, 0.25),
    (0.14, 0.8, 24, true, 6, 0.4),
    (0.86, 0.78, 32, false, -12, 0.15),
  ]

  var body: some View {
    GeometryReader { geo in
      ForEach(Array(wings.enumerated()), id: \.offset) { _, wing in
        DragonWingShape()
          .fill(
            LinearGradient(
              colors: [
                AppDesign.accentSpark.opacity(0.35),
                AppDesign.accent.opacity(0.22),
                AppDesign.accentSecondary.opacity(0.12),
              ],
              startPoint: .top,
              endPoint: .bottom
            )
          )
          .frame(width: wing.size, height: wing.size * 0.85)
          .scaleEffect(x: wing.flip ? -1 : 1, y: 1)
          .rotationEffect(.degrees(wing.rot))
          .opacity(0.14 + Double(wing.delay) * 0.1)
          .offset(y: sin((phase + wing.delay) * .pi * 2) * 2.5)
          .position(x: geo.size.width * wing.x, y: geo.size.height * wing.y)
      }
    }
    .allowsHitTesting(false)
    .onAppear {
      withAnimation(.easeInOut(duration: 3.4).repeatForever(autoreverses: true)) {
        phase = 1
      }
    }
  }
}
