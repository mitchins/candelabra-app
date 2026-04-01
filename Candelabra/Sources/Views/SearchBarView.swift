import SwiftUI

// MARK: - SearchBarView

/// The zen input field. No magnifying glass. No borders. Just a cursor.
/// SF Pro Display 28pt, generous padding, faint placeholder.
struct SearchBarView: View {
    @Binding var query: String
    var onEscape: () -> Void
    var onSubmit: () -> Void
    var onMoveUp: () -> Void
    var onMoveDown: () -> Void

    @FocusState private var isFocused: Bool

    var body: some View {
        TextField("Launch or define…", text: $query)
            .textFieldStyle(.plain)
            .font(.system(size: 28, weight: .regular, design: .default))
            .padding(.horizontal, 24)
            .padding(.vertical, 20)
            .focused($isFocused)
            .onAppear { isFocused = true }
            .onExitCommand { onEscape() }
            .onSubmit { onSubmit() }
            .onKeyPress(.upArrow)   { onMoveUp();   return .handled }
            .onKeyPress(.downArrow) { onMoveDown(); return .handled }
    }
}
