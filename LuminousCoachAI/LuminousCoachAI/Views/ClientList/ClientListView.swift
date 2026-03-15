import SwiftUI
import SwiftData

struct ClientListView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.colorScheme) private var colorScheme

    @Query(sort: \Client.updatedAt, order: .reverse)
    private var clients: [Client]

    @State private var searchText = ""
    @State private var showAddClient = false
    @State private var newClientName = ""

    var body: some View {
        NavigationStack {
            ZStack {
                Color.luminousAdaptiveBackground(colorScheme)
                    .ignoresSafeArea()

                if clients.isEmpty {
                    emptyState
                } else {
                    clientList
                }
            }
            .navigationTitle("Clients")
            .searchable(text: $searchText, prompt: "Search clients...")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        showAddClient = true
                    } label: {
                        Image(systemName: "person.badge.plus")
                            .foregroundStyle(Color.luminousGold)
                    }
                }
            }
            .alert("New Client", isPresented: $showAddClient) {
                TextField("Client name", text: $newClientName)
                Button("Add") {
                    if !newClientName.isEmpty {
                        let client = Client(name: newClientName)
                        modelContext.insert(client)
                        newClientName = ""
                    }
                }
                Button("Cancel", role: .cancel) {
                    newClientName = ""
                }
            }
        }
    }

    private var filteredClients: [Client] {
        if searchText.isEmpty { return clients }
        return clients.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
    }

    private var clientList: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                ForEach(filteredClients) { client in
                    NavigationLink {
                        ClientProfileView(client: client)
                    } label: {
                        clientRow(client)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(20)
        }
    }

    private func clientRow(_ client: Client) -> some View {
        LuminousCard {
            HStack(spacing: 16) {
                // Avatar
                Circle()
                    .fill(Color.luminousPurpleGradient)
                    .frame(width: 48, height: 48)
                    .overlay(
                        Text(client.name.prefix(1).uppercased())
                            .font(.system(size: 20, weight: .medium))
                            .foregroundStyle(Color.luminousWarmWhite)
                    )
                    .shadow(color: Color.luminousDeepPurple.opacity(0.2), radius: 4)

                VStack(alignment: .leading, spacing: 4) {
                    Text(client.name)
                        .font(.luminousBody)
                        .foregroundStyle(Color.luminousAdaptiveText(colorScheme))

                    HStack(spacing: 12) {
                        Label("\(client.sessionCount) sessions", systemImage: "text.book.closed")
                            .font(.luminousCaption)
                            .foregroundStyle(Color.luminousAdaptiveSecondaryText(colorScheme))

                        if let latest = client.latestSession {
                            Text(latest.date, format: .dateTime.month(.abbreviated).day())
                                .font(.luminousCaption)
                                .foregroundStyle(Color.luminousGold)
                        }
                    }
                }

                Spacer()

                // Mini assessment indicators
                if !client.currentAssessment.isEmpty {
                    HStack(spacing: 3) {
                        ForEach(client.currentAssessment.prefix(3)) { score in
                            Circle()
                                .fill(score.trend.color.opacity(0.6))
                                .frame(width: 6, height: 6)
                        }
                    }
                }

                Image(systemName: "chevron.right")
                    .font(.luminousCaption)
                    .foregroundStyle(Color.luminousGold.opacity(0.4))
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 20) {
            Image(systemName: "person.2.fill")
                .font(.system(size: 48))
                .foregroundStyle(Color.luminousDeepPurple.opacity(0.5))

            Text("No Clients Yet")
                .font(.luminousTitle2)
                .luminousHeaderStyle()

            Text("Add your first client to begin tracking their journey.")
                .font(.luminousBody)
                .luminousBodyStyle()
                .multilineTextAlignment(.center)

            Button("Add Client") {
                showAddClient = true
            }
            .buttonStyle(.luminousPrimary)
        }
        .padding(40)
    }
}
