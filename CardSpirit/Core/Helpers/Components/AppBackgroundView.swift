//
//  AppBackgroundView.swift
//  CardSpirit
//

import SwiftUI

struct AppBackgroundView: View {
  var showsAmbientSuits = true

  var body: some View {
    ZStack {
      AppDesign.background.ignoresSafeArea()
      if showsAmbientSuits {
        AmbientSuitPattern()
          .ignoresSafeArea()
      }
    }
  }
}
