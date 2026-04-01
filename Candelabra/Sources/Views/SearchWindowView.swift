import SwiftUI

// MARK: - SearchWindowView

/// Root view hosted inside the NSPanel.
/// Contains the search bar and the expanding results list.
struct SearchWindowView: View {
    @ObservedObject var viewModel: SearchViewModel

    var body: some View {
        VStack(spacing: 0) {
            SearchBarView(
                query: $viewModel.query,
                onEscape: viewModel.dismiss,
                onSubmit: viewModel.confirm,
                onMoveUp: viewModel.moveUp,
                onMoveDown: viewModel.moveDown
            )

            if !viewModel.results.isEmpty {
                Divider()
                    .opacity(0.3)
                    .padding(.horizontal, 16)

                ResultsListView(
                    results: viewModel.results,
                    selectedIndex: viewModel.selectedIndex,
                    onSelect: { index in
                        viewModel.selectedIndex = index
                        viewModel.confirm()
                    }
                )
                .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
        .frame(width: 680)
        .fixedSize(horizontal: false, vertical: true)
        .animation(.spring(response: 0.3, dampingFraction: 0.8), value: viewModel.results.count)
        .onAppear { viewModel.bind() }
    }
}

