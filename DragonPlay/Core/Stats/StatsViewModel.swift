//
//  StatsViewModel.swift
//  DragonPlay
//

import Foundation
import SwiftUI

struct StatsActivityRow: Identifiable {
  let id: String
  let title: String
  let icon: String
  let metricLabel: String
  let bestText: String
  let lastText: String
  let avgScoreText: String
  let sessions: Int
  let sparkValues: [CGFloat]
  let chartPeriodLabel: String
}

@MainActor
@Observable
final class StatsViewModel {
  var extendedCharts = false

  var spiritScore: Int { SpiritScoreEngine.aggregateSpiritScore(from: SwiftDataManager.shared.trainingResults) }
  var spiritCaption: String { SpiritScoreEngine.caption(for: spiritScore) }

  var totalSessions: Int { SwiftDataManager.shared.trainingResults.count }

  var averageScore: Int {
    let results = SwiftDataManager.shared.trainingResults
    guard !results.isEmpty else { return 0 }
    return results.map(\.score).reduce(0, +) / results.count
  }

  var streak: Int { SessionManager.shared.currentStreak }

  private var chartDays: Int { extendedCharts ? 30 : 7 }
  var chartPeriodLabel: String { extendedCharts ? "30-day activity" : "7-day activity" }

  var periodActivity: [CGFloat] {
    activityCounts(days: chartDays)
  }

  var sessionsThisWeek: Int {
    let calendar = Calendar.current
    let weekStart = calendar.date(byAdding: .day, value: -6, to: .now) ?? .now
    return SwiftDataManager.shared.trainingResults.filter { $0.date >= weekStart }.count
  }

  var testRows: [StatsActivityRow] {
    TestType.allCases.map { row(for: $0) }
  }

  var gameRows: [StatsActivityRow] {
    GameType.allCases.map { row(for: $0) }
  }

  var recentSessions: [TrainingResult] {
    Array(SwiftDataManager.shared.trainingResults.prefix(3))
  }

  var collectionUnique: Int { CollectionStore.uniqueCount }
  var collectionTotal: Int { CollectionStore.totalCount }

  var topDuplicateLabel: String {
    guard let top = CollectionStore.ownedCounts.max(by: { $0.value < $1.value }),
          top.value > 1 else { return "—" }
    return "\(top.key.rank.label)\(top.key.suit.symbol) ×\(top.value)"
  }

  func refresh() {
    SwiftDataManager.shared.refreshData()
  }

  func exportCSV() -> String {
    var lines = ["activityType,score,primaryMetric,secondaryMetric,date"]
    for result in SwiftDataManager.shared.trainingResults {
      let secondary = result.secondaryMetric.map { String($0) } ?? ""
      let date = ISO8601DateFormatter().string(from: result.date)
      lines.append("\(result.activityType),\(result.score),\(result.primaryMetric),\(secondary),\(date)")
    }
    return lines.joined(separator: "\n")
  }

  private func row(for test: TestType) -> StatsActivityRow {
    let results = SwiftDataManager.shared.results(for: test.rawValue)
    return StatsActivityRow(
      id: test.rawValue,
      title: shortTitle(test.title),
      icon: test.icon,
      metricLabel: metricLabel(for: test),
      bestText: bestText(for: test, results: results),
      lastText: lastText(for: test, results: results),
      avgScoreText: avgScoreText(results: results),
      sessions: results.count,
      sparkValues: sparkline(for: test.rawValue),
      chartPeriodLabel: chartPeriodLabel
    )
  }

  private func row(for game: GameType) -> StatsActivityRow {
    let results = SwiftDataManager.shared.results(for: game.rawValue)
    return StatsActivityRow(
      id: game.rawValue,
      title: shortTitle(game.title),
      icon: game.icon,
      metricLabel: "Best score",
      bestText: bestScoreText(results: results),
      lastText: lastGameText(results: results),
      avgScoreText: avgScoreText(results: results),
      sessions: results.count,
      sparkValues: sparkline(for: game.rawValue),
      chartPeriodLabel: chartPeriodLabel
    )
  }

  private func activityCounts(days: Int) -> [CGFloat] {
    let calendar = Calendar.current
    return (0..<days).reversed().map { offset in
      guard let day = calendar.date(byAdding: .day, value: -offset, to: .now) else { return 0 }
      let count = SwiftDataManager.shared.trainingResults.filter {
        calendar.isDate($0.date, inSameDayAs: day)
      }.count
      return CGFloat(count)
    }
  }

  private func sparkline(for activity: String) -> [CGFloat] {
    let calendar = Calendar.current
    let values = (0..<chartDays).reversed().map { offset -> CGFloat in
      guard let day = calendar.date(byAdding: .day, value: -offset, to: .now) else { return 0 }
      let dayResults = SwiftDataManager.shared.trainingResults.filter {
        $0.activityType == activity && calendar.isDate($0.date, inSameDayAs: day)
      }
      return CGFloat(dayResults.count)
    }
    let maxVal = values.max() ?? 1
    return values.map { $0 / max(maxVal, 1) }
  }

  private func shortTitle(_ title: String) -> String {
    title.replacingOccurrences(of: "Card ", with: "")
  }

  private func metricLabel(for test: TestType) -> String {
    switch test {
    case .cardTwinScan, .cardFlipDetection: "Fastest"
    case .cardOddOut: "Best score"
    case .cardRhythmFlash: "Best replay"
    }
  }

  private func bestText(for test: TestType, results: [TrainingResult]) -> String {
    guard !results.isEmpty else { return "—" }
    switch test {
    case .cardTwinScan, .cardFlipDetection, .cardRhythmFlash:
      let hits = results.filter { ($0.secondaryMetric ?? 0) > 0 || $0.score >= SpiritScoreEngine.successScoreFloor }
      guard let ms = hits.map(\.primaryMetric).filter({ $0 > 0 }).min() else { return "—" }
      return formatMs(Int(ms))
    case .cardOddOut:
      guard let best = results.map(\.score).max() else { return "—" }
      return "\(best)%"
    }
  }

  private func lastText(for test: TestType, results: [TrainingResult]) -> String {
    guard let last = results.first else { return "—" }
    switch test {
    case .cardTwinScan, .cardFlipDetection, .cardRhythmFlash:
      let passed = (last.secondaryMetric ?? 0) > 0 || last.score >= SpiritScoreEngine.successScoreFloor
      return passed ? formatMs(Int(last.primaryMetric)) : "Miss"
    case .cardOddOut:
      return "\(last.score)%"
    }
  }

  private func bestScoreText(results: [TrainingResult]) -> String {
    guard let best = results.map(\.score).max() else { return "—" }
    return "\(best)%"
  }

  private func lastGameText(results: [TrainingResult]) -> String {
    guard let last = results.first else { return "—" }
    return "\(last.score)%"
  }

  private func avgScoreText(results: [TrainingResult]) -> String {
    guard !results.isEmpty else { return "—" }
    let avg = results.map(\.score).reduce(0, +) / results.count
    return "\(avg)% avg"
  }

  private func formatMs(_ ms: Int) -> String {
    TimeFormat.secondsLabel(ms: ms)
  }
}
