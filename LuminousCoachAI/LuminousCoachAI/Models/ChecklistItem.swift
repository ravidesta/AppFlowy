import Foundation
import SwiftData
import SwiftUI

@Model
final class ChecklistItem {
    var id: UUID
    var title: String
    var subtitle: String?
    var icon: String
    var isCompleted: Bool
    var completedAt: Date?
    var sortOrder: Int
    var category: String
    var resetDaily: Bool

    var createdAt: Date

    init(
        title: String,
        subtitle: String? = nil,
        icon: String = "circle",
        sortOrder: Int = 0,
        category: String = "morning",
        resetDaily: Bool = true
    ) {
        self.id = UUID()
        self.title = title
        self.subtitle = subtitle
        self.icon = icon
        self.isCompleted = false
        self.sortOrder = sortOrder
        self.category = category
        self.resetDaily = resetDaily
        self.createdAt = Date()
    }

    func toggle() {
        isCompleted.toggle()
        completedAt = isCompleted ? Date() : nil
    }

    /// Whether this item needs resetting (completed before today)
    var needsReset: Bool {
        guard resetDaily, isCompleted, let completed = completedAt else { return false }
        return !Calendar.current.isDateInToday(completed)
    }

    // MARK: - Default Morning Checklist
    static func defaultMorningChecklist() -> [ChecklistItem] {
        [
            ChecklistItem(
                title: "Magnesium",
                subtitle: "Take morning supplement",
                icon: "pill.fill",
                sortOrder: 0,
                category: "morning"
            ),
            ChecklistItem(
                title: "Massage Gun",
                subtitle: "Targeted muscle release",
                icon: "waveform.path.ecg",
                sortOrder: 1,
                category: "morning"
            ),
            ChecklistItem(
                title: "Sensory Processing Brush",
                subtitle: "Gentle brushing protocol",
                icon: "hand.draw.fill",
                sortOrder: 2,
                category: "morning"
            ),
            ChecklistItem(
                title: "Drink Water",
                subtitle: "Full glass, room temperature",
                icon: "drop.fill",
                sortOrder: 3,
                category: "morning"
            ),
            ChecklistItem(
                title: "Melt Method",
                subtitle: "Soft body work & release",
                icon: "figure.mind.and.body",
                sortOrder: 4,
                category: "morning"
            ),
        ]
    }
}
