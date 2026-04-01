import Testing

@testable import Candelabra

@Suite("FuzzyMatcher")
struct FuzzyMatcherTests {

    @Test("Exact prefix match")
    func exactPrefix() {
        let result = FuzzyMatcher.match(query: "pages", against: "Pages")
        #expect(result != nil)
        #expect(result!.score == 1.0)
    }

    @Test("Abbreviation match: vsc → Visual Studio Code")
    func abbreviation() {
        let result = FuzzyMatcher.match(query: "vsc", against: "Visual Studio Code")
        #expect(result != nil)
        #expect(result!.score > 0.5)
    }

    @Test("Subsequence match")
    func subsequence() {
        let result = FuzzyMatcher.match(query: "vcode", against: "Visual Studio Code")
        #expect(result != nil)
    }

    @Test("Edit distance match: vscofe → vscode (alias)")
    func editDistance() {
        // "vscofe" is a typo of the alias "vscode", not of "Visual Studio Code".
        // In real use, AppSearchStrategy matches against aliases too.
        let result = FuzzyMatcher.match(query: "vscofe", against: "vscode")
        #expect(result != nil)
    }

    @Test("No match for unrelated query")
    func noMatch() {
        let result = FuzzyMatcher.match(query: "zzzzz", against: "Pages")
        #expect(result == nil)
    }
}

@Suite("ContextDetector")
struct ContextDetectorTests {

    @Test("CJK with cue word triggers language mode")
    func cjkWithCue() {
        let result = ContextDetector.detect(query: "氏おわせ meaning")
        #expect(result != nil)
        #expect(result!.intent == .define)
        #expect(result!.term == "氏おわせ")
    }

    @Test("Pure CJK triggers language mode")
    func pureCJK() {
        let result = ContextDetector.detect(query: "大切")
        #expect(result != nil)
    }

    @Test("Explicit def prefix")
    func explicitDefine() {
        let result = ContextDetector.detect(query: "def hello")
        #expect(result != nil)
        #expect(result!.intent == .define)
        #expect(result!.term == "hello")
    }

    @Test("Latin-only stays in launcher mode")
    func latinOnly() {
        let result = ContextDetector.detect(query: "pages")
        #expect(result == nil)
    }

    @Test("Latin + meaning without non-Latin stays launcher")
    func latinMeaning() {
        let result = ContextDetector.detect(query: "pages meaning")
        #expect(result == nil)
    }
}
