import SwiftUI
import PhotosUI
import CoreImage
import CoreImage.CIFilterBuiltins

// MARK: - Filter-Modell
struct Filter: Codable, Identifiable {
    var id = UUID()
    let name: String
    let intensity: Double
    let colorOverlay: String

    private enum CodingKeys: String, CodingKey {
        case name, intensity, colorOverlay
    }
}

struct EditView: View {
    @State private var selectedItem: PhotosPickerItem?
    @State private var originalImage: UIImage?
    @State private var displayedImage: UIImage?
    @State private var filters: [Filter] = []
    @State private var previews: [(filter: Filter, image: UIImage)] = []
    @State private var errorMessage: String?
    @State private var saveMessage: String?

    private let context = CIContext()

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                Text("✏️ Bild bearbeiten")
                    .font(.largeTitle)
                    .padding(.top)

                if let errorMessage {
                    Text(errorMessage)
                        .foregroundColor(.red)
                        .multilineTextAlignment(.center)
                }

                if let image = displayedImage {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFit()
                        .frame(maxHeight: 300)
                        .cornerRadius(12)
                        .shadow(radius: 5)
                } else {
                    Text("Kein Bild ausgewählt")
                        .foregroundColor(.secondary)
                }

                // Galerie öffnen
                PhotosPicker(selection: $selectedItem, matching: .images) {
                    Label("📸 Foto auswählen", systemImage: "photo.on.rectangle")
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(12)
                }
                .onChange(of: selectedItem) {
                    if let newItem = selectedItem {
                        loadSelectedPhoto(newItem)
                    }
                }

                if !previews.isEmpty {
                    Divider().padding(.vertical, 10)
                    Text("🎨 Filter")
                        .font(.headline)

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 16) {
                            ForEach(previews, id: \.filter.id) { item in
                                VStack {
                                    Image(uiImage: item.image)
                                        .resizable()
                                        .scaledToFill()
                                        .frame(width: 80, height: 80)
                                        .clipped()
                                        .cornerRadius(8)
                                        .onTapGesture {
                                            displayedImage = item.image
                                        }
                                    Text(item.filter.name)
                                        .font(.caption)
                                }
                            }
                        }
                        .padding(.horizontal)
                    }

                    Button("🔄 Original wiederherstellen") {
                        displayedImage = originalImage
                    }
                    .padding(.top, 8)
                }

                // 💾 Speichern-Button
                if displayedImage != nil {
                    Button {
                        saveImageToPhotos()
                    } label: {
                        Label("💾 In Fotos speichern", systemImage: "square.and.arrow.down")
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(Color.green)
                            .foregroundColor(.white)
                            .cornerRadius(12)
                    }
                    .padding(.top, 20)

                    if let saveMessage {
                        Text(saveMessage)
                            .foregroundColor(.secondary)
                            .padding(.top, 4)
                    }
                }
            }
            .padding()
        }
        .onAppear {
            loadFilters()
        }
    }

    // MARK: - Bild laden
    private func loadSelectedPhoto(_ item: PhotosPickerItem) {
        Task {
            if let data = try? await item.loadTransferable(type: Data.self),
               let uiImage = UIImage(data: data) {
                originalImage = uiImage
                displayedImage = uiImage
                generatePreviews(for: uiImage)
            }
        }
    }

    // MARK: - Filter laden
    private func loadFilters() {
        guard let url = Bundle.main.url(forResource: "filters", withExtension: "json") else {
            errorMessage = "❌ filters.json nicht gefunden!"
            return
        }

        do {
            let data = try Data(contentsOf: url)
            filters = try JSONDecoder().decode([Filter].self, from: data)
        } catch {
            errorMessage = "⚠️ Fehler beim Laden der Filter: \(error.localizedDescription)"
        }
    }

    // MARK: - Previews erzeugen
    private func generatePreviews(for image: UIImage) {
        previews = filters.compactMap { filter in
            if let preview = applyFilter(filter, to: image) {
                return (filter, preview)
            }
            return nil
        }
    }

    // MARK: - Filter anwenden
    private func applyFilter(_ filter: Filter, to image: UIImage) -> UIImage? {
        guard let ciImage = CIImage(image: image) else { return nil }

        let ciColor = CIColor(color: UIColor(hex: filter.colorOverlay))
        let colorFilter = CIFilter.colorMonochrome()
        colorFilter.inputImage = ciImage
        colorFilter.color = ciColor
        colorFilter.intensity = Float(filter.intensity)

        guard let output = colorFilter.outputImage,
              let cgimg = context.createCGImage(output, from: output.extent)
        else { return nil }

        return UIImage(cgImage: cgimg)
    }

    // MARK: - Bild speichern
    private func saveImageToPhotos() {
        guard let image = displayedImage else { return }
        UIImageWriteToSavedPhotosAlbum(image, nil, nil, nil)
        saveMessage = "✅ Bild wurde in Fotos gespeichert!"
    }
}

// MARK: - UIColor+Hex Helper
extension UIColor {
    convenience init(hex: String) {
        var clean = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        if clean.hasPrefix("#") { clean.removeFirst() }
        var rgb: UInt64 = 0
        Scanner(string: clean).scanHexInt64(&rgb)
        self.init(
            red: CGFloat((rgb >> 16) & 0xFF) / 255.0,
            green: CGFloat((rgb >> 8) & 0xFF) / 255.0,
            blue: CGFloat(rgb & 0xFF) / 255.0,
            alpha: 1.0
        )
    }
}

#Preview {
    EditView()
}
