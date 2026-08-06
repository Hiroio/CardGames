//
//  ActivityCatalog.swift
//  DragonPlay
//

import Foundation

enum ActivityCatalog {
  static func title(for activityType: String) -> String {
    if let test = TestType(rawValue: activityType) { return test.title }
    if let game = GameType(rawValue: activityType) { return game.title }
    return activityType
  }

  static func icon(for activityType: String) -> String {
    if let test = TestType(rawValue: activityType) { return test.icon }
    if let game = GameType(rawValue: activityType) { return game.icon }
    return "suit.spade.fill"
  }

  static func isTest(_ activityType: String) -> Bool {
    TestType(rawValue: activityType) != nil
  }

  static func isGame(_ activityType: String) -> Bool {
    GameType(rawValue: activityType) != nil
  }
}
