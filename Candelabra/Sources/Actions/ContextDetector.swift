import Foundation
import NaturalLanguage

// MARK: - ContextDetector

/// Cheap heuristic to detect language-mode queries. No ML, just Unicode + cue words.
enum ContextDetector {

    struct LanguageQuery {
        let term: String           // The non-Latin content to look up
        let intent: Intent
        let detectedLanguage: NLLanguage?
    }

    enum Intent {
        case define
        case translate
    }

    /// Cue words that signal the user wants meaning/translation.
    private static let cueWords: Set<String> = [
        "meaning", "means", "define", "translate", "translation", "what", "is"
    ]

    /// Explicit prefixes that force language mode regardless of script.
    private static let explicitPrefixes = ["def ", "tr "]

    // MARK: - Detection

    static func detect(query: String) -> LanguageQuery? {
        let trimmed = query.trimmingCharacters(in: .whitespaces)

        // 1. Explicit prefix: "def hello" or "tr bonjour"
        for prefix in explicitPrefixes {
            if trimmed.lowercased().hasPrefix(prefix) {
                let term = String(trimmed.dropFirst(prefix.count))
                    .trimmingCharacters(in: .whitespaces)
                guard !term.isEmpty else { return nil }
                let intent: Intent = prefix.hasPrefix("def") ? .define : .translate
                return LanguageQuery(
                    term: term,
                    intent: intent,
                    detectedLanguage: detectLanguage(term)
                )
            }
        }

        // 2. Non-Latin codepoints present?
        let hasNonLatin = trimmed.unicodeScalars.contains { scalar in
            // CJK Unified, Hangul, Hiragana, Katakana, Arabic, Cyrillic, Thai, etc.
            let v = scalar.value
            return (v >= 0x0400 && v <= 0x04FF)    // Cyrillic
                || (v >= 0x0600 && v <= 0x06FF)    // Arabic
                || (v >= 0x0E00 && v <= 0x0E7F)    // Thai
                || (v >= 0x3000 && v <= 0x9FFF)    // CJK + Hiragana + Katakana
                || (v >= 0xAC00 && v <= 0xD7AF)    // Hangul Syllables
                || (v >= 0xF900 && v <= 0xFAFF)    // CJK Compatibility
        }

        guard hasNonLatin else { return nil }

        // 3. Split into non-Latin term and Latin tokens.
        let words = trimmed.split(separator: " ").map(String.init)
        let latinWords = words.filter { $0.allSatisfy { $0.isASCII } }
        let nonLatinPart = words.filter { !$0.allSatisfy { $0.isASCII } }.joined(separator: " ")

        // 4. Check for cue words.
        let hasCue = !latinWords.filter { cueWords.contains($0.lowercased()) }.isEmpty
        let intent: Intent = hasCue ? .define : .translate

        return LanguageQuery(
            term: nonLatinPart.isEmpty ? trimmed : nonLatinPart,
            intent: intent,
            detectedLanguage: detectLanguage(nonLatinPart.isEmpty ? trimmed : nonLatinPart)
        )
    }

    private static func detectLanguage(_ text: String) -> NLLanguage? {
        let recognizer = NLLanguageRecognizer()
        recognizer.processString(text)
        return recognizer.dominantLanguage
    }
}
