import SwiftUI
import SwiftData

struct AssessmentDashboardView: View {
    let client: Client
    @Environment(\.colorScheme) private var colorScheme
    @State private var sortMode: SortMode = .score
    @State private var selectedDimension: String?

    enum SortMode: String, CaseIterable {
        case score = "Score"
        case changed = "Most Changed"
        case alphabetical = "A-Z"
    }

    var body: some View {
        VStack(spacing: 24) {
            // Radial chart
            if !currentScores.isEmpty {
                LuminousCard {
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Assessment Overview")
                            .font(.luminousTitle2)
                            .luminousHeaderStyle()

                        RadialChartView(
                            dimensions: currentScores.map { score in
                                RadialChartView.AssessmentDimension(
                                    name: score.dimensionName,
                                    score: score.score,
                                    maxScore: 10
                                )
                            },
                            previousDimensions: previousScores.isEmpty ? nil : previousScores.map { score in
                                RadialChartView.AssessmentDimension(
                                    name: score.dimensionName,
                                    score: score.score,
                                    maxScore: 10
                                )
                            },
                            onDimensionTap: { dim in
                                withAnimation(LuminousAnimation.standard) {
                                    selectedDimension = dim.name
                                }
                            }
                        )
                        .frame(height: 300)
                    }
                }
            }

            // Sort controls
            HStack {
                Text("Dimensions")
                    .font(.luminousTitle3)
                    .luminousHeaderStyle()
                Spacer()
                Picker("Sort", selection: $sortMode) {
                    ForEach(SortMode.allCases, id: \.self) { mode in
                        Text(mode.rawValue).tag(mode)
                    }
                }
                .pickerStyle(.segmented)
                .frame(maxWidth: 250)
            }

            // Dimension list
            LazyVStack(spacing: 8) {
                ForEach(sortedScores, id: \.id) { score in
                    dimensionRow(score)
                }
            }

            if currentScores.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "chart.bar.fill")
                        .font(.system(size: 32))
                        .foregroundStyle(Color.luminousGold.opacity(0.4))
                    Text("No assessment data yet")
                        .font(.luminousBody)
                        .foregroundStyle(Color.luminousAdaptiveSecondaryText(colorScheme))
                    Text("Assessment scores will appear after the AI analyzes session notes.")
                        .font(.luminousCaption)
                        .foregroundStyle(Color.luminousAdaptiveSecondaryText(colorScheme))
                        .multilineTextAlignment(.center)
                }
                .padding(.vertical, 40)
            }
        }
    }

    // MARK: - Dimension Row
    private func dimensionRow(_ score: AssessmentScore) -> some View {
        LuminousCard {
            HStack(spacing: 16) {
                // Score circle
                ZStack {
                    Circle()
                        .stroke(Color.luminousGold.opacity(0.2), lineWidth: 3)
                        .frame(width: 44, height: 44)

                    Circle()
                        .trim(from: 0, to: score.score / 10)
                        .stroke(Color.luminousGold, style: StrokeStyle(lineWidth: 3, lineCap: .round))
                        .frame(width: 44, height: 44)
                        .rotationEffect(.degrees(-90))

                    Text(String(format: "%.1f", score.score))
                        .font(.luminousCaption)
                        .foregroundStyle(Color.luminousGold)
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text(score.dimensionName)
                        .font(.luminousBody)
                        .foregroundStyle(Color.luminousAdaptiveText(colorScheme))

                    if let lastUpdated = score.session?.date {
                        Text("Updated \(lastUpdated, format: .dateTime.month(.abbreviated).day())")
                            .font(.luminousCaption2)
                            .foregroundStyle(Color.luminousAdaptiveSecondaryText(colorScheme))
                    }
                }

                Spacer()

                // Trend
                HStack(spacing: 4) {
                    Image(systemName: score.trend.icon)
                        .font(.luminousCaption)
                        .foregroundStyle(score.trend.color)

                    if let delta = score.delta {
                        Text(String(format: "%+.1f", delta))
                            .font(.luminousCaption)
                            .foregroundStyle(score.trend.color)
                    }
                }
            }
        }
    }

    // MARK: - Data
    private var currentScores: [AssessmentScore] {
        client.currentAssessment
    }

    private var previousScores: [AssessmentScore] {
        // Get second-most-recent scores for ghost overlay
        let grouped = Dictionary(grouping: client.assessmentScores) { $0.dimensionName }
        return grouped.compactMap { _, scores in
            let sorted = scores.sorted { $0.sessionDate > $1.sessionDate }
            return sorted.count > 1 ? sorted[1] : nil
        }
    }

    private var sortedScores: [AssessmentScore] {
        switch sortMode {
        case .score:
            return currentScores.sorted { $0.score < $1.score }
        case .changed:
            return currentScores.sorted { abs($0.delta ?? 0) > abs($1.delta ?? 0) }
        case .alphabetical:
            return currentScores.sorted { $0.dimensionName < $1.dimensionName }
        }
    }
}
