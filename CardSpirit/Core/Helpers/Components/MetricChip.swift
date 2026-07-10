//
//  MetricChip.swift
//  CardSpirit
//

import SwiftUI

struct MetricChip: View {
  let label: String
  let value: String
  var systemName: String?
  var expands = false

  var body: some View {
    VStack(spacing: 4) {
      if let systemName {
        Label(label, systemImage: systemName)
          .font(.caption2.weight(.bold))
          .foregroundStyle(AppDesign.tertiaryText)
      } else {
        Text(label.uppercased())
          .font(.caption2.weight(.bold))
          .foregroundStyle(AppDesign.tertiaryText)
      }
      Text(value)
        .font(.subheadline.weight(.bold).monospacedDigit())
        .foregroundStyle(AppDesign.primaryText)
    }
    .frame(maxWidth: expands ? .infinity : nil)
    .padding(.horizontal, expands ? 8 : 12)
    .padding(.vertical, 10)
    .background(AppDesign.surface.opacity(0.85), in: RoundedRectangle(cornerRadius: AppDesign.chipCorner, style: .continuous))
    .overlay {
      RoundedRectangle(cornerRadius: AppDesign.chipCorner, style: .continuous)
        .stroke(AppDesign.cardBorder.opacity(0.35), lineWidth: 1)
    }
  }
}
