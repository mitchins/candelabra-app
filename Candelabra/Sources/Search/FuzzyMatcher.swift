import Foundation
import FuzzyMatch

// MARK: - FuzzyMatcher

/// Production-tested fuzzy matching using FuzzyMatch (ordo-one).
/// Damerau-Levenshtein edit distance with intelligent scoring for:
/// exact prefix, word-initial abbreviations, subsequences, and typo tolerance (≤2 edits).
enum FuzzyMatcher {

    struct Match {
        let score: Double   // 0.0 … 1.0
        let ranges: [Range<String.Index>]  // highlighted spans in the target
    }

    private static let impl = FuzzyMatch.FuzzyMatcher()

    /// Returns nil if no match.
    static func match(query: String, against target: String) -> Match? {
        let q = query.lowercased()
        let t = target.lowercased()

        // Use FuzzyMatch's production-tested Damerau-Levenshtein algorithm
        guard let scoredMatch = impl.score(t, against: q) else { return nil }

        // Get highlight ranges (matched character positions)
        let ranges = impl.highlight(t, against: q) ?? []

        return Match(score: scoredMatch.score, ranges: ranges)
    }
}
