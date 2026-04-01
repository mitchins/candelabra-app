import Foundation

// MARK: - SearchableItem

/// An indexed item from the filesystem — app or command.
struct SearchableItem: Identifiable {
    let id: String                    // bundleId for apps, full path for commands
    let name: String                  // "Visual Studio Code"
    let displayName: String           // Usually same as name; could be alias
    let path: String                  // "/Applications/Visual Studio Code.app"
    let kind: SearchableItemKind
    let bundleId: String?             // nil for commands
    var aliases: [String]             // ["vscode", "code"]
}

enum SearchableItemKind {
    case app
    case command
}
