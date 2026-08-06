//
//  CardDifficulty.swift
//  DragonPlay
//

import Foundation

enum CardDifficulty: String, CaseIterable, Identifiable, Codable {
  case easy
  case medium
  case hard

  var id: String { rawValue }

  var title: String {
    rawValue.capitalized
  }
}
