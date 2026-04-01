import Foundation

// MARK: - SearchStrategy

/// A single search domain. Each strategy owns its index (or service) and
/// knows how to turn a query into scored results.
///
/// Strategies are lightweight — they internalise any repository/service they
/// need. The mediator doesn't care how a strategy finds its results.
@MainActor
protocol SearchStrategy {
    /// Human-readable name, used for debugging and section headers.
    var name: String { get }

    /// Whether this strategy should be consulted for the given query.
    /// Lets strategies opt-out cheaply (e.g. document strategy only fires on prefix).
    func accepts(query: String) -> Bool

    /// Produce results for the query. Called only if `accepts` returned true.
    func search(query: String) async -> [SearchResult]
}
