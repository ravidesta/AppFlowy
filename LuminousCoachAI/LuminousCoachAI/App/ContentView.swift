import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @State private var selectedTab: NavigationTab = .dashboard
    @State private var showNewSession = false

    enum NavigationTab: String, CaseIterable {
        case dashboard = "Dashboard"
        case clients = "Clients"
        case checklist = "Morning Ritual"

        var icon: String {
            switch self {
            case .dashboard: return "sun.max.fill"
            case .clients: return "person.2.fill"
            case .checklist: return "checklist"
            }
        }
    }

    var body: some View {
        Group {
            #if os(macOS)
            macOSLayout
            #else
            if horizontalSizeClass == .regular {
                iPadLayout
            } else {
                iPhoneLayout
            }
            #endif
        }
    }

    // MARK: - macOS Sidebar Layout
    #if os(macOS)
    private var macOSLayout: some View {
        NavigationSplitView {
            List(NavigationTab.allCases, id: \.self, selection: $selectedTab) { tab in
                Label(tab.rawValue, systemImage: tab.icon)
                    .font(.luminousBody)
                    .foregroundStyle(selectedTab == tab ? Color.luminousGold : .primary)
            }
            .navigationTitle("Luminous Coach")
            .listStyle(.sidebar)
            .frame(minWidth: 200)
            .scrollContentBackground(.hidden)
            .background(.ultraThinMaterial)
        } detail: {
            mainContent
        }
        .sheet(isPresented: $showNewSession) {
            SessionInputView()
        }
    }
    #endif

    // MARK: - iPad Layout
    private var iPadLayout: some View {
        NavigationSplitView {
            List(NavigationTab.allCases, id: \.self, selection: $selectedTab) { tab in
                Label(tab.rawValue, systemImage: tab.icon)
                    .font(.luminousBody)
            }
            .navigationTitle("Luminous Coach")
            .listStyle(.sidebar)
        } detail: {
            mainContent
        }
        .sheet(isPresented: $showNewSession) {
            SessionInputView()
        }
    }

    // MARK: - iPhone Tab Layout
    private var iPhoneLayout: some View {
        TabView(selection: $selectedTab) {
            DashboardView(showNewSession: $showNewSession)
                .tabItem {
                    Label(NavigationTab.dashboard.rawValue, systemImage: NavigationTab.dashboard.icon)
                }
                .tag(NavigationTab.dashboard)

            ClientListView()
                .tabItem {
                    Label(NavigationTab.clients.rawValue, systemImage: NavigationTab.clients.icon)
                }
                .tag(NavigationTab.clients)

            MorningChecklistView()
                .tabItem {
                    Label(NavigationTab.checklist.rawValue, systemImage: NavigationTab.checklist.icon)
                }
                .tag(NavigationTab.checklist)
        }
        .tint(.luminousGold)
        .sheet(isPresented: $showNewSession) {
            SessionInputView()
        }
    }

    // MARK: - Main Content Router
    @ViewBuilder
    private var mainContent: some View {
        switch selectedTab {
        case .dashboard:
            DashboardView(showNewSession: $showNewSession)
        case .clients:
            ClientListView()
        case .checklist:
            MorningChecklistView()
        }
    }
}
