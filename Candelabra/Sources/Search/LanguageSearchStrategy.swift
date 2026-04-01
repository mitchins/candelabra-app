import Foundation

// MARK: - LanguageSearchStrategy

/// Strategy for define/translate. Owns the ContextDetector heuristic and
/// DictionaryService internally. Produces definition + translation results
/// when language-mode is detected.
@MainActor
final class LanguageSearchStrategy: SearchStrategy {
    let name = "Language"

    func accepts(query: String) -> Bool {
        ContextDetector.detect(query: query) != nil
    }

    func search(query: String) async -> [SearchResult] {
        guard let detected = ContextDetector.detect(query: query) else { return [] }

        var results: [SearchResult] = []

        // 1. Dictionary definition (on-device, instant).
        if let definition = DictionaryService.define(term: detected.term) {
            results.append(SearchResult(
                id: "def-\(detected.term)",
                title: definition,
                subtitle: "Definition — \(detected.term)",
                icon: nil,
                kind: .definition,
                score: 0.95,  // Language results rank high when mode is active.
                action: .showDefinition(term: detected.term)
            ))
        }

        // 2. Translation result — opens Google Translate on Enter.
        let langLabel = detected.detectedLanguage?.rawValue.uppercased() ?? "?"
        let term = detected.term
        let sourceLang = detected.detectedLanguage?.rawValue ?? "auto"
        let translationURL = GoogleTranslateURL.makeURL(term: term, from: sourceLang, to: "en")
        results.append(SearchResult(
            id: "tr-\(detected.term)",
            title: detected.term,
            subtitle: "Translate \(langLabel) → EN",
            icon: nil,
            kind: .translation,
            score: results.isEmpty ? 0.95 : 0.90,
            action: translationURL.map { .openURL($0) } ?? .copyToClipboard(term)
        ))

        return results
    }
}
