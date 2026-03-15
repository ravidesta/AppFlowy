import SwiftUI
import SwiftData
#if canImport(Speech)
import Speech
#endif

struct SessionInputView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme

    @Query(sort: \Client.updatedAt, order: .reverse)
    private var clients: [Client]

    @State private var sessionNotes = ""
    @State private var selectedClient: Client?
    @State private var showClientPicker = false
    @State private var newClientName = ""
    @State private var isAnalyzing = false
    @State private var analysisResult: SessionAnalysis?
    @State private var showAnalysis = false
    @State private var searchText = ""
    @State private var showNewClientField = false

    @FocusState private var isNotesFocused: Bool

    var body: some View {
        NavigationStack {
            ZStack {
                Color.luminousAdaptiveBackground(colorScheme)
                    .ignoresSafeArea()

                VStack(spacing: 0) {
                    // Client selector
                    clientSelector
                        .padding(.horizontal, 20)
                        .padding(.top, 16)
                        .luminousFadeIn(delay: 0)

                    // The journal page — the core of the app
                    journalInput
                        .luminousFadeIn(delay: 0.1)

                    // Bottom toolbar
                    bottomBar
                        .luminousFadeIn(delay: 0.2)
                }

                // Loading overlay
                if isAnalyzing {
                    analysisLoadingOverlay
                }
            }
            .navigationTitle("Session Notes")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .foregroundStyle(Color.luminousGold)
                }
            }
            .sheet(isPresented: $showAnalysis) {
                if let analysis = analysisResult,
                   let client = selectedClient,
                   let session = client.latestSession {
                    AIAnalysisOutputView(analysis: analysis, session: session)
                }
            }
        }
    }

    // MARK: - Client Selector
    private var clientSelector: some View {
        VStack(spacing: 8) {
            if let client = selectedClient {
                HStack {
                    Circle()
                        .fill(Color.luminousGoldGradient)
                        .frame(width: 32, height: 32)
                        .overlay(
                            Text(client.name.prefix(1).uppercased())
                                .font(.system(size: 14, weight: .medium))
                                .foregroundStyle(Color.luminousWarmWhite)
                        )

                    Text(client.name)
                        .font(.luminousBody)
                        .foregroundStyle(Color.luminousAdaptiveText(colorScheme))

                    if client.sessionCount > 0 {
                        Text("Session \(client.sessionCount + 1)")
                            .font(.luminousCaption)
                            .foregroundStyle(Color.luminousGold)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 2)
                            .background(
                                Capsule()
                                    .fill(Color.luminousGold.opacity(0.1))
                            )
                    }

                    Spacer()

                    Button("Change") {
                        selectedClient = nil
                    }
                    .buttonStyle(.luminousGhost)
                }
            } else {
                // Client search / select
                VStack(spacing: 12) {
                    HStack {
                        Image(systemName: "magnifyingglass")
                            .foregroundStyle(Color.luminousGold.opacity(0.6))

                        TextField("Search or add a client...", text: $searchText)
                            .font(.luminousBody)
                            .textFieldStyle(.plain)

                        if !searchText.isEmpty {
                            Button {
                                searchText = ""
                            } label: {
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundStyle(Color.luminousAdaptiveSecondaryText(colorScheme))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(12)
                    .background(
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .fill(Color.luminousAdaptiveCard(colorScheme))
                            .overlay(
                                RoundedRectangle(cornerRadius: 10, style: .continuous)
                                    .stroke(Color.luminousGold.opacity(0.2), lineWidth: 1)
                            )
                    )

                    // Filtered client list
                    let filtered = filteredClients
                    if !filtered.isEmpty {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(filtered) { client in
                                    Button {
                                        withAnimation(LuminousAnimation.standard) {
                                            selectedClient = client
                                        }
                                    } label: {
                                        HStack(spacing: 6) {
                                            Circle()
                                                .fill(Color.luminousDeepPurple.opacity(0.3))
                                                .frame(width: 24, height: 24)
                                                .overlay(
                                                    Text(client.name.prefix(1).uppercased())
                                                        .font(.luminousCaption2)
                                                        .foregroundStyle(Color.luminousDeepPurple)
                                                )
                                            Text(client.name)
                                                .font(.luminousCaption)
                                                .foregroundStyle(Color.luminousAdaptiveText(colorScheme))
                                        }
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 8)
                                        .background(
                                            Capsule()
                                                .fill(Color.luminousAdaptiveCard(colorScheme))
                                                .shadow(color: Color.black.opacity(0.05), radius: 2)
                                        )
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                    }

                    // Create new client inline
                    if !searchText.isEmpty && !clients.contains(where: { $0.name.localizedCaseInsensitiveContains(searchText) }) {
                        Button {
                            createNewClient(name: searchText)
                        } label: {
                            HStack {
                                Image(systemName: "plus.circle.fill")
                                    .foregroundStyle(Color.luminousGold)
                                Text("Create \"\(searchText)\"")
                                    .font(.luminousSubheadline)
                                    .foregroundStyle(Color.luminousGold)
                            }
                            .padding(.vertical, 4)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    // MARK: - Journal Input
    private var journalInput: some View {
        TextEditor(text: $sessionNotes)
            .font(.luminousBodyLarge)
            .luminousTextStyle(lineSpacing: 8)
            .scrollContentBackground(.hidden)
            .padding(20)
            .background(Color.clear)
            .focused($isNotesFocused)
            .overlay(alignment: .topLeading) {
                if sessionNotes.isEmpty {
                    Text("Write your session notes here, or tap the mic to dictate...")
                        .font(.luminousBodyLarge)
                        .foregroundStyle(Color.luminousAdaptiveSecondaryText(colorScheme).opacity(0.6))
                        .padding(24)
                        .allowsHitTesting(false)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .onAppear {
                isNotesFocused = true
            }
    }

    // MARK: - Bottom Bar
    private var bottomBar: some View {
        HStack(spacing: 16) {
            // Word count
            Text("\(wordCount) words")
                .font(.luminousCaption)
                .foregroundStyle(Color.luminousAdaptiveSecondaryText(colorScheme))

            Spacer()

            // Mic button
            Button {
                // Speech recognition - placeholder for native speech framework
            } label: {
                Image(systemName: "mic.fill")
                    .font(.system(size: 20))
                    .foregroundStyle(Color.luminousGold)
                    .frame(width: 44, height: 44)
                    .background(
                        Circle()
                            .fill(Color.luminousGold.opacity(0.1))
                    )
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Dictate session notes")

            // Analyze button
            Button {
                analyzeSession()
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "sparkles")
                    Text("Analyze Session")
                }
            }
            .buttonStyle(.luminousPrimary)
            .disabled(sessionNotes.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || selectedClient == nil)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
        .background(
            Rectangle()
                .fill(.ultraThinMaterial)
                .ignoresSafeArea(edges: .bottom)
        )
    }

    // MARK: - Loading Overlay
    private var analysisLoadingOverlay: some View {
        ZStack {
            Color.black.opacity(0.3)
                .ignoresSafeArea()

            LuminousGlassCard {
                VStack(spacing: 20) {
                    Circle()
                        .fill(Color.luminousGoldGradient)
                        .frame(width: 60, height: 60)
                        .luminousGlow()

                    Text("Analyzing session...")
                        .font(.luminousTitle3)
                        .luminousHeaderStyle()

                    Text("Extracting insights, patterns, and wisdom from your notes.")
                        .font(.luminousSubheadline)
                        .foregroundStyle(Color.luminousAdaptiveSecondaryText(colorScheme))
                        .multilineTextAlignment(.center)
                }
                .padding(20)
            }
            .frame(maxWidth: 300)
        }
        .transition(.opacity)
    }

    // MARK: - Logic
    private var filteredClients: [Client] {
        if searchText.isEmpty { return Array(clients.prefix(10)) }
        return clients.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
    }

    private var wordCount: Int {
        sessionNotes.split(separator: " ").count
    }

    private func createNewClient(name: String) {
        let client = Client(name: name)
        modelContext.insert(client)
        selectedClient = client
        searchText = ""
    }

    private func analyzeSession() {
        guard let client = selectedClient else { return }

        // Create the session record
        let session = CoachingSession(rawNotes: sessionNotes, client: client)
        modelContext.insert(session)

        withAnimation(LuminousAnimation.standard) {
            isAnalyzing = true
        }

        // Call AI service
        Task {
            let result = await AIService.shared.analyzeSession(
                notes: sessionNotes,
                client: client,
                previousSessions: Array(client.sessions.sorted { $0.date > $1.date }.prefix(10))
            )

            await MainActor.run {
                withAnimation(LuminousAnimation.standard) {
                    isAnalyzing = false
                }

                switch result {
                case .success(let analysis):
                    session.storeAnalysis(analysis)

                    // Store assessment updates
                    for update in analysis.assessmentUpdate.dimensions {
                        let score = AssessmentScore(
                            dimensionName: update.name,
                            score: update.newScore,
                            previousScore: update.previousScore,
                            rationale: update.rationale,
                            client: client,
                            session: session
                        )
                        modelContext.insert(score)
                    }

                    client.updatedAt = Date()
                    analysisResult = analysis
                    showAnalysis = true

                case .failure:
                    // Show placeholder analysis for now
                    let placeholder = AIService.placeholderAnalysis()
                    session.storeAnalysis(placeholder)
                    analysisResult = placeholder
                    showAnalysis = true
                }
            }
        }
    }
}
