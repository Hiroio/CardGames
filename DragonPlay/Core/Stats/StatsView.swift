//
//  StatsView.swift
//  DragonPlay
//

import SwiftUI

struct StatsView: View {
  var showsHeader = true
  @Environment(StoreKitManager.self) private var store
  @State private var viewModel = StatsViewModel()
  @State private var segment: StatsSegment = .tests

  private let tileColumns = [
    GridItem(.flexible(), spacing: AppDesign.spacingS),
    GridItem(.flexible(), spacing: AppDesign.spacingS),
  ]

  var body: some View {
    ScrollView {
      VStack(alignment: .leading, spacing: AppDesign.spacingM) {
        if showsHeader {
          ScreenHeaderView(
            title: "Stats",
            subtitle: "Your neon deck performance",
            icon: "chart.bar.fill"
          )
        }

        if !store.isPremium {
          statsPremiumUpsell
        }

        statsHeroCard

        HStack(spacing: AppDesign.spacingS) {
          MetricChip(label: "Sessions", value: "\(viewModel.totalSessions)", expands: true)
          MetricChip(label: "Avg", value: "\(viewModel.averageScore)%", expands: true)
          MetricChip(label: "Streak", value: "\(viewModel.streak)", expands: true)
        }

        collectionSection
        overviewStrip
        statsSegmentControl

        switch segment {
        case .tests:
          LazyVGrid(columns: tileColumns, spacing: AppDesign.spacingS) {
            ForEach(viewModel.testRows) { row in
              StatsActivityTile(row: row, showsChart: store.isPremium)
            }
          }
          .transition(AppTransitions.overlay)
        case .games:
          LazyVGrid(columns: tileColumns, spacing: AppDesign.spacingS) {
            ForEach(viewModel.gameRows) { row in
              StatsActivityTile(row: row, showsChart: store.isPremium)
            }
          }
          .transition(AppTransitions.overlay)
        }

        recentSection
        exportButton
      }
      .padding(.horizontal, AppDesign.screenPadding)
      .padding(.top, showsHeader ? AppDesign.spacingM : AppDesign.spacingS)
      .padding(.bottom, AppDesign.spacingXL)
      .animation(AppDesign.segmentAnimation, value: segment)
    }
    .cardTransparentScroll()
    .onAppear {
      viewModel.extendedCharts = store.isPremium
      viewModel.refresh()
    }
    .onChange(of: store.isPremium) { _, isPremium in
      viewModel.extendedCharts = isPremium
    }
  }

  private var statsPremiumUpsell: some View {
    Button {
      store.presentPaywall()
    } label: {
      HStack(spacing: AppDesign.spacingM) {
        SFSymbolBadge(systemName: "chart.bar.doc.horizontal", size: 34, iconSize: 14)

        VStack(alignment: .leading, spacing: 4) {
          Text("Unlock 30-day charts + CSV export")
            .font(.subheadline.weight(.bold))
            .foregroundStyle(AppDesign.primaryText)
          Text("Premium includes extended activity history")
            .font(.caption)
            .foregroundStyle(AppDesign.secondaryText)
        }

        Spacer(minLength: 0)

        Image(systemName: "lock.fill")
          .font(.caption.weight(.bold))
          .foregroundStyle(AppDesign.accent)
      }
      .cardPanel(padding: AppDesign.spacingM)
    }
    .contentShape(Rectangle())
    .buttonStyle(.plain)
  }

  private var statsHeroCard: some View {
    HStack(spacing: AppDesign.spacingM) {
      ZStack {
        Circle()
          .stroke(AppDesign.timerTrack, lineWidth: 4)
          .frame(width: 64, height: 64)
        Circle()
          .trim(from: 0, to: min(1, CGFloat(viewModel.spiritScore) / 1000))
          .stroke(AppDesign.accent, style: StrokeStyle(lineWidth: 4, lineCap: .round))
          .rotationEffect(.degrees(-90))
          .frame(width: 64, height: 64)
        Text("\(viewModel.spiritScore)")
          .font(.headline.weight(.bold).monospacedDigit())
          .foregroundStyle(AppDesign.primaryText)
      }

      VStack(alignment: .leading, spacing: 4) {
        Label("DRAGON SCORE", systemImage: "sparkles")
          .font(.system(size: 10, weight: .bold))
          .foregroundStyle(AppDesign.tertiaryText)
        Text(viewModel.spiritCaption)
          .font(.subheadline.weight(.semibold))
          .foregroundStyle(AppDesign.primaryText)
        Text("\(viewModel.sessionsThisWeek) sessions this week")
          .font(.caption2)
          .foregroundStyle(AppDesign.secondaryText)
      }

      Spacer(minLength: 0)
    }
    .cardPanel(padding: AppDesign.spacingM)
  }

  private var overviewStrip: some View {
    VStack(alignment: .leading, spacing: AppDesign.spacingS) {
      Text(viewModel.chartPeriodLabel)
        .font(.caption.weight(.bold))
        .foregroundStyle(AppDesign.tertiaryText)

      StatsSquareBarChart(
        values: normalizedPeriodActivity,
        compact: viewModel.periodActivity.count > 14,
        showsDayLabels: viewModel.periodActivity.count <= 14
      )
    }
    .cardPanel(padding: AppDesign.spacingM)
  }

  private var normalizedPeriodActivity: [CGFloat] {
    let values = viewModel.periodActivity
    let maxVal = values.max() ?? 1
    return values.map { $0 / max(maxVal, 1) }
  }

  private var statsSegmentControl: some View {
    HStack(spacing: AppDesign.spacingS) {
      ForEach(StatsSegment.allCases) { item in
        let isSelected = segment == item
        Button {
          withAnimation(AppDesign.segmentAnimation) {
            segment = item
          }
        } label: {
          Label(item.title, systemImage: item.icon)
            .font(.caption.weight(.bold))
            .foregroundStyle(isSelected ? AppDesign.ctaTextOnAccent : AppDesign.secondaryText)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 10)
            .background(
              isSelected ? AppDesign.accent : AppDesign.surface,
              in: RoundedRectangle(cornerRadius: AppDesign.chipCorner, style: .continuous)
            )
            .overlay {
              RoundedRectangle(cornerRadius: AppDesign.chipCorner, style: .continuous)
                .stroke(AppDesign.cardBorder.opacity(0.3), lineWidth: 1)
            }
        }
        .contentShape(Rectangle())
        .buttonStyle(.plain)
      }
    }
  }

  private var collectionSection: some View {
    VStack(alignment: .leading, spacing: AppDesign.spacingS) {
      sectionTitle("Collection")

      HStack(spacing: AppDesign.spacingS) {
        collectionChip("Unique", "\(viewModel.collectionUnique)/36")
        collectionChip("Owned", "\(viewModel.collectionTotal)")
        collectionChip("Top dupe", viewModel.topDuplicateLabel)
      }
    }
  }

  private func collectionChip(_ label: String, _ value: String) -> some View {
    VStack(spacing: 4) {
      Text(label.uppercased())
        .font(.system(size: 9, weight: .bold))
        .foregroundStyle(AppDesign.tertiaryText)
      Text(value)
        .font(.caption.weight(.bold).monospacedDigit())
        .foregroundStyle(AppDesign.primaryText)
        .lineLimit(1)
        .minimumScaleFactor(0.7)
    }
    .frame(maxWidth: .infinity)
    .padding(.vertical, 10)
    .background(AppDesign.surface.opacity(0.85), in: RoundedRectangle(cornerRadius: AppDesign.chipCorner, style: .continuous))
    .overlay {
      RoundedRectangle(cornerRadius: AppDesign.chipCorner, style: .continuous)
        .stroke(AppDesign.cardBorder.opacity(0.28), lineWidth: 1)
    }
  }

  private var recentSection: some View {
    VStack(alignment: .leading, spacing: AppDesign.spacingS) {
      sectionTitle("Recent")

      if viewModel.recentSessions.isEmpty {
        Text("Play a test or game to build your history.")
          .font(.caption)
          .foregroundStyle(AppDesign.secondaryText)
          .cardPanel(padding: AppDesign.spacingM)
      } else {
        VStack(spacing: 0) {
          ForEach(Array(viewModel.recentSessions.enumerated()), id: \.element.id) { index, result in
            StatsRecentRow(result: result)
            if index < viewModel.recentSessions.count - 1 {
              Rectangle()
                .fill(AppDesign.cardBorder.opacity(0.15))
                .frame(height: 1)
                .padding(.leading, 52)
            }
          }
        }
        .cardPanel(padding: 0)
      }
    }
  }

  @ViewBuilder
  private var exportButton: some View {
    if store.isPremium {
      ShareLink(item: viewModel.exportCSV(), preview: SharePreview("Dragon Play Stats")) {
        Label("Export CSV", systemImage: "square.and.arrow.up")
          .frame(maxWidth: .infinity)
      }
      .spiritAccentButton()
    } else {
      Button {
        store.presentPaywall()
      } label: {
        Label("Export CSV — Premium", systemImage: "lock.fill")
          .frame(maxWidth: .infinity)
      }
      .font(.subheadline.weight(.semibold))
      .foregroundStyle(AppDesign.secondaryText)
      .padding(.vertical, 14)
      .background(AppDesign.surface, in: RoundedRectangle(cornerRadius: AppDesign.buttonCorner, style: .continuous))
      .overlay {
        RoundedRectangle(cornerRadius: AppDesign.buttonCorner, style: .continuous)
          .stroke(AppDesign.cardBorder.opacity(0.35), lineWidth: 1)
      }
    }
  }

  private func sectionTitle(_ title: String) -> some View {
    Text(title.uppercased())
      .font(.caption.weight(.bold))
      .foregroundStyle(AppDesign.tertiaryText)
      .tracking(0.6)
  }
}
