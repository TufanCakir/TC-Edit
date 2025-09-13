import SwiftUI

struct SettingsView: View {
    var body: some View {
        NavigationStack {
            Form {
                // MARK: - 👤 Profil
                Section(header: Text("👤 Profil")) {
                    NavigationLink {
                        ProfileView()
                    } label: {
                        Label("Profil bearbeiten", systemImage: "person.crop.circle")
                    }
                }

                // MARK: - ℹ️ App-Info
                Section(header: Text("ℹ️ App-Info")) {
                    Label("Version 1.0.0", systemImage: "info.circle")
                        .foregroundStyle(.secondary)

                    Link(destination: URL(string: "https://deine-webseite.de")!) {
                        Label("Support & Website", systemImage: "link")
                    }
                }
            }
            .navigationTitle("⚙️ Einstellungen")
        }
    }
}

#Preview {
    SettingsView()
}
