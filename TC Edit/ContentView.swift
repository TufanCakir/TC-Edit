import SwiftUI

struct ContentView: View {
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView(selectedTab: $selectedTab)
                .tabItem { Label("Home", systemImage: "house.fill") }
                .tag(0)

            CameraView()
                .tabItem { Label("Kamera", systemImage: "camera") }
                .tag(1)

            EditView()
                .tabItem { Label("Edit", systemImage: "pencil.and.outline") }
                .tag(2)

            ProfileView()
                .tabItem { Label("Profil", systemImage: "person.crop.circle") }
                .tag(3)

            SettingsView()
                .tabItem { Label("Settings", systemImage: "gear") }
                .tag(5)
        }
    }
}

// MARK: - HomeView mit Buttons
struct HomeView: View {
    @Binding var selectedTab: Int

    var body: some View {
        ScrollView {
            VStack(spacing: 30) {
                HomeButton(title: "📷 Kamera", targetTab: 1, selectedTab: $selectedTab)
                HomeButton(title: "✏️ Bild bearbeiten", targetTab: 2, selectedTab: $selectedTab)
                HomeButton(title: "👤 Mein Profil", targetTab: 3, selectedTab: $selectedTab)
                HomeButton(title: "🎨 Eigene Filter erstellen", targetTab: 4, selectedTab: $selectedTab)
                HomeButton(title: "⚙️ Einstellungen", targetTab: 5, selectedTab: $selectedTab)
            }
            .padding()
        }
    }
}

// MARK: - HomeButton
struct HomeButton: View {
    let title: String
    let targetTab: Int
    @Binding var selectedTab: Int

    var body: some View {
        Button {
            selectedTab = targetTab
        } label: {
            Text(title)
                .font(.headline)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.blue)
                .cornerRadius(16)
                .shadow(radius: 4)
        }
        .padding(.horizontal)
    }
}

#Preview {
    ContentView()
}
