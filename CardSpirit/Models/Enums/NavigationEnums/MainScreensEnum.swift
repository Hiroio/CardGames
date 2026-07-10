//
//  MainScreensEnum.swift
//  CardSpirit
//

import Foundation

enum MainScreensEnum: String, CaseIterable, Identifiable {
  case main
  case studio
  case collection
  case profile

  var id: String { rawValue }

  var title: String {
    switch self {
    case .main: "Main"
    case .studio: "Studio"
    case .collection: "Deck"
    case .profile: "Profile"
    }
  }

  var icon: String {
    switch self {
    case .main: "house.fill"
    case .studio: "suit.spade.fill"
    case .collection: "rectangle.stack.fill"
    case .profile: "person.fill"
    }
  }
}
