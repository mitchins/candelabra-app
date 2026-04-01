import AppKit

// MARK: - CommandSearchStrategy

/// Strategy for $PATH executables. Owns its CommandIndexer internally.
@MainActor
final class CommandSearchStrategy: SearchStrategy {
    let name = "Commands"

    private let indexer = CommandIndexer()
    private let usageStore: UsageStore

    init(usageStore: UsageStore) {
        self.usageStore = usageStore
        indexer.startPeriodicRefresh()
    }

    func accepts(query: String) -> Bool { true }

    func search(query: String) async -> [SearchResult] {
        indexer.items.compactMap { item in
            guard let match = FuzzyMatcher.match(query: query, against: item.name) else {
                return nil
            }

            let kindWeight = 0.7
            let recency = usageStore.recencyBoost(for: item.id)
            let frequency = usageStore.frequencyBoost(for: item.id)
            let score = match.score * kindWeight * recency * frequency

            return SearchResult(
                id: item.id,
                title: item.name,
                subtitle: item.path.abbreviatingWithTildeInPath,
                icon: nil,
                kind: .command,
                score: score,
                action: .copyToClipboard(item.name)
            )
        }
    }
}

private extension String {
    var abbreviatingWithTildeInPath: String {
        (self as NSString).abbreviatingWithTildeInPath
    }
}
