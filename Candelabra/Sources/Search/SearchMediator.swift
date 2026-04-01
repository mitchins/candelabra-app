import Foundation
import Combine

// MARK: - SearchMediator

/// Coordinates all search strategies and merges their results.
///
/// The ViewModel talks only to this. It holds the ordered list of strategies,
/// fans the query out to those that accept it, merges results by score, and
/// publishes the final list.
@MainActor
final class SearchMediator: ObservableObject {

    @Published private(set) var results: [SearchResult] = []
    @Published private(set) var isSearching = false

    private let strategies: [SearchStrategy]
    private var searchTask: Task<Void, Never>?

    init(strategies: [SearchStrategy]) {
        self.strategies = strategies
    }

    /// Called on every keystroke (debounced by the ViewModel).
    func search(query: String) {
        searchTask?.cancel()

        let trimmed = query.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else {
            results = []
            isSearching = false
            return
        }

        isSearching = true

        searchTask = Task {
            // Fan out to all accepting strategies concurrently.
            let accepting = strategies.filter { $0.accepts(query: trimmed) }

            let collected = await withTaskGroup(of: [SearchResult].self) { group in
                for strategy in accepting {
                    group.addTask { await strategy.search(query: trimmed) }
                }
                var all: [SearchResult] = []
                for await batch in group {
                    all.append(contentsOf: batch)
                }
                return all
            }

            guard !Task.isCancelled else { return }

            // Merge: sort by score descending, cap at 8 visible results.
            results = collected
                .sorted { $0.score > $1.score }
                .prefix(8)
                .map { $0 }

            isSearching = false
        }
    }

    func cancel() {
        searchTask?.cancel()
        results = []
        isSearching = false
    }
}
