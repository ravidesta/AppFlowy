import SwiftUI
import SwiftData

@main
struct LuminousCoachAIApp: App {
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            Client.self,
            CoachingSession.self,
            AssessmentScore.self,
            ChecklistItem.self,
        ])
        let modelConfiguration = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: false,
            cloudKitDatabase: .automatic
        )
        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .preferredColorScheme(nil) // Respect system setting
        }
        .modelContainer(sharedModelContainer)
        #if os(macOS)
        .windowStyle(.titleBar)
        .defaultSize(width: 1200, height: 800)
        #endif

        #if os(macOS)
        Settings {
            SettingsView()
        }
        #endif
    }
}
