//
//  AmbientSuitPattern.swift
//  DragonPlay
//

import SwiftUI

struct AmbientSuitPattern: View {
  var body: some View {
    ZStack {
      Text("♠")
        .font(.system(size: 120, weight: .ultraLight))
        .foregroundStyle(AppDesign.ambientSuit)
        .offset(x: -120, y: -220)
      Text("♣")
        .font(.system(size: 100, weight: .ultraLight))
        .foregroundStyle(AppDesign.ambientSuit)
        .offset(x: 130, y: 240)
      Text("♥")
        .font(.system(size: 90, weight: .ultraLight))
        .foregroundStyle(AppDesign.accent.opacity(0.05))
        .offset(x: 100, y: -180)
      Text("♦")
        .font(.system(size: 80, weight: .ultraLight))
        .foregroundStyle(AppDesign.accentSecondary.opacity(0.05))
        .offset(x: -110, y: 200)
    }
    .allowsHitTesting(false)
  }
}
