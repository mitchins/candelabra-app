import AppKit

// MARK: - ActionRouter

/// Executes primary and secondary actions. Pure dispatch, no state.
enum ActionRouter {

    static func perform(_ action: PrimaryAction) {
        switch action {
        case .launch(let url):
            NSWorkspace.shared.open(url)

        case .copyToClipboard(let text):
            NSPasteboard.general.clearContents()
            NSPasteboard.general.setString(text, forType: .string)

        case .openURL(let url):
            NSWorkspace.shared.open(url)

        case .showDefinition(let term):
            DictionaryService.openInDictionary(term: term)

        case .revealInFinder(let url):
            NSWorkspace.shared.activateFileViewerSelecting([url])
        }
    }

    static func secondaryActions(for result: SearchResult) -> [SecondaryAction] {
        var actions: [SecondaryAction] = []

        switch result.kind {
        case .app:
            if case .launch(let url) = result.action {
                actions.append(SecondaryAction(
                    label: "Reveal in Finder",
                    icon: "folder",
                    perform: { NSWorkspace.shared.activateFileViewerSelecting([url]) }
                ))
                actions.append(SecondaryAction(
                    label: "Copy Path",
                    icon: "doc.on.doc",
                    perform: {
                        NSPasteboard.general.clearContents()
                        NSPasteboard.general.setString(url.path, forType: .string)
                    }
                ))
            }

        case .command:
            actions.append(SecondaryAction(
                label: "Copy Path",
                icon: "doc.on.doc",
                perform: {
                    NSPasteboard.general.clearContents()
                    NSPasteboard.general.setString(result.subtitle, forType: .string)
                }
            ))

        case .translation:
            actions.append(SecondaryAction(
                label: "Open in Google Translate",
                icon: "globe",
                perform: { GoogleTranslateURL.open(term: result.title) }
            ))

        case .definition:
            if case .showDefinition(let term) = result.action {
                actions.append(SecondaryAction(
                    label: "Open in Dictionary",
                    icon: "book",
                    perform: { DictionaryService.openInDictionary(term: term) }
                ))
            }

        case .document:
            break
        }

        return actions
    }
}
