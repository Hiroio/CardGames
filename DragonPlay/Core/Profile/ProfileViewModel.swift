//
//  ProfileViewModel.swift
//  DragonPlay
//

import Foundation

@MainActor
@Observable
final class ProfileViewModel {
  func refresh() {
    SwiftDataManager.shared.refreshData()
  }

  var testsPlayed: Int {
    SwiftDataManager.shared.trainingResults.filter { ActivityCatalog.isTest($0.activityType) }.count
  }

  var gamesPlayed: Int {
    SwiftDataManager.shared.trainingResults.filter { ActivityCatalog.isGame($0.activityType) }.count
  }

  var todayStreak: Int {
    SessionManager.shared.currentStreak
  }

  var appVersionText: String {
    let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
    return "\(AppDesign.appName) v\(version) · \(AppDesign.tagline)"
  }
}
