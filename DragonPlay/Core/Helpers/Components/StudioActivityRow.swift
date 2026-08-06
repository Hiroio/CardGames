//
//  StudioActivityRow.swift
//  DragonPlay
//

import SwiftUI

struct StudioActivityRow: View {
  let symbol: String
  let title: String
  let subtitle: String
  var isLocked = false
  let action: () -> Void

  var body: some View {
    Button(action: action) {
      HStack(spacing: AppDesign.spacingM) {
        CardThumbnailView(symbol: symbol)
        VStack(alignment: .leading, spacing: 4) {
          Text(title)
            .font(.headline.weight(.semibold))
            .foregroundStyle(AppDesign.primaryText)
          Text(subtitle)
            .font(.caption)
            .foregroundStyle(AppDesign.secondaryText)
        }
        Spacer(minLength: 0)
        Image(systemName: isLocked ? "lock.fill" : "chevron.right")
          .font(.caption.weight(.bold))
          .foregroundStyle(isLocked ? AppDesign.accent : AppDesign.tertiaryText)
      }
      .cardPanel(padding: AppDesign.spacingM)
      .contentShape(Rectangle())
    }
    .buttonStyle(.plain)
  }
}

struct CardThumbnailView: View {
  let symbol: String

  var body: some View {
    ZStack {
      RoundedRectangle(cornerRadius: 8, style: .continuous)
        .fill(AppDesign.cardFace)
        .frame(width: 44, height: 66)
        .overlay {
          RoundedRectangle(cornerRadius: 8, style: .continuous)
            .stroke(AppDesign.cardBorder, lineWidth: 1)
        }
      Image(systemName: symbol)
        .font(.body.weight(.semibold))
        .foregroundStyle(AppDesign.accentSecondary)
    }
  }
}
