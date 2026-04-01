import AppKit

// MARK: - GoogleTranslateURL

/// Zero-dependency fallback: just opens Google Translate in the browser.
/// No API key, no network calls from the app itself.
enum GoogleTranslateURL {

    static func makeURL(term: String, from sourceLang: String = "auto", to targetLang: String = "en") -> URL? {
        guard let encoded = term.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed)
        else { return nil }
        return URL(string: "https://translate.google.com/?sl=\(sourceLang)&tl=\(targetLang)&text=\(encoded)&op=translate")
    }

    static func open(term: String, from sourceLang: String = "auto", to targetLang: String = "en") {
        guard let url = makeURL(term: term, from: sourceLang, to: targetLang) else { return }
        NSWorkspace.shared.open(url)
    }
}
