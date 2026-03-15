import Foundation
import SwiftData

@Model
final class AssessmentScore {
    var id: UUID
    var dimensionName: String
    var score: Double  // 1.0 - 10.0
    var previousScore: Double?
    var rationale: String?
    var sessionDate: Date

    var client: Client?
    var session: CoachingSession?

    var createdAt: Date

    init(
        dimensionName: String,
        score: Double,
        previousScore: Double? = nil,
        rationale: String? = nil,
        sessionDate: Date = Date(),
        client: Client? = nil,
        session: CoachingSession? = nil
    ) {
        self.id = UUID()
        self.dimensionName = dimensionName
        self.score = score
        self.previousScore = previousScore
        self.rationale = rationale
        self.sessionDate = sessionDate
        self.client = client
        self.session = session
        self.createdAt = Date()
    }

    var delta: Double? {
        guard let prev = previousScore else { return nil }
        return score - prev
    }

    var trend: ScoreTrend {
        guard let d = delta else { return .stable }
        if d > 0.3 { return .rising }
        if d < -0.3 { return .falling }
        return .stable
    }

    enum ScoreTrend: String {
        case rising, falling, stable

        var icon: String {
            switch self {
            case .rising: return "arrow.up.right"
            case .falling: return "arrow.down.right"
            case .stable: return "arrow.right"
            }
        }

        var color: SwiftUI.Color {
            switch self {
            case .rising: return .luminousSuccessGreen
            case .falling: return .luminousAccentRose
            case .stable: return .luminousGold
            }
        }
    }
}
