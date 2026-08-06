//
//  LaunchViewModel.swift
//  DragonPlay
//

import Foundation

@MainActor
@Observable
final class LaunchViewModel {
  var progress: CGFloat = 0
  var statusText = "Starting up…"
  var isReady = false

  private let minimumDisplaySeconds: TimeInterval = 1.05

  func bootstrap(store: StoreKitManager) async {
    let startedAt = Date()
    isReady = false
    progress = 0
    statusText = "Shuffling the neon deck…"

    SwiftDataManager.shared.refreshData()
    progress = 0.35

    statusText = "Dealing Studio challenges…"
    try? await Task.sleep(for: .milliseconds(140))
    progress = 0.6

    statusText = "Checking Premium access…"
    await store.refreshAccess()
    await store.fetchProducts()
    progress = 1
    statusText = "Ready"

    let elapsed = Date().timeIntervalSince(startedAt)
    if elapsed < minimumDisplaySeconds {
      try? await Task.sleep(for: .seconds(minimumDisplaySeconds - elapsed))
    }

    isReady = true
  }
}
