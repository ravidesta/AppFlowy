import SwiftUI

// MARK: - Radial/Radar Chart for Assessment Dashboard
// Warm gradient fill from gold at center to purple at edges.
// Tappable spokes drill into dimension history.
// Subtle ambient animation — alive, not static.

struct RadialChartView: View {
    let dimensions: [AssessmentDimension]
    let previousDimensions: [AssessmentDimension]?
    var onDimensionTap: ((AssessmentDimension) -> Void)?

    @State private var animationProgress: CGFloat = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.colorScheme) private var colorScheme

    struct AssessmentDimension: Identifiable {
        let id = UUID()
        let name: String
        let score: Double // 1-10
        let maxScore: Double
    }

    var body: some View {
        GeometryReader { geometry in
            let center = CGPoint(x: geometry.size.width / 2, y: geometry.size.height / 2)
            let radius = min(geometry.size.width, geometry.size.height) / 2 - 40

            ZStack {
                // Background rings
                ForEach(1...5, id: \.self) { ring in
                    let ringRadius = radius * CGFloat(ring) / 5.0
                    Circle()
                        .stroke(
                            Color.luminousGold.opacity(0.1),
                            lineWidth: 0.5
                        )
                        .frame(width: ringRadius * 2, height: ringRadius * 2)
                        .position(center)
                }

                // Spoke lines
                ForEach(0..<dimensions.count, id: \.self) { index in
                    let angle = angleForIndex(index, total: dimensions.count)
                    let endPoint = pointOnCircle(center: center, radius: radius, angle: angle)

                    Path { path in
                        path.move(to: center)
                        path.addLine(to: endPoint)
                    }
                    .stroke(Color.luminousGold.opacity(0.15), lineWidth: 0.5)
                }

                // Previous session ghost overlay
                if let previous = previousDimensions, !previous.isEmpty {
                    radarPath(dimensions: previous, center: center, radius: radius)
                        .fill(Color.luminousDeepPurple.opacity(0.08))
                        .overlay(
                            radarPath(dimensions: previous, center: center, radius: radius)
                                .stroke(Color.luminousDeepPurple.opacity(0.2), lineWidth: 1)
                                .strokeStyle(StrokeStyle(lineWidth: 1, dash: [4, 4]))
                        )
                }

                // Current scores — filled area with gradient
                radarPath(dimensions: dimensions, center: center, radius: radius, progress: animationProgress)
                    .fill(
                        RadialGradient(
                            colors: [
                                Color.luminousGold.opacity(0.4),
                                Color.luminousDeepPurple.opacity(0.2)
                            ],
                            center: .center,
                            startRadius: 10,
                            endRadius: radius
                        )
                    )
                    .overlay(
                        radarPath(dimensions: dimensions, center: center, radius: radius, progress: animationProgress)
                            .stroke(Color.luminousGold, lineWidth: 2)
                    )

                // Score dots and labels
                ForEach(0..<dimensions.count, id: \.self) { index in
                    let dimension = dimensions[index]
                    let angle = angleForIndex(index, total: dimensions.count)
                    let scoreRadius = radius * CGFloat(dimension.score / dimension.maxScore) * animationProgress
                    let dotPoint = pointOnCircle(center: center, radius: scoreRadius, angle: angle)
                    let labelPoint = pointOnCircle(center: center, radius: radius + 25, angle: angle)

                    // Score dot
                    Circle()
                        .fill(Color.luminousGold)
                        .frame(width: 8, height: 8)
                        .shadow(color: Color.luminousGold.opacity(0.5), radius: 4)
                        .position(dotPoint)
                        .onTapGesture {
                            onDimensionTap?(dimension)
                        }

                    // Dimension label
                    Text(dimension.name)
                        .font(.luminousCaption2)
                        .foregroundStyle(Color.luminousAdaptiveSecondaryText(colorScheme))
                        .multilineTextAlignment(.center)
                        .frame(width: 70)
                        .position(labelPoint)
                }
            }
        }
        .aspectRatio(1, contentMode: .fit)
        .onAppear {
            let animation = reduceMotion
                ? Animation.linear(duration: 0.1)
                : LuminousAnimation.scoreGrowth
            withAnimation(animation) {
                animationProgress = 1
            }
        }
    }

    // MARK: - Geometry Helpers
    private func angleForIndex(_ index: Int, total: Int) -> Angle {
        let fraction = Double(index) / Double(total)
        return .degrees(360 * fraction - 90) // Start at top
    }

    private func pointOnCircle(center: CGPoint, radius: CGFloat, angle: Angle) -> CGPoint {
        CGPoint(
            x: center.x + radius * cos(CGFloat(angle.radians)),
            y: center.y + radius * sin(CGFloat(angle.radians))
        )
    }

    private func radarPath(
        dimensions: [AssessmentDimension],
        center: CGPoint,
        radius: CGFloat,
        progress: CGFloat = 1
    ) -> Path {
        Path { path in
            guard !dimensions.isEmpty else { return }

            for (index, dimension) in dimensions.enumerated() {
                let angle = angleForIndex(index, total: dimensions.count)
                let scoreRadius = radius * CGFloat(dimension.score / dimension.maxScore) * progress
                let point = pointOnCircle(center: center, radius: scoreRadius, angle: angle)

                if index == 0 {
                    path.move(to: point)
                } else {
                    path.addLine(to: point)
                }
            }
            path.closeSubpath()
        }
    }
}

#Preview("Radial Chart") {
    RadialChartView(
        dimensions: [
            .init(name: "Somatic\nAwareness", score: 6.8, maxScore: 10),
            .init(name: "Emotional\nRegulation", score: 7.2, maxScore: 10),
            .init(name: "Relational\nDepth", score: 5.5, maxScore: 10),
            .init(name: "Self\nCompassion", score: 8.1, maxScore: 10),
            .init(name: "Cognitive\nFlexibility", score: 6.0, maxScore: 10),
            .init(name: "Meaning\nMaking", score: 7.5, maxScore: 10),
        ],
        previousDimensions: [
            .init(name: "Somatic\nAwareness", score: 6.2, maxScore: 10),
            .init(name: "Emotional\nRegulation", score: 6.8, maxScore: 10),
            .init(name: "Relational\nDepth", score: 5.0, maxScore: 10),
            .init(name: "Self\nCompassion", score: 7.5, maxScore: 10),
            .init(name: "Cognitive\nFlexibility", score: 5.8, maxScore: 10),
            .init(name: "Meaning\nMaking", score: 7.0, maxScore: 10),
        ]
    )
    .frame(width: 350, height: 350)
    .padding()
    .background(Color.luminousWarmWhite)
}
