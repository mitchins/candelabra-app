import AppKit
import Foundation

// MARK: - DocumentSearchStrategy

/// Optional Spotlight-backed document search. Off by default.
/// Only activates on explicit prefix ("find " or "doc ").
@MainActor
final class DocumentSearchStrategy: SearchStrategy {
    let name = "Documents (Spotlight)"

    private let prefixes = ["find ", "doc "]

    func accepts(query: String) -> Bool {
        let lower = query.lowercased()
        return prefixes.contains { lower.hasPrefix($0) }
    }

    func search(query: String) async -> [SearchResult] {
        let lower = query.lowercased()
        guard let prefix = prefixes.first(where: { lower.hasPrefix($0) }) else { return [] }
        let searchTerm = String(query.dropFirst(prefix.count)).trimmingCharacters(in: .whitespaces)
        guard !searchTerm.isEmpty else { return [] }

        // NSMetadataQuery must run on a RunLoop thread — bridge via continuation.
        return await withCheckedContinuation { continuation in
            let metadataQuery = NSMetadataQuery()
            metadataQuery.predicate = NSPredicate(
                format: "kMDItemDisplayName CONTAINS[cd] %@", searchTerm
            )
            metadataQuery.searchScopes = [
                NSMetadataQueryUserHomeScope
            ]

            var observer: NSObjectProtocol?
            observer = NotificationCenter.default.addObserver(
                forName: .NSMetadataQueryDidFinishGathering,
                object: metadataQuery,
                queue: .main
            ) { _ in
                metadataQuery.stop()
                if let obs = observer { NotificationCenter.default.removeObserver(obs) }

                let items = (0..<min(metadataQuery.resultCount, 8)).compactMap { i -> SearchResult? in
                    guard let item = metadataQuery.result(at: i) as? NSMetadataItem,
                          let name = item.value(forAttribute: kMDItemDisplayName as String) as? String,
                          let path = item.value(forAttribute: kMDItemPath as String) as? String
                    else { return nil }

                    return SearchResult(
                        id: path,
                        title: name,
                        subtitle: "📄 Spotlight — " + (path as NSString).abbreviatingWithTildeInPath,
                        icon: NSWorkspace.shared.icon(forFile: path),
                        kind: .document,
                        score: 0.5,   // Documents always rank below apps/commands.
                        action: .launch(URL(fileURLWithPath: path))
                    )
                }
                continuation.resume(returning: items)
            }

            metadataQuery.start()
        }
    }
}
