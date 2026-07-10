//
//  StatsSegment.swift
//  CardSpirit
//

import Foundation

enum StatsSegment: String, CaseIterable, Identifiable {
  case tests
  case games

  var id: String { rawValue }

  var title: String {
    switch self {
    case .tests: "Tests"
    case .games: "Games"
    }
  }

  var icon: String {
    switch self {
    case .tests: "checklist"
    case .games: "gamecontroller.fill"
    }
  }
}
