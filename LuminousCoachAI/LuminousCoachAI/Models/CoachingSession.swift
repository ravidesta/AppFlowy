import Foundation
import SwiftData

@Model
final class CoachingSession {
    var id: UUID
    var date: Date
    var rawNotes: String
    var analysisJSON: String?
    var client: Client?

    // Denormalized for quick access
    var summaryNarrative: String?
    var frameworkRecommendations: [String]
    var nextSessionPrepJSON: String?

    var createdAt: Date
    var updatedAt: Date

    // Assessment updates from this session
    @Relationship(deleteRule: .cascade, inverse: \AssessmentScore.session)
    var assessmentUpdates: [AssessmentScore]

    init(
        rawNotes: String,
        client: Client? = nil,
        date: Date = Date()
    ) {
        self.id = UUID()
        self.date = date
        self.rawNotes = rawNotes
        self.client = client
        self.frameworkRecommendations = []
        self.createdAt = Date()
        self.updatedAt = Date()
        self.assessmentUpdates = []
    }

    // MARK: - Analysis Decoding
    var decodedAnalysis: SessionAnalysis? {
        guard let json = analysisJSON,
              let data = json.data(using: .utf8) else { return nil }
        return try? JSONDecoder().decode(SessionAnalysis.self, from: data)
    }

    func storeAnalysis(_ analysis: SessionAnalysis) {
        if let data = try? JSONEncoder().encode(analysis),
           let json = String(data: data, encoding: .utf8) {
            self.analysisJSON = json
            self.summaryNarrative = analysis.sessionSummary.narrative
            self.frameworkRecommendations = [analysis.frameworkRecommendations.primary.name]
                + analysis.frameworkRecommendations.secondary.map(\.name)
            if let prepData = try? JSONEncoder().encode(analysis.nextSessionPrep),
               let prepJSON = String(data: prepData, encoding: .utf8) {
                self.nextSessionPrepJSON = prepJSON
            }
            self.updatedAt = Date()
        }
    }

    var nextSessionPrep: NextSessionPrep? {
        guard let json = nextSessionPrepJSON,
              let data = json.data(using: .utf8) else { return nil }
        return try? JSONDecoder().decode(NextSessionPrep.self, from: data)
    }
}

// MARK: - AI Analysis Response Structures

struct SessionAnalysis: Codable {
    let sessionSummary: SessionSummary
    let assessmentUpdate: AssessmentUpdate
    let frameworkRecommendations: FrameworkRecommendations
    let nextSessionPrep: NextSessionPrep
    let journalingPrompts: [JournalingPrompt]

    enum CodingKeys: String, CodingKey {
        case sessionSummary = "session_summary"
        case assessmentUpdate = "assessment_update"
        case frameworkRecommendations = "framework_recommendations"
        case nextSessionPrep = "next_session_prep"
        case journalingPrompts = "journaling_prompts"
    }

    // Convenience
    var clientState: String? { nextSessionPrep.clientState }
}

struct SessionSummary: Codable {
    let narrative: String
    let keyMoments: [KeyMoment]

    enum CodingKeys: String, CodingKey {
        case narrative
        case keyMoments = "key_moments"
    }
}

struct KeyMoment: Codable, Identifiable {
    var id: String { moment }
    let moment: String
    let type: String // "breakthrough", "resistance", "shift"
    let quote: String?

    var typeIcon: String {
        switch type {
        case "breakthrough": return "sparkles"
        case "resistance": return "hand.raised.fill"
        case "shift": return "arrow.triangle.turn.up.right.diamond.fill"
        default: return "circle.fill"
        }
    }
}

struct AssessmentUpdate: Codable {
    let dimensions: [DimensionUpdate]
}

struct DimensionUpdate: Codable, Identifiable {
    var id: String { name }
    let name: String
    let previousScore: Double
    let newScore: Double
    let rationale: String

    enum CodingKeys: String, CodingKey {
        case name
        case previousScore = "previous_score"
        case newScore = "new_score"
        case rationale
    }

    var delta: Double { newScore - previousScore }
    var improved: Bool { delta > 0 }
}

struct FrameworkRecommendations: Codable {
    let primary: FrameworkRec
    let secondary: [FrameworkRec]
}

struct FrameworkRec: Codable, Identifiable {
    var id: String { name }
    let name: String
    let rationale: String
}

struct NextSessionPrep: Codable {
    let clientState: String
    let exploreNext: String
    let openingQuestion: String
    let frameworkReady: String

    enum CodingKeys: String, CodingKey {
        case clientState = "client_state"
        case exploreNext = "explore_next"
        case openingQuestion = "opening_question"
        case frameworkReady = "framework_ready"
    }
}

struct JournalingPrompt: Codable, Identifiable {
    var id: String { prompt }
    let prompt: String
    let frameworkSource: String

    enum CodingKeys: String, CodingKey {
        case prompt
        case frameworkSource = "framework_source"
    }
}
