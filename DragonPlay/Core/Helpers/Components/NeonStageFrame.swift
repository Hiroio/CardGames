//
//  NeonStageFrame.swift
//  DragonPlay
//

import SwiftUI

struct NeonStageFrame<Content: View>: View {
  @ViewBuilder let content: () -> Content

  var body: some View {
    content()
      .padding(AppDesign.stageInset)
      .frame(maxWidth: .infinity, maxHeight: .infinity)
      .background(AppDesign.surface, in: RoundedRectangle(cornerRadius: AppDesign.panelCorner, style: .continuous))
      .overlay {
        RoundedRectangle(cornerRadius: AppDesign.panelCorner, style: .continuous)
          .stroke(AppDesign.stageFrame, lineWidth: 1)
      }
      .overlay {
        RoundedRectangle(cornerRadius: AppDesign.panelCorner - 4, style: .continuous)
          .inset(by: 6)
          .stroke(AppDesign.cardBorder.opacity(0.25), lineWidth: 1)
      }
  }
}
