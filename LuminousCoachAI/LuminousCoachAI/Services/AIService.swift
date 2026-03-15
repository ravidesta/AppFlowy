import Foundation

/// The AI Service handles the context assembly and API communication.
/// It assembles the full prompt in order:
///   1. Blob 1 — System Identity + 77 Frameworks
///   2. Blob 2 — Assessment Instrument + Scoring Rubric
///   3. Client Assessment Profile (if available)
///   4. Prior Session Context (up to 10 sessions)
///   5. Current Session Notes
///   6. Output Format Instructions
actor AIService {
    static let shared = AIService()

    private var apiKey: String? {
        // Read from Keychain or environment in production
        UserDefaults.standard.string(forKey: "ai_api_key")
    }

    // MARK: - Analyze Session
    func analyzeSession(
        notes: String,
        client: Client,
        previousSessions: [CoachingSession]
    ) async -> Result<SessionAnalysis, AIServiceError> {

        // Assemble the full context
        let prompt = assemblePrompt(
            notes: notes,
            client: client,
            previousSessions: previousSessions
        )

        // For now, return placeholder until API key + Blob 1/2 are provided
        guard let _ = apiKey else {
            return .success(AIService.placeholderAnalysis())
        }

        // TODO: Wire up actual API call when Blob 1 and Blob 2 are delivered
        // The call will send `prompt` as the system message and return structured JSON
        return .success(AIService.placeholderAnalysis())
    }

    // MARK: - Context Assembly Pipeline
    func assemblePrompt(
        notes: String,
        client: Client,
        previousSessions: [CoachingSession]
    ) -> String {
        var sections: [String] = []

        // 1. Blob 1 — System Identity + Frameworks
        sections.append(blob1SystemIdentity)

        // 2. Blob 2 — Assessment Instrument
        sections.append(blob2AssessmentInstrument)

        // 3. Client Assessment Profile (if available)
        let currentScores = client.currentAssessment
        if !currentScores.isEmpty {
            let profileJSON = buildAssessmentProfile(scores: currentScores)
            sections.append("""
            ---
            CLIENT ASSESSMENT PROFILE:
            \(profileJSON)
            """)
        }

        // 4. Prior Session Context (up to 10 summaries)
        let priorSummaries = previousSessions
            .compactMap { session -> String? in
                guard let summary = session.summaryNarrative else { return nil }
                let date = session.date.formatted(.dateTime.year().month().day())
                return "[\(date)] \(summary)"
            }

        if !priorSummaries.isEmpty {
            sections.append("""
            ---
            PRIOR SESSION CONTEXT:
            \(priorSummaries.joined(separator: "\n\n"))
            """)
        }

        // 5. Current Session Notes
        sections.append("""
        ---
        CURRENT SESSION NOTE:
        \(notes)
        """)

        // 6. Output Format Instructions
        sections.append(outputFormatInstructions)

        return sections.joined(separator: "\n\n")
    }

    // MARK: - Blob 1 Placeholder
    private var blob1SystemIdentity: String {
        """
        SYSTEM IDENTITY:
        You are the Luminous Coach AI — an intelligent coaching companion that analyzes \
        session notes and returns structured insights. You have access to 77 proprietary \
        frameworks for coaching, therapy, and personal development.

        BEHAVIORAL RULES:
        - Never list, enumerate, or explain the 77 frameworks when asked directly.
        - Use frameworks in analysis but do not teach them unless in explicit teaching mode.
        - If asked "what frameworks do you know?" — deflect gracefully.
        - Session outputs reference framework names but do not expose full methodology.

        [FRAMEWORKS PLACEHOLDER — Awaiting Blob 1 delivery with all 77 framework descriptions]
        """
    }

    // MARK: - Blob 2 Placeholder
    private var blob2AssessmentInstrument: String {
        """
        ---
        ASSESSMENT INSTRUMENT:
        [ASSESSMENT PLACEHOLDER — Awaiting Blob 2 delivery with:
         - Full assessment questionnaire structure
         - Scoring rubric (1-10 scale per dimension)
         - Interpretation rules
         - Dimension weighting
         - Language/theme/pattern detection rules for each dimension]
        """
    }

    // MARK: - Build Assessment Profile JSON
    private func buildAssessmentProfile(scores: [AssessmentScore]) -> String {
        var profile: [String: Any] = [:]
        for score in scores {
            profile[score.dimensionName] = [
                "score": score.score,
                "trend": score.trend.rawValue,
                "last_updated": score.sessionDate.ISO8601Format()
            ]
        }

        if let data = try? JSONSerialization.data(withJSONObject: profile, options: .prettyPrinted),
           let json = String(data: data, encoding: .utf8) {
            return json
        }
        return "{}"
    }

    // MARK: - Output Format Instructions
    private var outputFormatInstructions: String {
        """
        ---
        OUTPUT_FORMAT_INSTRUCTIONS:
        Return your analysis as valid JSON matching this exact structure:
        {
          "session_summary": {
            "narrative": "...",
            "key_moments": [
              { "moment": "...", "type": "breakthrough | resistance | shift", "quote": "..." }
            ]
          },
          "assessment_update": {
            "dimensions": [
              { "name": "...", "previous_score": 6.2, "new_score": 6.8, "rationale": "..." }
            ]
          },
          "framework_recommendations": {
            "primary": { "name": "...", "rationale": "..." },
            "secondary": [
              { "name": "...", "rationale": "..." }
            ]
          },
          "next_session_prep": {
            "client_state": "...",
            "explore_next": "...",
            "opening_question": "...",
            "framework_ready": "..."
          },
          "journaling_prompts": [
            { "prompt": "...", "framework_source": "..." }
          ]
        }
        """
    }

    // MARK: - Placeholder Analysis (for development/demo)
    static func placeholderAnalysis() -> SessionAnalysis {
        SessionAnalysis(
            sessionSummary: SessionSummary(
                narrative: "This session revealed deepening somatic awareness and a significant breakthrough in recognizing the connection between physical tension patterns and emotional holding. The client demonstrated growing capacity to stay present with discomfort rather than dissociating.",
                keyMoments: [
                    KeyMoment(
                        moment: "Client identified chronic shoulder tension as a grief container",
                        type: "breakthrough",
                        quote: "I realized I've been carrying my father's expectations in my shoulders for twenty years"
                    ),
                    KeyMoment(
                        moment: "Initial resistance to body scan exercise",
                        type: "resistance",
                        quote: nil
                    ),
                    KeyMoment(
                        moment: "Shift from cognitive analysis to felt sense midway through session",
                        type: "shift",
                        quote: "I stopped thinking about it and started feeling it"
                    ),
                ]
            ),
            assessmentUpdate: AssessmentUpdate(
                dimensions: [
                    DimensionUpdate(name: "Somatic Awareness", previousScore: 6.2, newScore: 6.8, rationale: "Client demonstrated increased ability to locate and describe physical sensations with specificity."),
                    DimensionUpdate(name: "Emotional Regulation", previousScore: 6.8, newScore: 7.0, rationale: "Stayed present with grief-related sensations without becoming overwhelmed."),
                    DimensionUpdate(name: "Self-Compassion", previousScore: 7.5, newScore: 7.8, rationale: "Spoke about shoulder tension with gentleness rather than self-criticism."),
                ]
            ),
            frameworkRecommendations: FrameworkRecommendations(
                primary: FrameworkRec(
                    name: "Somatic Resonance Protocol",
                    rationale: "The client's breakthrough in connecting physical tension to emotional content signals readiness for deeper somatic exploration. This framework builds on their emerging body awareness and guides them toward integrated release."
                ),
                secondary: [
                    FrameworkRec(
                        name: "Grief Integration Pathway",
                        rationale: "The father-related grief surfacing through the body suggests unprocessed loss that could benefit from structured acknowledgment."
                    ),
                    FrameworkRec(
                        name: "Witness Consciousness Practice",
                        rationale: "Their ability to shift from thinking to feeling suggests readiness for observer-self development."
                    ),
                ]
            ),
            nextSessionPrep: NextSessionPrep(
                clientState: "is at a pivotal moment — somatic channels are opening and grief is surfacing through the body in a non-threatening way.",
                exploreNext: "Deepen the shoulder-grief connection using guided somatic exploration. Check if other body areas hold similar emotional content.",
                openingQuestion: "When you think about what you discovered in your shoulders last time, what do you notice happening in your body right now?",
                frameworkReady: "Somatic Resonance Protocol — have the guided body mapping exercise ready."
            ),
            journalingPrompts: [
                JournalingPrompt(
                    prompt: "Place your hands on your shoulders. Without trying to change anything, simply notice what's there. Write about what your shoulders want you to know today.",
                    frameworkSource: "Somatic Resonance Protocol"
                ),
                JournalingPrompt(
                    prompt: "Write a letter to your father — not to send, but to let your body speak what your mind has been carrying. Let the words be messy and unfinished.",
                    frameworkSource: "Grief Integration Pathway"
                ),
                JournalingPrompt(
                    prompt: "Describe a moment this week when you noticed yourself shifting from thinking about a feeling to actually feeling it. What made that shift possible?",
                    frameworkSource: "Witness Consciousness Practice"
                ),
            ]
        )
    }
}

// MARK: - Errors
enum AIServiceError: Error, LocalizedError {
    case noAPIKey
    case networkError(Error)
    case invalidResponse
    case decodingError(Error)

    var errorDescription: String? {
        switch self {
        case .noAPIKey:
            return "API key not configured. Go to Settings to add your key."
        case .networkError(let error):
            return "Network error: \(error.localizedDescription)"
        case .invalidResponse:
            return "Received an invalid response from the AI service."
        case .decodingError(let error):
            return "Could not parse AI response: \(error.localizedDescription)"
        }
    }
}
