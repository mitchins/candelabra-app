import Foundation

// MARK: - CommandIndexer

/// Scans $PATH for executables. Periodic rescan, no FSEvents.
final class CommandIndexer: @unchecked Sendable {

    private(set) var items: [SearchableItem] = []
    private var timer: Timer?

    /// Commands to exclude from results (internal shell builtins, noise).
    private let exclusions: Set<String> = [
        "[", "[[", "test", "true", "false", ":", ".", "echo", "printf",
        "cd", "pwd", "alias", "unalias", "bg", "fg", "jobs", "wait",
    ]

    // MARK: - Scan

    func rebuild() {
        guard let pathEnv = ProcessInfo.processInfo.environment["PATH"] else { return }
        let dirs = pathEnv.split(separator: ":").map(String.init)

        var seen = Set<String>()
        var found: [SearchableItem] = []

        for dir in dirs {
            guard let contents = try? FileManager.default.contentsOfDirectory(atPath: dir) else { continue }
            for name in contents where !exclusions.contains(name) && !seen.contains(name) {
                let fullPath = (dir as NSString).appendingPathComponent(name)
                guard FileManager.default.isExecutableFile(atPath: fullPath) else { continue }
                seen.insert(name)
                found.append(SearchableItem(
                    id: fullPath,
                    name: name,
                    displayName: name,
                    path: fullPath,
                    kind: .command,
                    bundleId: nil,
                    aliases: []
                ))
            }
        }
        items = found
    }

    // MARK: - Periodic refresh

    func startPeriodicRefresh(interval: TimeInterval = 300) {   // 5 min
        rebuild()
        timer = Timer.scheduledTimer(withTimeInterval: interval, repeats: true) { [weak self] _ in
            self?.rebuild()
        }
    }

    func stopPeriodicRefresh() {
        timer?.invalidate()
        timer = nil
    }
}
