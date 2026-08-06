//
//  SFSymbolBadge.swift
//  DragonPlay
//

import SwiftUI

struct SFSymbolBadge: View {
  let systemName: String
  var size: CGFloat = 28
  var iconSize: CGFloat = 13
  var tint: Color = AppDesign.accentSecondary

  var body: some View {
    Image(systemName: systemName)
      .font(.system(size: iconSize, weight: .semibold))
      .foregroundStyle(tint)
      .frame(width: size, height: size)
      .background(AppDesign.accentMuted, in: RoundedRectangle(cornerRadius: 7, style: .continuous))
  }
}
