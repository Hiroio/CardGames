//
//  AppTransitions.swift
//  DragonPlay
//

import SwiftUI

enum AppTransitions {
  static let phase: AnyTransition = .opacity.combined(with: .scale(scale: 0.98))
  static let overlay: AnyTransition = .move(edge: .bottom).combined(with: .opacity)
  static let segmentContent: AnyTransition = .opacity.combined(with: .offset(y: 8))
  static let sessionContent: AnyTransition = .opacity
}
