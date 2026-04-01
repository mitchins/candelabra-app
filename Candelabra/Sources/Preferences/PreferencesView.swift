import SwiftUI

// MARK: - PreferencesView

struct PreferencesView: View {
    var body: some View {
        TabView {
            GeneralTab()
                .tabItem { Label("General", systemImage: "gear") }

            IndexingTab()
                .tabItem { Label("Indexing", systemImage: "folder") }

            LanguageTab()
                .tabItem { Label("Language", systemImage: "globe") }
        }
        .frame(width: 480, height: 320)
    }
}

// MARK: - Tabs (stubs)

private struct GeneralTab: View {
    var body: some View {
        Form {
            Section("Hotkey") {
                Text("Option + Space")
                    .foregroundStyle(.secondary)
                // TODO: configurable hotkey binding
            }

            Section("Startup") {
                Toggle("Launch at login", isOn: .constant(false))
                Toggle("Show menu bar icon", isOn: .constant(true))
            }
        }
        .formStyle(.grouped)
    }
}

private struct IndexingTab: View {
    var body: some View {
        Form {
            Section("Application Directories") {
                Text("/Applications, /System/Applications, ~/Applications")
                    .foregroundStyle(.secondary)
                // TODO: editable list of scan paths
            }

            Section("Aliases") {
                Text("code → Visual Studio Code, ff → Firefox")
                    .foregroundStyle(.secondary)
                // TODO: alias editor
            }
        }
        .formStyle(.grouped)
    }
}

private struct LanguageTab: View {
    var body: some View {
        Form {
            Section("Translation") {
                Toggle("Apple Translation (on-device)", isOn: .constant(true))
                Toggle("Google Translate (browser fallback)", isOn: .constant(true))
            }

            Section("Preferred Languages") {
                Text("Auto-detect → English")
                    .foregroundStyle(.secondary)
                // TODO: language pair editor
            }
        }
        .formStyle(.grouped)
    }
}
