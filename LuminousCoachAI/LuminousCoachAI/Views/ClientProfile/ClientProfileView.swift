import SwiftUI
import SwiftData

struct ClientProfileView: View {
    let client: Client
    @Environment(\.colorScheme) private var colorScheme
    @State private var selectedTab: ProfileTab = .overview

    enum ProfileTab: String, CaseIterable {
        case overview = "Overview"
        case sessions = "Sessions"
        case assessment = "Assessment"
        case progress = "Progress Arc"
    }

    var body: some View {
        ZStack {
            Color.luminousAdaptiveBackground(colorScheme)
                .ignoresSafeArea()

            ScrollView {
                VStack(spacing: 24) {
                    // Header
                    profileHeader
                        .luminousFadeIn(delay: 0)

                    // Tab selector
                    tabSelector
                        .luminousFadeIn(delay: 0.1)

                    // Content
                    tabContent
                        .luminousFadeIn(delay: 0.15)
                }
                .padding(20)
            }
        }
        .navigationTitle(client.name)
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
    }

    // MARK: - Profile Header
    private var profileHeader: some View {
        LuminousAccentCard {
            HStack(spacing: 20) {
                // Avatar
                Circle()
                    .fill(Color.luminousPurpleGradient)
                    .frame(width: 72, height: 72)
                    .overlay(
                        Text(client.name.prefix(1).uppercased())
                            .font(.system(size: 32, weight: .medium))
                            .foregroundStyle(Color.luminousWarmWhite)
                    )
                    .shadow(color: Color.luminousDeepPurple.opacity(0.3), radius: 8)

                VStack(alignment: .leading, spacing: 6) {
                    Text(client.name)
                        .font(.luminousTitle)
                        .luminousHeaderStyle()

                    HStack(spacing: 16) {
                        Label("\(client.sessionCount) sessions", systemImage: "text.book.closed.fill")
                            .font(.luminousCaption)
                            .foregroundStyle(Color.luminousAdaptiveSecondaryText(colorScheme))

                        Label(
                            client.firstSessionDate.formatted(.dateTime.month(.abbreviated).year()),
                            systemImage: "calendar"
                        )
                        .font(.luminousCaption)
                        .foregroundStyle(Color.luminousAdaptiveSecondaryText(colorScheme))
                    }
                }

                Spacer()
            }
        }
    }

    // MARK: - Tab Selector
    private var tabSelector: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(ProfileTab.allCases, id: \.self) { tab in
                    Button {
                        withAnimation(LuminousAnimation.standard) {
                            selectedTab = tab
                        }
                    } label: {
                        Text(tab.rawValue)
                            .font(.luminousSubheadline)
                            .foregroundStyle(
                                selectedTab == tab
                                    ? Color.luminousWarmWhite
                                    : Color.luminousAdaptiveText(colorScheme)
                            )
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                            .background(
                                Capsule()
                                    .fill(
                                        selectedTab == tab
                                            ? Color.luminousGold
                                            : Color.luminousAdaptiveCard(colorScheme)
                                    )
                            )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    // MARK: - Tab Content
    @ViewBuilder
    private var tabContent: some View {
        switch selectedTab {
        case .overview:
            overviewContent
        case .sessions:
            sessionsContent
        case .assessment:
            AssessmentDashboardView(client: client)
        case .progress:
            ProgressArcView(client: client)
        }
    }

    // MARK: - Overview
    private var overviewContent: some View {
        VStack(spacing: 16) {
            // Assessment snapshot
            if !client.currentAssessment.isEmpty {
                LuminousCard {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Assessment Snapshot")
                            .font(.luminousTitle3)
                            .luminousHeaderStyle()

                        RadialChartView(
                            dimensions: client.currentAssessment.map { score in
                                RadialChartView.AssessmentDimension(
                                    name: score.dimensionName,
                                    score: score.score,
                                    maxScore: 10
                                )
                            },
                            previousDimensions: nil
                        )
                        .frame(height: 250)
                    }
                }
            }

            // Active frameworks
            if !client.activeFrameworks.isEmpty {
                LuminousCard {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Active Frameworks")
                            .font(.luminousTitle3)
                            .luminousHeaderStyle()

                        FlowLayout(spacing: 8) {
                            ForEach(client.activeFrameworks, id: \.self) { framework in
                                Text(framework)
                                    .font(.luminousCaption)
                                    .foregroundStyle(Color.luminousDeepPurple)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 6)
                                    .background(
                                        Capsule()
                                            .fill(Color.luminousPurpleMist)
                                    )
                            }
                        }
                    }
                }
            }

            // Next session prep
            if let latestSession = client.latestSession,
               let prep = latestSession.nextSessionPrep {
                LuminousAccentCard {
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text("Next Session Prep")
                                .font(.luminousTitle3)
                                .luminousHeaderStyle()
                            Spacer()
                            Image(systemName: "pin.fill")
                                .foregroundStyle(Color.luminousGold)
                        }

                        VStack(alignment: .leading, spacing: 8) {
                            prepRow(label: "Where they are", value: prep.clientState)
                            prepRow(label: "Explore next", value: prep.exploreNext)
                            prepRow(label: "Opening question", value: "\"\(prep.openingQuestion)\"")
                            prepRow(label: "Framework ready", value: prep.frameworkReady)
                        }
                    }
                }
            }
        }
    }

    private func prepRow(label: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label.uppercased())
                .font(.luminousCaption2)
                .foregroundStyle(Color.luminousGold)
                .kerning(1)
            Text(value)
                .font(.luminousSubheadline)
                .foregroundStyle(Color.luminousAdaptiveText(colorScheme))
                .luminousTextStyle(lineSpacing: 4)
        }
    }

    // MARK: - Sessions
    private var sessionsContent: some View {
        let sorted = client.sessions.sorted { $0.date > $1.date }
        return VStack(spacing: 12) {
            ForEach(sorted) { session in
                SessionHistoryCard(session: session)
            }

            if sorted.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "text.book.closed")
                        .font(.system(size: 32))
                        .foregroundStyle(Color.luminousGold.opacity(0.5))
                    Text("No sessions yet")
                        .font(.luminousBody)
                        .foregroundStyle(Color.luminousAdaptiveSecondaryText(colorScheme))
                }
                .padding(.vertical, 40)
            }
        }
    }
}

// MARK: - Session History Card
struct SessionHistoryCard: View {
    let session: CoachingSession
    @State private var isExpanded = false
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        LuminousCard {
            VStack(alignment: .leading, spacing: 12) {
                // Header
                Button {
                    withAnimation(LuminousAnimation.standard) {
                        isExpanded.toggle()
                    }
                } label: {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(session.date, format: .dateTime.month(.wide).day().year())
                                .font(.luminousBody)
                                .foregroundStyle(Color.luminousAdaptiveText(colorScheme))

                            if let summary = session.summaryNarrative {
                                Text(summary)
                                    .font(.luminousCaption)
                                    .foregroundStyle(Color.luminousAdaptiveSecondaryText(colorScheme))
                                    .lineLimit(isExpanded ? nil : 2)
                            }
                        }

                        Spacer()

                        Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                            .font(.luminousCaption)
                            .foregroundStyle(Color.luminousGold.opacity(0.5))
                    }
                }
                .buttonStyle(.plain)

                // Expanded content
                if isExpanded, let analysis = session.decodedAnalysis {
                    Divider()
                        .overlay(Color.luminousGold.opacity(0.2))

                    // Key moments
                    if !analysis.sessionSummary.keyMoments.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            ForEach(analysis.sessionSummary.keyMoments) { moment in
                                HStack(alignment: .top, spacing: 8) {
                                    Image(systemName: moment.typeIcon)
                                        .font(.luminousCaption)
                                        .foregroundStyle(
                                            moment.type == "breakthrough"
                                                ? Color.luminousGold
                                                : Color.luminousAccentRose
                                        )

                                    Text(moment.moment)
                                        .font(.luminousCaption)
                                        .foregroundStyle(Color.luminousAdaptiveText(colorScheme))
                                }
                            }
                        }
                    }

                    // Frameworks used
                    if !session.frameworkRecommendations.isEmpty {
                        HStack {
                            ForEach(session.frameworkRecommendations, id: \.self) { fw in
                                Text(fw)
                                    .font(.luminousCaption2)
                                    .foregroundStyle(Color.luminousDeepPurple)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 3)
                                    .background(
                                        Capsule()
                                            .fill(Color.luminousPurpleMist)
                                    )
                            }
                        }
                    }
                }
            }
        }
    }
}

// MARK: - Flow Layout for framework tags
struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = layout(proposal: proposal, subviews: subviews)
        return result.size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = layout(proposal: proposal, subviews: subviews)
        for (index, position) in result.positions.enumerated() {
            subviews[index].place(at: CGPoint(x: bounds.minX + position.x, y: bounds.minY + position.y), proposal: .unspecified)
        }
    }

    private func layout(proposal: ProposedViewSize, subviews: Subviews) -> (size: CGSize, positions: [CGPoint]) {
        let maxWidth = proposal.width ?? .infinity
        var positions: [CGPoint] = []
        var currentX: CGFloat = 0
        var currentY: CGFloat = 0
        var lineHeight: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if currentX + size.width > maxWidth && currentX > 0 {
                currentX = 0
                currentY += lineHeight + spacing
                lineHeight = 0
            }
            positions.append(CGPoint(x: currentX, y: currentY))
            lineHeight = max(lineHeight, size.height)
            currentX += size.width + spacing
        }

        return (CGSize(width: maxWidth, height: currentY + lineHeight), positions)
    }
}
