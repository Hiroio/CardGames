//
//  LaunchBrandMark.swift
//  DragonPlay
//

import SwiftUI

struct LaunchBrandMark: View {
  var pulseScale: CGFloat = 1
  var size: CGFloat = 110

  var body: some View {
    ZStack {
      Circle()
        .fill(AppDesign.accent.opacity(0.12))
        .frame(width: size * 1.25, height: size * 1.25)

      // Soft wing pair behind mark
      HStack(spacing: -size * 0.28) {
        DragonWingShape()
          .fill(AppDesign.accentSecondary.opacity(0.55))
          .frame(width: size * 0.55, height: size * 0.48)
          .scaleEffect(x: -1, y: 1)
        DragonWingShape()
          .fill(AppDesign.accent.opacity(0.55))
          .frame(width: size * 0.55, height: size * 0.48)
      }
      .offset(y: -size * 0.06)
      .opacity(0.9)

      // Minimal dragon head silhouette
      DragonHeadShape()
        .fill(AppDesign.fireGradient)
        .frame(width: size * 0.42, height: size * 0.38)
        .overlay {
          DragonHeadShape()
            .stroke(Color.black.opacity(0.35), lineWidth: 1)
        }
        .scaleEffect(pulseScale)
        .offset(y: size * 0.06)
    }
    .frame(width: size * 1.35, height: size * 1.2)
    .accessibilityLabel(AppDesign.appName)
  }
}

/// Angular bat-like wing — sharp fantasy silhouette.
struct DragonWingShape: Shape {
  func path(in rect: CGRect) -> Path {
    let w = rect.width
    let h = rect.height
    var path = Path()
    path.move(to: CGPoint(x: 0, y: h * 0.55))
    path.addQuadCurve(
      to: CGPoint(x: w * 0.35, y: 0),
      control: CGPoint(x: w * 0.05, y: h * 0.15)
    )
    path.addLine(to: CGPoint(x: w * 0.55, y: h * 0.28))
    path.addLine(to: CGPoint(x: w * 0.78, y: h * 0.08))
    path.addLine(to: CGPoint(x: w * 0.72, y: h * 0.42))
    path.addLine(to: CGPoint(x: w, y: h * 0.35))
    path.addQuadCurve(
      to: CGPoint(x: w * 0.55, y: h * 0.85),
      control: CGPoint(x: w * 0.95, y: h * 0.75)
    )
    path.addQuadCurve(
      to: CGPoint(x: 0, y: h * 0.55),
      control: CGPoint(x: w * 0.25, y: h)
    )
    path.closeSubpath()
    return path
  }
}

/// Minimal side-profile dragon head with horn.
struct DragonHeadShape: Shape {
  func path(in rect: CGRect) -> Path {
    let w = rect.width
    let h = rect.height
    var path = Path()
    // Horn
    path.move(to: CGPoint(x: w * 0.28, y: h * 0.42))
    path.addLine(to: CGPoint(x: w * 0.18, y: 0))
    path.addLine(to: CGPoint(x: w * 0.42, y: h * 0.28))
    // Skull / snout
    path.addQuadCurve(
      to: CGPoint(x: w * 0.95, y: h * 0.55),
      control: CGPoint(x: w * 0.72, y: h * 0.18)
    )
    path.addQuadCurve(
      to: CGPoint(x: w * 0.72, y: h * 0.78),
      control: CGPoint(x: w * 0.98, y: h * 0.72)
    )
    // Jaw spike
    path.addLine(to: CGPoint(x: w * 0.62, y: h * 0.95))
    path.addLine(to: CGPoint(x: w * 0.52, y: h * 0.78))
    path.addQuadCurve(
      to: CGPoint(x: w * 0.28, y: h * 0.42),
      control: CGPoint(x: w * 0.22, y: h * 0.72)
    )
    path.closeSubpath()
    return path
  }
}

/// "Dragon" fire gradient + "Play" white — DRAGON SLOTS stacked feel, inline.
struct DragonPlayTitleText: View {
  var size: CGFloat = 30

  var body: some View {
    HStack(alignment: .firstTextBaseline, spacing: 8) {
      Text("Dragon")
        .foregroundStyle(AppDesign.fireGradient)
        .shadow(color: .black.opacity(0.55), radius: 0, x: 1.5, y: 2)
      Text("Play")
        .foregroundStyle(AppDesign.primaryText)
    }
    .font(.system(size: size, weight: .heavy, design: .default))
    .italic()
    .tracking(0.6)
  }
}

#Preview {
  ZStack {
    AppDesign.background.ignoresSafeArea()
    VStack(spacing: 24) {
      LaunchBrandMark()
      DragonPlayTitleText()
    }
  }
}
