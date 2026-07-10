//
//  LaunchBrandMark.swift
//  CardSpirit
//

import SwiftUI

struct LaunchBrandMark: View {
  var pulseScale: CGFloat = 1

  private let suitSymbols = ["suit.spade.fill", "suit.heart.fill", "suit.diamond.fill", "suit.club.fill"]

  var body: some View {
    ZStack {
      ForEach(0..<8, id: \.self) { index in
        Image(systemName: suitSymbols[index % suitSymbols.count])
          .font(.system(size: index.isMultiple(of: 2) ? 11 : 9, weight: .semibold))
          .foregroundStyle(AppDesign.ambientSuit.opacity(index.isMultiple(of: 2) ? 1.4 : 1))
          .offset(y: -52)
          .rotationEffect(.degrees(Double(index) * 45))
      }

      Image(systemName: "bolt.fill")
        .font(.system(size: 14, weight: .bold))
        .foregroundStyle(AppDesign.accentSpark.opacity(0.55))
        .offset(x: 38, y: -34)
        .rotationEffect(.degrees(18))

      RoundedRectangle(cornerRadius: 22, style: .continuous)
        .fill(AppDesign.cardFace)
        .frame(width: 96, height: 96)
        .rotationEffect(.degrees(-10))
        .overlay {
          RoundedRectangle(cornerRadius: 22, style: .continuous)
            .stroke(
              LinearGradient(
                colors: [AppDesign.accentSecondary, AppDesign.accent.opacity(0.7)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
              ),
              lineWidth: 2.5
            )
        }
        .shadow(color: AppDesign.accent.opacity(0.35), radius: 18, y: 6)

      Text("CS")
        .font(.system(size: 38, weight: .bold, design: .rounded))
        .foregroundStyle(
          LinearGradient(
            colors: [AppDesign.accent, AppDesign.accentSpark],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
          )
        )
        .scaleEffect(pulseScale)
        .shadow(color: AppDesign.accent.opacity(0.45), radius: 8)
    }
    .frame(width: 140, height: 140)
  }
}
