import Foundation

// MARK: - AliasStore

/// User-defined aliases: "code" → "Visual Studio Code", "ff" → "Firefox".
/// Loaded from ~/Library/Application Support/Candelabra/aliases.json
struct AliasStore {

    private var map: [String: [String]] = [:]  // key = canonical name/bundleId, value = aliases

    init() {
        load()
    }

    func aliases(for key: String) -> [String] {
        map[key] ?? []
    }

    // MARK: - Persistence

    private static var fileURL: URL {
        let dir = FileManager.default.urls(
            for: .applicationSupportDirectory, in: .userDomainMask
        ).first!.appendingPathComponent("Candelabra", isDirectory: true)
        return dir.appendingPathComponent("aliases.json")
    }

    private mutating func load() {
        guard let data = try? Data(contentsOf: Self.fileURL),
              let decoded = try? JSONDecoder().decode([String: [String]].self, from: data)
        else {
            // Ship sensible defaults.
            map = Self.defaults
            return
        }
        map = decoded
    }

    func save() {
        let dir = Self.fileURL.deletingLastPathComponent()
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        if let data = try? JSONEncoder().encode(map) {
            try? data.write(to: Self.fileURL, options: .atomic)
        }
    }

    // MARK: - Defaults

    private static let defaults: [String: [String]] = [
        "com.microsoft.VSCode": ["vscode", "code", "vs"],
        "com.google.Chrome": ["chrome"],
        "org.mozilla.firefox": ["ff", "firefox"],
        "com.apple.Safari": ["safari"],
        "com.hnc.Discord": ["discord"],
        "com.spotify.client": ["spotify"],
    ]
}
