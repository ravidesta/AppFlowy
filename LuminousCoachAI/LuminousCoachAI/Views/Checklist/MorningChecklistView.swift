import SwiftUI
import SwiftData

struct MorningChecklistView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.colorScheme) private var colorScheme

    @Query(
        filter: #Predicate<ChecklistItem> { $0.category == "morning" },
        sort: \ChecklistItem.sortOrder
    )
    private var checklistItems: [ChecklistItem]

    @State private var hasSeeded = false

    var body: some View {
        NavigationStack {
            ZStack {
                Color.luminousAdaptiveBackground(colorScheme)
                    .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 24) {
                        // Header
                        headerSection
                            .luminousFadeIn(delay: 0)

                        // Progress ring
                        progressSection
                            .luminousFadeIn(delay: 0.1)

                        // Checklist items
                        VStack(spacing: 12) {
                            ForEach(Array(displayItems.enumerated()), id: \.element.id) { index, item in
                                checklistRow(item)
                                    .luminousFadeIn(delay: 0.15 + Double(index) * 0.05)
                            }
                        }

                        Spacer(minLength: 40)
                    }
                    .padding(20)
                }
            }
            .navigationTitle("Morning Ritual")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .onAppear {
                seedDefaultsIfNeeded()
                resetStaleItems()
            }
        }
    }

    // MARK: - Header
    private var headerSection: some View {
        VStack(spacing: 8) {
            Text("Morning Ritual")
                .font(.luminousDisplayTitle)
                .luminousHeaderStyle()

            Text("Your daily foundation for presence and vitality")
                .font(.luminousSubheadline)
                .foregroundStyle(Color.luminousAdaptiveSecondaryText(colorScheme))
        }
        .padding(.top, 8)
    }

    // MARK: - Progress
    private var progressSection: some View {
        let completed = displayItems.filter(\.isCompleted).count
        let total = displayItems.count
        let progress = total > 0 ? Double(completed) / Double(total) : 0

        return LuminousAccentCard {
            HStack(spacing: 24) {
                // Progress ring
                ZStack {
                    Circle()
                        .stroke(Color.luminousGold.opacity(0.15), lineWidth: 6)
                        .frame(width: 80, height: 80)

                    Circle()
                        .trim(from: 0, to: progress)
                        .stroke(
                            Color.luminousGoldGradient,
                            style: StrokeStyle(lineWidth: 6, lineCap: .round)
                        )
                        .frame(width: 80, height: 80)
                        .rotationEffect(.degrees(-90))
                        .animation(LuminousAnimation.scoreGrowth, value: progress)

                    VStack(spacing: 0) {
                        Text("\(completed)")
                            .font(.luminousNumeric)
                            .foregroundStyle(Color.luminousGold)
                        Text("of \(total)")
                            .font(.luminousCaption2)
                            .foregroundStyle(Color.luminousAdaptiveSecondaryText(colorScheme))
                    }
                }

                VStack(alignment: .leading, spacing: 4) {
                    if completed == total && total > 0 {
                        Text("All complete!")
                            .font(.luminousTitle3)
                            .luminousHeaderStyle()
                        Text("You've laid a beautiful foundation for today.")
                            .font(.luminousCaption)
                            .foregroundStyle(Color.luminousAdaptiveSecondaryText(colorScheme))
                    } else {
                        Text("Keep going")
                            .font(.luminousTitle3)
                            .luminousHeaderStyle()
                        Text("\(total - completed) remaining — you've got this.")
                            .font(.luminousCaption)
                            .foregroundStyle(Color.luminousAdaptiveSecondaryText(colorScheme))
                    }
                }

                Spacer()
            }
        }
    }

    // MARK: - Checklist Row
    private func checklistRow(_ item: ChecklistItem) -> some View {
        Button {
            withAnimation(LuminousAnimation.standard) {
                item.toggle()
            }
        } label: {
            LuminousCard {
                HStack(spacing: 16) {
                    // Tactile checkbox
                    ZStack {
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .fill(
                                item.isCompleted
                                    ? Color.luminousGoldGradient
                                    : LinearGradient(
                                        colors: [Color.clear],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                            )
                            .frame(width: 32, height: 32)
                            .overlay(
                                RoundedRectangle(cornerRadius: 8, style: .continuous)
                                    .stroke(
                                        item.isCompleted
                                            ? Color.clear
                                            : Color.luminousGold.opacity(0.4),
                                        lineWidth: 2
                                    )
                            )
                            .shadow(
                                color: item.isCompleted
                                    ? Color.luminousGold.opacity(0.3)
                                    : Color.clear,
                                radius: 6,
                                y: 2
                            )

                        if item.isCompleted {
                            Image(systemName: "checkmark")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundStyle(Color.luminousWarmWhite)
                        }
                    }

                    // Icon
                    Image(systemName: item.icon)
                        .font(.system(size: 20))
                        .foregroundStyle(
                            item.isCompleted
                                ? Color.luminousGold
                                : Color.luminousAdaptiveSecondaryText(colorScheme)
                        )
                        .frame(width: 28)

                    // Text
                    VStack(alignment: .leading, spacing: 2) {
                        Text(item.title)
                            .font(.luminousBody)
                            .foregroundStyle(
                                item.isCompleted
                                    ? Color.luminousAdaptiveSecondaryText(colorScheme)
                                    : Color.luminousAdaptiveText(colorScheme)
                            )
                            .strikethrough(item.isCompleted, color: Color.luminousGold.opacity(0.5))

                        if let subtitle = item.subtitle {
                            Text(subtitle)
                                .font(.luminousCaption)
                                .foregroundStyle(Color.luminousAdaptiveSecondaryText(colorScheme))
                        }
                    }

                    Spacer()

                    // Completion time
                    if item.isCompleted, let completedAt = item.completedAt {
                        Text(completedAt, format: .dateTime.hour().minute())
                            .font(.luminousCaption2)
                            .foregroundStyle(Color.luminousGold.opacity(0.6))
                    }
                }
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(item.title), \(item.isCompleted ? "completed" : "not completed")")
        .accessibilityHint("Double tap to toggle")
    }

    // MARK: - Data
    private var displayItems: [ChecklistItem] {
        checklistItems
    }

    private func seedDefaultsIfNeeded() {
        guard !hasSeeded && checklistItems.isEmpty else { return }
        hasSeeded = true
        for item in ChecklistItem.defaultMorningChecklist() {
            modelContext.insert(item)
        }
    }

    private func resetStaleItems() {
        for item in checklistItems where item.needsReset {
            item.isCompleted = false
            item.completedAt = nil
        }
    }
}
