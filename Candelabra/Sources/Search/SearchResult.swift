import AppKit

// MARK: - SearchResult

/// A single item that can appear in the results list.
/// Every strategy produces these; the mediator merges and ranks them.
struct SearchResult: Identifiable {
    let id: String
    let title: String
    let subtitle: String
    let icon: NSImage?
    let kind: Kind
    let score: Double
    let action: PrimaryAction

    enum Kind: Comparable {
        case app
        case command
        case definition
        case translation
        case document
    }
}

// MARK: - PrimaryAction

/// What happens when the user presses Enter on a result.
enum PrimaryAction {
    case launch(URL)
    case copyToClipboard(String)
    case openURL(URL)
    case showDefinition(term: String)
    case revealInFinder(URL)
}

// MARK: - SecondaryAction

/// Actions available via Tab on a selected result.
struct SecondaryAction: Identifiable {
    let id = UUID()
    let label: String
    let icon: String          // SF Symbol name
    let perform: () -> Void
}
