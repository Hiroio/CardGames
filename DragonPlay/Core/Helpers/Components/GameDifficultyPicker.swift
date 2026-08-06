//
//  GameDifficultyPicker.swift
//  DragonPlay
//

import SwiftUI

struct GameDifficultyPicker: View {
  @Binding var selection: CardDifficulty
  var isPremium: Bool
  var onHardLocked: () -> Void

  var body: some View {
    HStack(spacing: AppDesign.spacingS) {
      ForEach(CardDifficulty.allCases) { difficulty in
        let isSelected = selection == difficulty
        let isLocked = difficulty == .hard && !isPremium

        Button {
          if isLocked {
            onHardLocked()
          } else {
            selection = difficulty
          }
        } label: {
          VStack(spacing: 6) {
            Image(systemName: icon(for: difficulty))
              .font(.title3)
            Text(difficulty.title + (isLocked ? " 🔒" : ""))
              .font(.caption.weight(.bold))
          }
          .foregroundStyle(isSelected ? AppDesign.ctaTextOnAccent : AppDesign.secondaryText)
          .frame(maxWidth: .infinity)
          .padding(.vertical, 12)
          .background(
            isSelected ? AppDesign.accent : AppDesign.surface,
            in: RoundedRectangle(cornerRadius: AppDesign.buttonCorner, style: .continuous)
          )
          .overlay {
            RoundedRectangle(cornerRadius: AppDesign.buttonCorner, style: .continuous)
              .stroke(isSelected ? AppDesign.accent : AppDesign.cardBorder.opacity(0.35), lineWidth: isSelected ? 2 : 1)
          }
        }
        .contentShape(Rectangle())
        .buttonStyle(.plain)
      }
    }
  }

  private func icon(for difficulty: CardDifficulty) -> String {
    switch difficulty {
    case .easy: "rectangle.on.rectangle"
    case .medium: "square.grid.3x3"
    case .hard: "square.grid.4x3.fill"
    }
  }
}
