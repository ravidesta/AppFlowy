import SwiftUI

struct ProgressArcView: View {
    let client: Client
    @Environment(\.colorScheme) private var colorScheme
    @State private var selectedSession: CoachingSession?
    @State private var animationProgress: CGFloat = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(spacing: 24) {
            // Title
            LuminousCard {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Growth Journey")
                        .font(.luminousTitle2)
                        .luminousHeaderStyle()

                    Text("The Architecture of Non-Threatening Growth")
                        .font(.luminousCaption)
                        .foregroundStyle(Color.luminousAdaptiveSecondaryText(colorScheme))
                }
            }

            // Timeline visualization
            if !sortedSessions.isEmpty {
                timelineView
                    .frame(height: 200)
                    .padding(.horizontal, 8)
            }

            // Selected session detail
            if let selected = selectedSession {
                sessionDetailCard(selected)
                    .transition(.opacity.combined(with: .move(edge: .bottom)))
            }

            // Client Story — AI-generated journey narrative
            clientStoryCard

            if sortedSessions.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "point.topleft.down.to.point.bottomright.curvepath")
                        .font(.system(size: 40))
                        .foregroundStyle(Color.luminousGold.opacity(0.4))
                    Text("The journey begins with a first session")
                        .font(.luminousBody)
                        .foregroundStyle(Color.luminousAdaptiveSecondaryText(colorScheme))
                }
                .padding(.vertical, 40)
            }
        }
        .onAppear {
            let anim = reduceMotion
                ? Animation.linear(duration: 0.1)
                : LuminousAnimation.ambient
            withAnimation(anim) {
                animationProgress = 1
            }
        }
    }

    // MARK: - Timeline
    private var timelineView: some View {
        GeometryReader { geo in
            let sessions = sortedSessions
            let width = geo.size.width
            let height = geo.size.height

            ZStack {
                // Trend line path — gentle mountain path feel
                Path { path in
                    guard sessions.count > 1 else { return }
                    let stepX = width / CGFloat(sessions.count - 1)

                    for (index, session) in sessions.enumerated() {
                        let x = CGFloat(index) * stepX
                        let significance = sessionSignificance(session)
                        let y = height * 0.8 - (height * 0.6 * significance * animationProgress)

                        if index == 0 {
                            path.move(to: CGPoint(x: x, y: y))
                        } else {
                            let prevX = CGFloat(index - 1) * stepX
                            let prevSig = sessionSignificance(sessions[index - 1])
                            let prevY = height * 0.8 - (height * 0.6 * prevSig * animationProgress)

                            // Smooth curve
                            let controlX1 = prevX + stepX * 0.4
                            let controlX2 = x - stepX * 0.4
                            path.addCurve(
                                to: CGPoint(x: x, y: y),
                                control1: CGPoint(x: controlX1, y: prevY),
                                control2: CGPoint(x: controlX2, y: y)
                            )
                        }
                    }
                }
                .stroke(
                    LinearGradient(
                        colors: [Color.luminousGold, Color.luminousDeepPurple],
                        startPoint: .leading,
                        endPoint: .trailing
                    ),
                    style: StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round)
                )
                .opacity(Double(animationProgress))

                // Session nodes
                ForEach(Array(sessions.enumerated()), id: \.element.id) { index, session in
                    let stepX = width / max(CGFloat(sessions.count - 1), 1)
                    let x = sessions.count == 1 ? width / 2 : CGFloat(index) * stepX
                    let significance = sessionSignificance(session)
                    let y = height * 0.8 - (height * 0.6 * significance * animationProgress)
                    let nodeSize = 8 + significance * 12

                    Circle()
                        .fill(phaseColor(for: session))
                        .frame(width: nodeSize, height: nodeSize)
                        .shadow(color: phaseColor(for: session).opacity(0.4), radius: 4)
                        .position(x: x, y: y)
                        .onTapGesture {
                            withAnimation(LuminousAnimation.standard) {
                                selectedSession = selectedSession?.id == session.id ? nil : session
                            }
                        }
                        .accessibilityLabel("Session \(index + 1)")
                }

                // Date labels
                if sessions.count <= 8 {
                    ForEach(Array(sessions.enumerated()), id: \.element.id) { index, session in
                        let stepX = width / max(CGFloat(sessions.count - 1), 1)
                        let x = sessions.count == 1 ? width / 2 : CGFloat(index) * stepX

                        Text(session.date, format: .dateTime.month(.narrow).day())
                            .font(.luminousCaption2)
                            .foregroundStyle(Color.luminousAdaptiveSecondaryText(colorScheme))
                            .position(x: x, y: height * 0.95)
                    }
                }
            }
        }
    }

    // MARK: - Session Detail Popover
    private func sessionDetailCard(_ session: CoachingSession) -> some View {
        LuminousAccentCard {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text(session.date, format: .dateTime.month(.wide).day().year())
                        .font(.luminousBody)
                        .foregroundStyle(Color.luminousAdaptiveText(colorScheme))
                    Spacer()
                    Button {
                        withAnimation(LuminousAnimation.standard) {
                            selectedSession = nil
                        }
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(Color.luminousAdaptiveSecondaryText(colorScheme))
                    }
                    .buttonStyle(.plain)
                }

                if let summary = session.summaryNarrative {
                    Text(summary)
                        .font(.luminousSubheadline)
                        .foregroundStyle(Color.luminousAdaptiveSecondaryText(colorScheme))
                        .luminousTextStyle(lineSpacing: 4)
                }

                if !session.frameworkRecommendations.isEmpty {
                    HStack(spacing: 6) {
                        ForEach(session.frameworkRecommendations, id: \.self) { fw in
                            Text(fw)
                                .font(.luminousCaption2)
                                .foregroundStyle(Color.luminousDeepPurple)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 3)
                                .background(Capsule().fill(Color.luminousPurpleMist))
                        }
                    }
                }
            }
        }
    }

    // MARK: - Client Story
    private var clientStoryCard: some View {
        Group {
            if let latestSession = client.latestSession,
               let analysis = latestSession.decodedAnalysis {
                LuminousCard {
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Image(systemName: "book.closed.fill")
                                .foregroundStyle(Color.luminousGold)
                            Text("Client Story")
                                .font(.luminousTitle3)
                                .luminousHeaderStyle()
                        }

                        Text("After \(client.sessionCount) sessions since \(client.firstSessionDate.formatted(.dateTime.month(.wide).year())), \(client.name) \(analysis.nextSessionPrep.clientState)")
                            .font(.luminousBody)
                            .luminousBodyStyle()
                            .luminousTextStyle()
                    }
                }
            }
        }
    }

    // MARK: - Helpers
    private var sortedSessions: [CoachingSession] {
        client.sessions.sorted { $0.date < $1.date }
    }

    private func sessionSignificance(_ session: CoachingSession) -> CGFloat {
        guard let analysis = session.decodedAnalysis else { return 0.3 }
        let breakthroughs = analysis.sessionSummary.keyMoments.filter { $0.type == "breakthrough" }.count
        let dimensionShifts = analysis.assessmentUpdate.dimensions.reduce(0.0) { $0 + abs($1.delta) }
        return min(CGFloat(0.3 + Double(breakthroughs) * 0.15 + dimensionShifts * 0.05), 1.0)
    }

    private func phaseColor(for session: CoachingSession) -> Color {
        guard let analysis = session.decodedAnalysis else { return Color.luminousGold.opacity(0.5) }
        let hasBreakthrough = analysis.sessionSummary.keyMoments.contains { $0.type == "breakthrough" }
        if hasBreakthrough { return Color.luminousGold }
        let hasResistance = analysis.sessionSummary.keyMoments.contains { $0.type == "resistance" }
        if hasResistance { return Color.luminousAccentRose }
        return Color.luminousDeepPurple.opacity(0.7)
    }
}
