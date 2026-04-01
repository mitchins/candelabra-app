import SwiftUI
import Combine

// MARK: - SearchViewModel

/// The single ViewModel for the search window.
/// View ↔ ViewModel ↔ SearchMediator — that's the whole chain.
@MainActor
final class SearchViewModel: ObservableObject {

    @Published var query: String = "" {
        didSet { debouncedSearch() }
    }
    @Published private(set) var results: [SearchResult] = []
    @Published var selectedIndex: Int = 0
    @Published private(set) var isSearching = false

    private let mediator: SearchMediator
    private weak var panel: SearchPanel?
    private var debounceTask: Task<Void, Never>?

    init(mediator: SearchMediator, panel: SearchPanel) {
        self.mediator = mediator
        self.panel = panel
    }

    // MARK: - Search

    private func debouncedSearch() {
        debounceTask?.cancel()
        debounceTask = Task {
            try? await Task.sleep(for: .milliseconds(30))  // 30ms debounce
            guard !Task.isCancelled else { return }
            mediator.search(query: query)
        }
    }

    /// Call from the view to observe mediator changes.
    func bind() {
        // Forward mediator's published results.
        mediator.$results.assign(to: &$results)
        mediator.$isSearching.assign(to: &$isSearching)
    }

    // MARK: - Navigation

    func moveUp() {
        guard !results.isEmpty else { return }
        selectedIndex = max(0, selectedIndex - 1)
    }

    func moveDown() {
        guard !results.isEmpty else { return }
        selectedIndex = min(results.count - 1, selectedIndex + 1)
    }

    func confirm() {
        guard results.indices.contains(selectedIndex) else { return }
        let result = results[selectedIndex]
        ActionRouter.perform(result.action)
        dismiss()
    }

    func dismiss() {
        query = ""
        results = []
        selectedIndex = 0
        mediator.cancel()
        panel?.dismiss()
    }
}
