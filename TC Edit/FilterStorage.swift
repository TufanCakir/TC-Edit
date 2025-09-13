import Foundation

struct FilterStorage {
    static let fileName = "filters.json"

    /// Zielpfad im Documents-Ordner
    static var documentsURL: URL {
        let doc = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        return doc.appendingPathComponent(fileName)
    }

    /// Kopiert filters.json beim ersten Start ins Documents-Verzeichnis
    static func ensureFileExists() {
        if !FileManager.default.fileExists(atPath: documentsURL.path) {
            if let bundleURL = Bundle.main.url(forResource: "filters", withExtension: "json") {
                do {
                    try FileManager.default.copyItem(at: bundleURL, to: documentsURL)
                    print("📁 filters.json wurde nach Documents kopiert")
                } catch {
                    print("⚠️ Fehler beim Kopieren: \(error)")
                }
            } else {
                print("❌ filters.json im Bundle nicht gefunden!")
            }
        }
    }

    /// Lädt Filterdaten
    static func load() -> Data? {
        try? Data(contentsOf: documentsURL)
    }

    /// Speichert Filterdaten
    static func save(_ data: Data) throws {
        try data.write(to: documentsURL, options: .atomic)
    }
}
