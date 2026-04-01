import AppKit
import Foundation

// MARK: - DictionaryService

/// Wraps macOS built-in dictionary (DCSCopyTextDefinition).
/// No Spotlight, no network — purely on-device.
enum DictionaryService {

    /// Returns a short inline definition, or nil if not found.
    static func define(term: String) -> String? {
        let cfTerm = term as CFString
        let range = CFRangeMake(0, CFStringGetLength(cfTerm))
        guard let definition = DCSCopyTextDefinition(nil, cfTerm, range)?.takeRetainedValue() else {
            return nil
        }
        // Trim to a reasonable preview length.
        let full = definition as String
        if full.count > 300 {
            return String(full.prefix(300)) + "…"
        }
        return full
    }

    /// Opens Dictionary.app for the given term.
    static func openInDictionary(term: String) {
        guard let encoded = term.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
              let url = URL(string: "dict://\(encoded)")
        else { return }
        NSWorkspace.shared.open(url)
    }
}
