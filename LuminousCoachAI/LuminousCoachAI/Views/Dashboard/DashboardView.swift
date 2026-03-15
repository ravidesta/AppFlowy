import SwiftUI
import SwiftData

struct DashboardView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.colorScheme) private var colorScheme
    @AppStorage("coachName") private var coachName = "Coach"

    @Query(sort: \CoachingSession.date, order: .reverse)
    private var recentSessions: [CoachingSession]

    @Query(sort: \Client.updatedAt, order: .reverse)
    private var clients: [Client]

    @Binding var showNewSession: Bool

    var body: some View {
        NavigationStack {
            ZStack {
                // Background
                Color.luminousAdaptiveBackground(colorScheme)
                    .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 24) {
                        // Header with greeting and warm gradient
                        headerSection
                            .luminousFadeIn(delay: 0)

                        // Upcoming sessions
                        if !upcomingSessions.isEmpty {
                            upcomingSection
                                .luminousFadeIn(delay: 0.1)
                        }

                        // Quick morning checklist peek
                        checklistPeekSection
                            .luminousFadeIn(delay: 0.15)

                        // Recent activity
                        if !recentSessions.isEmpty {
                            recentActivitySection
                                .luminousFadeIn(delay: 0.2)
                        }

                        // Empty state
                        if clients.isEmpty {
                            emptyState
                                .luminousFadeIn(delay: 0.1)
                        }

                        Spacer(minLength: 80)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 8)
                }

                // FAB
                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        LuminousFAB(
                            title: "New Session Notes",
                            icon: "plus",
                            action: { showNewSession = true }
                        )
                        .luminousFadeIn(delay: 0.3)
                    }
                    .padding(24)
                }
            }
            .navigationTitle("")
            #if os(iOS)
            .navigationBarHidden(true)
            #endif
        }
    }

    // MARK: - Header
    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(greeting)
                        .font(.luminousDisplayTitle)
                        .luminousHeaderStyle()

                    Text(dateString)
                        .font(.luminousSubheadline)
                        .foregroundStyle(Color.luminousAdaptiveSecondaryText(colorScheme))
                }
                Spacer()

                // Gold circle avatar
                Circle()
                    .fill(Color.luminousGoldGradient)
                    .frame(width: 48, height: 48)
                    .overlay(
                        Text(coachName.prefix(1).uppercased())
                            .font(.system(size: 20, weight: .medium))
                            .foregroundStyle(Color.luminousWarmWhite)
                    )
                    .shadow(color: Color.luminousGold.opacity(0.3), radius: 8)
            }
        }
        .padding(.vertical, 16)
        .padding(.horizontal, 4)
        .background(
            Color.luminousHeaderGradient
                .padding(.horizontal, -20)
                .padding(.top, -20)
        )
    }

    // MARK: - Upcoming Sessions
    private var upcomingSessions: [CoachingSession] {
        Array(recentSessions.prefix(3))
    }

    private var upcomingSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Upcoming Sessions")
                .font(.luminousTitle3)
                .luminousHeaderStyle()

            ForEach(upcomingSessions) { session in
                NavigationLink {
                    if let analysis = session.decodedAnalysis {
                        AIAnalysisOutputView(analysis: analysis, session: session)
                    }
                } label: {
                    upcomingSessionCard(session)
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func upcomingSessionCard(_ session: CoachingSession) -> some View {
        LuminousCard {
            HStack(spacing: 16) {
                // Time indicator
                VStack(spacing: 2) {
                    Text(session.date, format: .dateTime.hour().minute())
                        .font(.luminousCaption)
                        .foregroundStyle(Color.luminousGold)
                    Text(session.date, format: .dateTime.weekday(.abbreviated))
                        .font(.luminousCaption2)
                        .foregroundStyle(Color.luminousAdaptiveSecondaryText(colorScheme))
                }
                .frame(width: 50)

                // Gold accent bar
                RoundedRectangle(cornerRadius: 2)
                    .fill(Color.luminousGold.opacity(0.5))
                    .frame(width: 3, height: 40)

                VStack(alignment: .leading, spacing: 4) {
                    Text(session.client?.name ?? "Unknown Client")
                        .font(.luminousBody)
                        .foregroundStyle(Color.luminousAdaptiveText(colorScheme))

                    if let prep = session.nextSessionPrep {
                        Text(prep.exploreNext)
                            .font(.luminousCaption)
                            .foregroundStyle(Color.luminousAdaptiveSecondaryText(colorScheme))
                            .lineLimit(1)
                    }
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.luminousCaption)
                    .foregroundStyle(Color.luminousGold.opacity(0.5))
            }
        }
    }

    // MARK: - Checklist Peek
    private var checklistPeekSection: some View {
        NavigationLink {
            MorningChecklistView()
        } label: {
            LuminousAccentCard {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Morning Ritual")
                            .font(.luminousTitle3)
                            .luminousHeaderStyle()
                        Text("Your daily foundation")
                            .font(.luminousCaption)
                            .foregroundStyle(Color.luminousAdaptiveSecondaryText(colorScheme))
                    }
                    Spacer()
                    Image(systemName: "sun.max.fill")
                        .font(.system(size: 28))
                        .foregroundStyle(Color.luminousGold)
                        .luminousGlow()
                }
            }
        }
        .buttonStyle(.plain)
    }

    // MARK: - Recent Activity
    private var recentActivitySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Recent Sessions")
                .font(.luminousTitle3)
                .luminousHeaderStyle()

            ForEach(Array(recentSessions.prefix(3))) { session in
                NavigationLink {
                    if let analysis = session.decodedAnalysis {
                        AIAnalysisOutputView(analysis: analysis, session: session)
                    }
                } label: {
                    recentSessionCard(session)
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func recentSessionCard(_ session: CoachingSession) -> some View {
        LuminousCard {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text(session.client?.name ?? "Session")
                        .font(.luminousBody)
                        .foregroundStyle(Color.luminousAdaptiveText(colorScheme))
                    Spacer()
                    Text(session.date, format: .dateTime.month().day())
                        .font(.luminousCaption)
                        .foregroundStyle(Color.luminousAdaptiveSecondaryText(colorScheme))
                }

                if let summary = session.summaryNarrative {
                    Text(summary)
                        .font(.luminousCaption)
                        .foregroundStyle(Color.luminousAdaptiveSecondaryText(colorScheme))
                        .lineLimit(2)
                        .luminousTextStyle(lineSpacing: 4)
                }
            }
        }
    }

    // MARK: - Empty State
    private var emptyState: some View {
        VStack(spacing: 20) {
            Image(systemName: "sparkles")
                .font(.system(size: 48))
                .foregroundStyle(Color.luminousGold)
                .luminousGlow()

            Text("Welcome to Luminous Coach")
                .font(.luminousTitle2)
                .luminousHeaderStyle()

            Text("Begin by adding your first client and recording a session. The intelligence will emerge from your words.")
                .font(.luminousBody)
                .luminousBodyStyle()
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)

            Button("Create Your First Session") {
                showNewSession = true
            }
            .buttonStyle(.luminousPrimary)
            .padding(.top, 8)
        }
        .padding(.vertical, 60)
    }

    // MARK: - Helpers
    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        let timeOfDay: String
        switch hour {
        case 0..<12: timeOfDay = "Good morning"
        case 12..<17: timeOfDay = "Good afternoon"
        default: timeOfDay = "Good evening"
        }
        return "\(timeOfDay), \(coachName)."
    }

    private var dateString: String {
        Date().formatted(.dateTime.weekday(.wide).month(.wide).day())
    }
}
