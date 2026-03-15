import Foundation
import SwiftData

@Model
final class Client {
    var id: UUID
    var name: String
    var firstSessionDate: Date
    var notes: String
    var createdAt: Date
    var updatedAt: Date

    // Relationships
    @Relationship(deleteRule: .cascade, inverse: \CoachingSession.client)
    var sessions: [CoachingSession]

    @Relationship(deleteRule: .cascade, inverse: \AssessmentScore.client)
    var assessmentScores: [AssessmentScore]

    // Computed
    var sessionCount: Int { sessions.count }

    var latestSession: CoachingSession? {
        sessions.sorted { $0.date > $1.date }.first
    }

    var currentAssessment: [AssessmentScore] {
        // Get the most recent score for each dimension
        let grouped = Dictionary(grouping: assessmentScores) { $0.dimensionName }
        return grouped.compactMap { _, scores in
            scores.sorted { $0.sessionDate > $1.sessionDate }.first
        }
    }

    var activeFrameworks: [String] {
        let allFrameworks = sessions.flatMap { session in
            session.frameworkRecommendations
        }
        return Array(Set(allFrameworks)).sorted()
    }

    init(
        name: String,
        firstSessionDate: Date = Date(),
        notes: String = ""
    ) {
        self.id = UUID()
        self.name = name
        self.firstSessionDate = firstSessionDate
        self.notes = notes
        self.createdAt = Date()
        self.updatedAt = Date()
        self.sessions = []
        self.assessmentScores = []
    }
}

// MARK: - Kegan Stage
extension Client {
    var keganStageDescription: String {
        guard let latest = latestSession,
              let analysis = latest.decodedAnalysis else {
            return "Not yet assessed"
        }
        // Extract from assessment profile if available
        return analysis.clientState ?? "In progress"
    }
}
