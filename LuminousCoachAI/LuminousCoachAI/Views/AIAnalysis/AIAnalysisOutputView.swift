import SwiftUI

struct AIAnalysisOutputView: View {
    let analysis: SessionAnalysis
    let session: CoachingSession
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ZStack {
                Color.luminousAdaptiveBackground(colorScheme)
                    .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 20) {
                        // Card 1 — Session Summary
                        sessionSummaryCard
                            .luminousFadeIn(delay: 0.0)

                        // Card 2 — Assessment Update
                        assessmentUpdateCard
                            .luminousFadeIn(delay: 0.1)

                        // Card 3 — Framework Recommendations
                        frameworkCard
                            .luminousFadeIn(delay: 0.2)

                        // Card 4 — Next Session Prep
                        nextSessionPrepCard
                            .luminousFadeIn(delay: 0.3)

                        // Card 5 — Journaling Prompts
                        journalingPromptsCard
                            .luminousFadeIn(delay: 0.4)

                        Spacer(minLength: 40)
                    }
                    .padding(20)
                }
            }
            .navigationTitle("Session Analysis")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                        .foregroundStyle(Color.luminousGold)
                }
            }
        }
    }

    // MARK: - Card 1: Session Summary
    private var sessionSummaryCard: some View {
        LuminousCard {
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    Image(systemName: "text.alignleft")
                        .foregroundStyle(Color.luminousGold)
                    Text("Session Summary")
                        .font(.luminousTitle2)
                        .luminousHeaderStyle()
                }

                Text(analysis.sessionSummary.narrative)
                    .font(.luminousBody)
                    .luminousBodyStyle()
                    .luminousTextStyle()

                // Key moments
                if !analysis.sessionSummary.keyMoments.isEmpty {
                    Divider()
                        .overlay(Color.luminousGold.opacity(0.2))

                    ForEach(analysis.sessionSummary.keyMoments) { moment in
                        HStack(alignment: .top, spacing: 12) {
                            // Gold accent bar for breakthroughs
                            RoundedRectangle(cornerRadius: 2)
                                .fill(
                                    moment.type == "breakthrough"
                                        ? Color.luminousGold
                                        : moment.type == "resistance"
                                            ? Color.luminousAccentRose.opacity(0.6)
                                            : Color.luminousDeepPurple.opacity(0.5)
                                )
                                .frame(width: 3)

                            VStack(alignment: .leading, spacing: 4) {
                                HStack(spacing: 6) {
                                    if moment.type == "breakthrough" {
                                        Text("✨")
                                    }
                                    Text(moment.moment)
                                        .font(.luminousSubheadline)
                                        .foregroundStyle(Color.luminousAdaptiveText(colorScheme))
                                }

                                if let quote = moment.quote {
                                    Text("\"\(quote)\"")
                                        .font(.luminousCaption)
                                        .italic()
                                        .foregroundStyle(Color.luminousAdaptiveSecondaryText(colorScheme))
                                }
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }
            }
        }
    }

    // MARK: - Card 2: Assessment Update
    private var assessmentUpdateCard: some View {
        LuminousCard {
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    Image(systemName: "chart.line.uptrend.xyaxis")
                        .foregroundStyle(Color.luminousGold)
                    Text("Assessment Update")
                        .font(.luminousTitle2)
                        .luminousHeaderStyle()
                }

                // Mini radial chart showing deltas
                if !analysis.assessmentUpdate.dimensions.isEmpty {
                    ForEach(analysis.assessmentUpdate.dimensions) { dim in
                        HStack(spacing: 12) {
                            // Dimension name
                            Text(dim.name)
                                .font(.luminousSubheadline)
                                .foregroundStyle(Color.luminousAdaptiveText(colorScheme))
                                .frame(width: 120, alignment: .leading)

                            // Score bar
                            GeometryReader { geo in
                                ZStack(alignment: .leading) {
                                    // Background
                                    RoundedRectangle(cornerRadius: 4)
                                        .fill(Color.luminousGold.opacity(0.1))

                                    // Previous score
                                    RoundedRectangle(cornerRadius: 4)
                                        .fill(Color.luminousDeepPurple.opacity(0.2))
                                        .frame(width: geo.size.width * dim.previousScore / 10)

                                    // Current score
                                    RoundedRectangle(cornerRadius: 4)
                                        .fill(Color.luminousGoldGradient)
                                        .frame(width: geo.size.width * dim.newScore / 10)
                                }
                            }
                            .frame(height: 8)

                            // Score text
                            HStack(spacing: 2) {
                                Text(String(format: "%.1f", dim.previousScore))
                                    .foregroundStyle(Color.luminousAdaptiveSecondaryText(colorScheme))
                                Image(systemName: "arrow.right")
                                    .font(.system(size: 8))
                                    .foregroundStyle(Color.luminousGold)
                                Text(String(format: "%.1f", dim.newScore))
                                    .foregroundStyle(dim.improved ? Color.luminousSuccessGreen : Color.luminousAccentRose)

                                Image(systemName: dim.improved ? "arrow.up" : "arrow.down")
                                    .font(.system(size: 10))
                                    .foregroundStyle(dim.improved ? Color.luminousSuccessGreen : Color.luminousAccentRose)
                            }
                            .font(.luminousCaption)
                            .frame(width: 100, alignment: .trailing)
                        }
                        .frame(height: 24)
                    }
                }
            }
        }
    }

    // MARK: - Card 3: Framework Recommendations
    private var frameworkCard: some View {
        LuminousCard {
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    Image(systemName: "lightbulb.fill")
                        .foregroundStyle(Color.luminousGold)
                    Text("Framework Recommendations")
                        .font(.luminousTitle2)
                        .luminousHeaderStyle()
                }

                // Primary framework
                LuminousAccentCard {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("PRIMARY")
                                .font(.luminousCaption2)
                                .foregroundStyle(Color.luminousGold)
                                .kerning(1.5)
                            Spacer()
                        }

                        Text(analysis.frameworkRecommendations.primary.name)
                            .font(.luminousTitle3)
                            .luminousHeaderStyle()

                        Text(analysis.frameworkRecommendations.primary.rationale)
                            .font(.luminousSubheadline)
                            .foregroundStyle(Color.luminousAdaptiveSecondaryText(colorScheme))
                            .luminousTextStyle(lineSpacing: 4)
                    }
                }

                // Secondary frameworks
                if !analysis.frameworkRecommendations.secondary.isEmpty {
                    Text("ALSO CONSIDER")
                        .font(.luminousCaption2)
                        .foregroundStyle(Color.luminousAdaptiveSecondaryText(colorScheme))
                        .kerning(1.5)

                    ForEach(analysis.frameworkRecommendations.secondary) { fw in
                        HStack(alignment: .top, spacing: 12) {
                            Circle()
                                .fill(Color.luminousDeepPurple.opacity(0.3))
                                .frame(width: 8, height: 8)
                                .padding(.top, 6)

                            VStack(alignment: .leading, spacing: 4) {
                                Text(fw.name)
                                    .font(.luminousBody)
                                    .foregroundStyle(Color.luminousAdaptiveText(colorScheme))
                                Text(fw.rationale)
                                    .font(.luminousCaption)
                                    .foregroundStyle(Color.luminousAdaptiveSecondaryText(colorScheme))
                            }
                        }
                    }
                }
            }
        }
    }

    // MARK: - Card 4: Next Session Prep
    private var nextSessionPrepCard: some View {
        LuminousAccentCard {
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    Image(systemName: "arrow.forward.circle.fill")
                        .foregroundStyle(Color.luminousGold)
                    Text("Next Session Prep")
                        .font(.luminousTitle2)
                        .luminousHeaderStyle()
                    Spacer()
                    Image(systemName: "pin")
                        .foregroundStyle(Color.luminousGold.opacity(0.5))
                }

                VStack(alignment: .leading, spacing: 12) {
                    prepField(label: "WHERE THEY ARE", value: analysis.nextSessionPrep.clientState)
                    prepField(label: "EXPLORE NEXT", value: analysis.nextSessionPrep.exploreNext)
                    prepField(
                        label: "OPENING QUESTION",
                        value: "\"\(analysis.nextSessionPrep.openingQuestion)\"",
                        isQuote: true
                    )
                    prepField(label: "FRAMEWORK READY", value: analysis.nextSessionPrep.frameworkReady)
                }
            }
        }
    }

    private func prepField(label: String, value: String, isQuote: Bool = false) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label)
                .font(.luminousCaption2)
                .foregroundStyle(Color.luminousGold)
                .kerning(1)

            Text(value)
                .font(isQuote ? .luminousBody : .luminousSubheadline)
                .italic(isQuote)
                .foregroundStyle(Color.luminousAdaptiveText(colorScheme))
                .luminousTextStyle(lineSpacing: 4)
        }
    }

    // MARK: - Card 5: Journaling Prompts
    private var journalingPromptsCard: some View {
        LuminousCard {
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    Image(systemName: "book.fill")
                        .foregroundStyle(Color.luminousGold)
                    Text("Client Journaling Prompts")
                        .font(.luminousTitle2)
                        .luminousHeaderStyle()
                }

                ForEach(Array(analysis.journalingPrompts.enumerated()), id: \.offset) { index, prompt in
                    VStack(alignment: .leading, spacing: 8) {
                        Text(prompt.prompt)
                            .font(.luminousBody)
                            .italic()
                            .foregroundStyle(Color.luminousAdaptiveText(colorScheme))
                            .luminousTextStyle()

                        HStack {
                            Text("From: \(prompt.frameworkSource)")
                                .font(.luminousCaption2)
                                .foregroundStyle(Color.luminousDeepPurple.opacity(0.7))

                            Spacer()

                            // Copy button
                            Button {
                                #if os(iOS)
                                UIPasteboard.general.string = prompt.prompt
                                #elseif os(macOS)
                                NSPasteboard.general.clearContents()
                                NSPasteboard.general.setString(prompt.prompt, forType: .string)
                                #endif
                            } label: {
                                Label("Copy", systemImage: "doc.on.doc")
                                    .font(.luminousCaption)
                            }
                            .buttonStyle(.luminousGhost)
                        }
                    }
                    .padding(12)
                    .background(
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .fill(Color.luminousPurpleMist.opacity(colorScheme == .dark ? 0.15 : 0.3))
                    )

                    if index < analysis.journalingPrompts.count - 1 {
                        Divider()
                            .overlay(Color.luminousGold.opacity(0.1))
                    }
                }
            }
        }
    }
}
