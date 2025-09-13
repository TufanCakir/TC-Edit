import SwiftUI
import PhotosUI

struct ProfileView: View {
    @State private var selectedItem: PhotosPickerItem? = nil
    @AppStorage("profileName") private var storedName: String = ""
    @AppStorage("profileImageData") private var storedImageData: Data = Data()
    
    @State private var profileImage: UIImage? = nil

    var body: some View {
        VStack(spacing: 20) {
            // Profilbild
            if let image = profileImage {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 120, height: 120)
                    .clipShape(Circle())
                    .shadow(radius: 5)
            } else {
                Circle()
                    .fill(Color.gray.opacity(0.3))
                    .frame(width: 120, height: 120)
                    .overlay(
                        Image(systemName: "person.crop.circle.fill")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 60, height: 60)
                            .foregroundColor(.gray)
                    )
            }

            PhotosPicker(selection: $selectedItem, matching: .images) {
                Label("Profilbild ändern", systemImage: "photo.on.rectangle")
            }
            .onChange(of: selectedItem) { oldValue, newValue in
                if let newValue {
                    Task {
                        if let data = try? await newValue.loadTransferable(type: Data.self),
                           let uiImage = UIImage(data: data) {
                            profileImage = uiImage
                            storedImageData = data
                        }
                    }
                }
            }

            // Name eingeben
            TextField("Name eingeben", text: $storedName)
                .textFieldStyle(.roundedBorder)
                .padding(.horizontal)

            if !storedName.isEmpty {
                Text("Hallo, \(storedName) 👋")
                    .font(.title2)
                    .padding(.top, 10)
            }

            Spacer()
        }
        .padding()
        .onAppear {
            if !storedImageData.isEmpty {
                profileImage = UIImage(data: storedImageData)
            }
        }
    }
}

#Preview {
    ProfileView()
}
