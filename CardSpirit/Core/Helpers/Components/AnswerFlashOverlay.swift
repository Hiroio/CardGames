//
//  AnswerFlashOverlay.swift
//  CardSpirit
//

import SwiftUI

struct AnswerFlashController: View {
  let kind: AnswerFlashKind?

  var body: some View {
    if let kind {
      AnswerFlashOverlay(kind: kind)
    }
  }
}

struct AnswerFlashOverlay: View {
  let kind: AnswerFlashKind

  var body: some View {
    Color(kind == .correct ? AppDesign.success : AppDesign.warning)
      .opacity(0.18)
      .ignoresSafeArea()
      .allowsHitTesting(false)
      .transition(.opacity)
  }
}
