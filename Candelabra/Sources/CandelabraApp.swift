import SwiftUI

// MARK: - CandelabraApp

@main
struct CandelabraApp: App {

    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        // MenuBarExtra for quit/preferences — hideable via user pref (later).
        MenuBarExtra("Candelabra", systemImage: "flame") {
            Button("Preferences…") {
                // TODO: open Preferences window
            }
            .keyboardShortcut(",", modifiers: .command)

            Divider()

            Button("Quit Candelabra") {
                NSApplication.shared.terminate(nil)
            }
            .keyboardShortcut("q", modifiers: .command)
        }

        Settings {
            PreferencesView()
        }
    }
}

// MARK: - AppDelegate

/// Owns the search panel and hotkey registration.
final class AppDelegate: NSObject, NSApplicationDelegate {

    private var searchPanel: SearchPanel!
    private var hotkeyManager: HotkeyManager!
    private var hostingView: NSHostingView<SearchWindowView>!

    // Shared mediator + strategies — assembled once.
    private var mediator: SearchMediator!

    func applicationDidFinishLaunching(_ notification: Notification) {
        // Check Accessibility permission.
        if !AXIsProcessTrusted() {
            promptForAccessibility()
        }

        // Assemble strategies.
        let usageStore = UsageStore()
        let strategies: [SearchStrategy] = [
            AppSearchStrategy(usageStore: usageStore),
            CommandSearchStrategy(usageStore: usageStore),
            LanguageSearchStrategy(),
            // DocumentSearchStrategy() — off by default in v1
        ]
        mediator = SearchMediator(strategies: strategies)

        // Build the search panel.
        let panelWidth: CGFloat = 680
        let panelHeight: CGFloat = 56  // starts as just the input bar
        let rect = NSRect(x: 0, y: 0, width: panelWidth, height: panelHeight)
        searchPanel = SearchPanel(contentRect: rect)

        let viewModel = SearchViewModel(mediator: mediator, panel: searchPanel)
        let rootView = SearchWindowView(viewModel: viewModel)
        hostingView = NSHostingView(rootView: rootView)
        hostingView.frame = rect

        searchPanel.contentView?.addSubview(hostingView)
        hostingView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            hostingView.topAnchor.constraint(equalTo: searchPanel.contentView!.topAnchor),
            hostingView.bottomAnchor.constraint(equalTo: searchPanel.contentView!.bottomAnchor),
            hostingView.leadingAnchor.constraint(equalTo: searchPanel.contentView!.leadingAnchor),
            hostingView.trailingAnchor.constraint(equalTo: searchPanel.contentView!.trailingAnchor),
        ])

        // Global hotkey: Option+Space.
        hotkeyManager = HotkeyManager { [weak self] in
            self?.togglePanel()
        }
        hotkeyManager.start()

        // Dismiss when the panel loses key status (user clicked away to another app).
        // We can't use didResignActiveNotification because the panel is .nonactivatingPanel
        // so Candelabra's NSApplication never becomes active in the first place.
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(panelDidResignKey),
            name: NSWindow.didResignKeyNotification,
            object: searchPanel
        )
    }

    @objc private func panelDidResignKey() {
        searchPanel.dismiss()
    }

    private func togglePanel() {
        if searchPanel.isVisible {
            searchPanel.dismiss()
        } else {
            searchPanel.showCentered()
        }
    }

    private func promptForAccessibility() {
        let options = [kAXTrustedCheckOptionPrompt.takeUnretainedValue(): true] as CFDictionary
        AXIsProcessTrustedWithOptions(options)
    }
}
