import SwiftUI

// MARK: - ResultsListView

struct ResultsListView: View {
    let results: [SearchResult]
    let selectedIndex: Int
    let onSelect: (Int) -> Void

    var body: some View {
        VStack(spacing: 2) {
            ForEach(Array(results.enumerated()), id: \.element.id) { index, result in
                ResultRowView(
                    result: result,
                    isSelected: index == selectedIndex
                )
                .onTapGesture { 
                    let i = index
                    Task { @MainActor in onSelect(i) }
                }
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 8)
    }
}

// MARK: - ResultRowView

struct ResultRowView: View {
    let result: SearchResult
    let isSelected: Bool

    // Accent color for the "wick" — warm gold, falls back to system accent.
    private let wickColor = Color(nsColor: .controlAccentColor)

    var body: some View {
        HStack(spacing: 12) {
            // Wick: subtle left-edge indicator
            RoundedRectangle(cornerRadius: 1.5)
                .fill(isSelected ? wickColor : .clear)
                .frame(width: 3, height: 28)

            // Icon
            if let icon = result.icon {
                Image(nsImage: icon)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 32, height: 32)
            } else {
                Image(systemName: iconName(for: result.kind))
                    .font(.system(size: 20))
                    .frame(width: 32, height: 32)
                    .foregroundStyle(.secondary)
            }

            // Text
            VStack(alignment: .leading, spacing: 2) {
                if result.kind == .definition || result.kind == .translation {
                    // Language mode: serif for definitions, slightly larger.
                    Text(result.title)
                        .font(.system(size: 16, weight: .medium, design: .serif))
                        .lineLimit(1)
                } else {
                    Text(result.title)
                        .font(.system(size: 16, weight: .medium))
                        .lineLimit(1)
                }

                Text(result.subtitle)
                    .font(.system(size: 12))
                    .foregroundStyle(.tertiary)
                    .lineLimit(1)
            }

            Spacer()
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 6)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(isSelected ? Color.primary.opacity(0.07) : .clear)
        )
        .contentShape(Rectangle())
    }

    private func iconName(for kind: SearchResult.Kind) -> String {
        switch kind {
        case .app:         return "app.fill"
        case .command:     return "terminal.fill"
        case .definition:  return "book.fill"
        case .translation: return "globe"
        case .document:    return "doc.fill"
        }
    }
}
