import AppKit

// MARK: - AppSearchStrategy

/// Strategy for app launching. Owns its AppIndexer internally.
@MainActor
final class AppSearchStrategy: SearchStrategy {
    let name = "Apps"

    private let indexer = AppIndexer()
    private let usageStore: UsageStore

    init(usageStore: UsageStore) {
        self.usageStore = usageStore
        indexer.rebuild()
        indexer.startWatching()
    }

    func accepts(query: String) -> Bool { true }

    func search(query: String) async -> [SearchResult] {
        let runningBundleIds = Set(
            NSWorkspace.shared.runningApplications.compactMap(\.bundleIdentifier)
        )

        return indexer.items.compactMap { item in
            // Match against name and all aliases.
            let targets = [item.displayName] + item.aliases
            let bestMatch = targets
                .compactMap { FuzzyMatcher.match(query: query, against: $0) }
                .max(by: { $0.score < $1.score })

            guard let match = bestMatch else { return nil }

            let kindWeight = 1.0
            let recency = usageStore.recencyBoost(for: item.id)
            let frequency = usageStore.frequencyBoost(for: item.id)
            let openBoost = runningBundleIds.contains(item.bundleId ?? "") ? 1.15 : 1.0

            let score = match.score * kindWeight * recency * frequency * openBoost
            let icon = NSWorkspace.shared.icon(forFile: item.path)

            return SearchResult(
                id: item.id,
                title: item.displayName,
                subtitle: item.path.abbreviatingWithTildeInPath,
                icon: icon,
                kind: .app,
                score: score,
                action: .launch(URL(fileURLWithPath: item.path))
            )
        }
    }
}

// MARK: - String helper

private extension String {
    var abbreviatingWithTildeInPath: String {
        (self as NSString).abbreviatingWithTildeInPath
    }
}
