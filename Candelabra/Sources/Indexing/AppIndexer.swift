import AppKit

// MARK: - AppIndexer

/// Scans app directories for .app bundles. Owns its FSEvents watcher.
/// This is the internal repository for AppSearchStrategy — not exposed elsewhere.
final class AppIndexer: @unchecked Sendable {

    private(set) var items: [SearchableItem] = []
    private var fsEventStream: FSEventStreamRef?
    private let aliases: AliasStore

    /// Directories to scan + max depth.
    private let scanTargets: [(path: String, depth: Int)] = [
        ("/Applications", 2),
        ("/System/Applications", 2),
        (NSHomeDirectory() + "/Applications", 1),
        ("/opt/homebrew/Caskroom", 2),
    ]

    init(aliases: AliasStore = AliasStore()) {
        self.aliases = aliases
    }

    // MARK: - Full scan

    func rebuild() {
        var found: [SearchableItem] = []
        for target in scanTargets {
            found.append(contentsOf: scan(directory: target.path, maxDepth: target.depth))
        }
        // Deduplicate by bundle ID — same app can appear at multiple paths
        // (e.g. /Applications and ~/Applications). First scan target wins.
        var seen = Set<String>()
        items = found.filter { seen.insert($0.id).inserted }
    }

    private func scan(directory: String, maxDepth: Int, currentDepth: Int = 0) -> [SearchableItem] {
        guard currentDepth <= maxDepth else { return [] }
        let fm = FileManager.default
        guard let contents = try? fm.contentsOfDirectory(atPath: directory) else { return [] }

        var results: [SearchableItem] = []

        for name in contents {
            let fullPath = (directory as NSString).appendingPathComponent(name)
            if name.hasSuffix(".app") {
                if let item = makeItem(appPath: fullPath) {
                    results.append(item)
                }
            } else if currentDepth < maxDepth {
                var isDir: ObjCBool = false
                if fm.fileExists(atPath: fullPath, isDirectory: &isDir), isDir.boolValue {
                    results.append(contentsOf: scan(directory: fullPath, maxDepth: maxDepth, currentDepth: currentDepth + 1))
                }
            }
        }
        return results
    }

    private func makeItem(appPath: String) -> SearchableItem? {
        let plistPath = (appPath as NSString).appendingPathComponent("Contents/Info.plist")
        let plist = NSDictionary(contentsOfFile: plistPath) as? [String: Any]

        let displayName = plist?["CFBundleDisplayName"] as? String
            ?? plist?["CFBundleName"] as? String
            ?? ((appPath as NSString).lastPathComponent as NSString).deletingPathExtension

        let bundleId = plist?["CFBundleIdentifier"] as? String

        let itemAliases = aliases.aliases(for: bundleId ?? displayName)

        return SearchableItem(
            id: bundleId ?? appPath,
            name: displayName,
            displayName: displayName,
            path: appPath,
            kind: .app,
            bundleId: bundleId,
            aliases: itemAliases
        )
    }

    // MARK: - FSEvents

    func startWatching() {
        let paths = scanTargets.map(\.path) as CFArray

        var context = FSEventStreamContext()
        context.info = Unmanaged.passUnretained(self).toOpaque()

        guard let stream = FSEventStreamCreate(
            nil,
            { _, info, _, _, _, _ in
                guard let info else { return }
                let indexer = Unmanaged<AppIndexer>.fromOpaque(info).takeUnretainedValue()
                indexer.rebuild()
            },
            &context,
            paths,
            FSEventStreamEventId(kFSEventStreamEventIdSinceNow),
            2.0,   // 2s latency — coalesces rapid changes
            UInt32(kFSEventStreamCreateFlagUseCFTypes | kFSEventStreamCreateFlagFileEvents)
        ) else { return }

        fsEventStream = stream
        FSEventStreamSetDispatchQueue(stream, DispatchQueue.main)
        FSEventStreamStart(stream)
    }

    func stopWatching() {
        guard let stream = fsEventStream else { return }
        FSEventStreamStop(stream)
        FSEventStreamInvalidate(stream)
        FSEventStreamRelease(stream)
        fsEventStream = nil
    }
}
