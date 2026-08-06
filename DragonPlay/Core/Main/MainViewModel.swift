//
//  MainViewModel.swift
//  DragonPlay
//

import Foundation

@MainActor
@Observable
final class MainViewModel {
  private(set) var refreshToken = UUID()
  private let dataManager = SwiftDataManager.shared
  private let session = SessionManager.shared

  var spiritScore: Int {
    _ = refreshToken
    return SpiritScoreEngine.aggregateSpiritScore(from: dataManager.trainingResults)
  }

  var spiritCaption: String {
    _ = refreshToken
    return SpiritScoreEngine.caption(for: spiritScore)
  }

  var testsLeft: Int {
    _ = refreshToken
    return session.testsLeftToday
  }
  var gamesLeft: Int {
    _ = refreshToken
    return session.gamesLeftToday
  }
  var streak: Int {
    _ = refreshToken
    return session.currentStreak
  }
  var uniqueCards: Int {
    _ = refreshToken
    return CollectionStore.uniqueCount
  }

  func refresh() {
    dataManager.refreshData()
    refreshToken = UUID()
  }
}
