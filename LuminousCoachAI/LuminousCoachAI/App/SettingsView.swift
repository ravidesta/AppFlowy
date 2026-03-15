import SwiftUI

struct SettingsView: View {
    @AppStorage("coachName") private var coachName = "Coach"
    @AppStorage("useGaramond") private var useGaramond = true

    var body: some View {
        Form {
            Section("Profile") {
                TextField("Your Name", text: $coachName)
                    .font(.luminousBody)
            }

            Section("Appearance") {
                Toggle("Use Garamond Typography", isOn: $useGaramond)
                    .font(.luminousBody)
                Text("When enabled, headers use Garamond Italic and body text uses Garamond Medium for a refined, editorial feel.")
                    .font(.luminousCaption)
                    .foregroundStyle(.secondary)
            }

            Section("About") {
                LabeledContent("Version", value: "1.0.0")
                LabeledContent("Design Language", value: "Luminous")
            }
        }
        .formStyle(.grouped)
        .frame(minWidth: 400, minHeight: 300)
        .navigationTitle("Settings")
    }
}
