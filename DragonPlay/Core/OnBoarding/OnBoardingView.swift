//
//  OnBoardingView.swift
//  DragonPlay
//

import SwiftUI

private struct OnboardingPage: Identifiable {
  let id: Int
  let title: String
  let body: String
}

struct OnBoardingView: View {
  @Environment(AppStorageManager.self) private var appStorage
  let onFinish: () -> Void

  @State private var page = 0

  private let pages: [OnboardingPage] = [
    OnboardingPage(
      id: 0,
      title: "Train focus on the neon deck",
      body: "Quick card reads sharpen attention, memory, and reaction speed."
    ),
    OnboardingPage(
      id: 1,
      title: "Quick tests. Deep card play.",
      body: "Tests are one fast round each. Games let you pick Easy, Medium, or Hard."
    ),
    OnboardingPage(
      id: 2,
      title: "Score 70%+ to earn random cards",
      body: "Build your 36-card collection — duplicates count toward your stash."
    ),
    OnboardingPage(
      id: 3,
      title: "Unlock Hard + Card Shifting with Premium",
      body: "One-time unlock for unlimited sessions, 30-day stats, and CSV export."
    ),
  ]

  var body: some View {
    ZStack {
      AppBackgroundView()

      VStack(spacing: 0) {
        header

        Spacer(minLength: AppDesign.spacingM)

        pageVisual
          .frame(height: 168)
          .id(page)
          .transition(AppTransitions.segmentContent)

        VStack(spacing: AppDesign.spacingM) {
          Text(pages[page].title)
            .font(.title2.weight(.bold))
            .foregroundStyle(AppDesign.primaryText)
            .multilineTextAlignment(.center)

          Text(pages[page].body)
            .font(.body)
            .foregroundStyle(AppDesign.secondaryText)
            .multilineTextAlignment(.center)
            .padding(.horizontal, AppDesign.spacingXL)
        }
        .padding(.top, AppDesign.spacingXL)
        .id("copy-\(page)")
        .transition(AppTransitions.segmentContent)

        OnboardingPageIndicator(count: pages.count, current: page)
          .padding(.top, AppDesign.spacingL)

        Spacer(minLength: AppDesign.spacingM)

        VStack(spacing: AppDesign.spacingM) {
          Button(page == pages.count - 1 ? "Enter Studio" : "Continue") {
            advance()
          }
          .spiritAccentButton()

          if page < pages.count - 1 {
            Button("Skip") {
              complete()
            }
            .font(.subheadline.weight(.medium))
            .foregroundStyle(AppDesign.tertiaryText)
          }
        }
        .padding(.horizontal, AppDesign.screenPadding)
        .padding(.bottom, AppDesign.spacingXL)
      }
    }
    .animation(AppDesign.phaseAnimation, value: page)
  }

  private var header: some View {
    HStack {
      HStack(spacing: 8) {
		  LaunchBrandMark(pulseScale: 1, size: 32)
          .frame(width: 40, height: 36)
        DragonPlayTitleText(size: 16)
      }
      Spacer()
    }
    .padding(.horizontal, AppDesign.screenPadding)
    .padding(.top, AppDesign.spacingM)
  }

  @ViewBuilder
  private var pageVisual: some View {
    switch page {
    case 0:
      OnboardingAnimatedCardFan()
    case 1:
      HStack(alignment: .top, spacing: AppDesign.spacingXL) {
        onboardingTile(symbol: "checklist", title: "Tests", cardSymbol: "eye.fill")
        onboardingTile(symbol: "gamecontroller.fill", title: "Games", cardSymbol: "heart.fill")
      }
      .fixedSize(horizontal: false, vertical: true)
    case 2:
      OnboardingCollectionRing()
    default:
      ZStack(alignment: .topTrailing) {
        CardThumbnailView(symbol: "arrow.left.and.right.square")
          .scaleEffect(1.35)
        Image(systemName: "lock.fill")
          .font(.caption.weight(.bold))
          .foregroundStyle(AppDesign.ctaTextOnAccent)
          .padding(7)
          .background(AppDesign.accent, in: Circle())
          .offset(x: 10, y: -10)
      }
    }
  }

  private func onboardingTile(symbol: String, title: String, cardSymbol: String) -> some View {
    VStack(spacing: AppDesign.spacingS) {
      CardThumbnailView(symbol: cardSymbol)
        .scaleEffect(1.1)
      Label(title, systemImage: symbol)
        .font(.caption.weight(.bold))
        .foregroundStyle(AppDesign.secondaryText)
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
  }

  private func advance() {
    if page < pages.count - 1 {
      withAnimation(AppDesign.phaseAnimation) {
        page += 1
      }
    } else {
      complete()
    }
  }

  private func complete() {
    appStorage.hasCompletedOnboarding = true
    withAnimation(AppDesign.phaseAnimation) {
      onFinish()
    }
  }
}
