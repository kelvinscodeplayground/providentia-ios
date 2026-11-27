import SwiftUI

struct GainHistoryView: View {
    @State private var loadState: LoadState = .idle

    private enum LoadState: Equatable {
        case idle
        case loading
        case error(String)
    }

    var body: some View {
        NavigationStack {
            VStack {
                Text("Gain History")
            }.navigationTitle("Gain History")
        }
    }

    @ViewBuilder
    private var sheetContent: some View {
        switch loadState {
        case .idle:
            EmptyView()
        case .loading:
            ProgressView("Loading...")
                .padding()
        case .error(let message):
            VStack(spacing: 12) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .font(.largeTitle)
                    .foregroundStyle(.red)
                Text(message)
                    .multilineTextAlignment(.center)
                HStack {
                    Button("Dismiss") { loadState = .idle }
                        .buttonStyle(.bordered)
                    Button("Retry") { Task { await loadHistory() } }
                        .buttonStyle(.borderedProminent)
                }
            }
            .padding()
        }
    }

    private func loadHistory() async {
        loadState = .loading
        do {
            // Simulate a network call with a delay
            try await Task.sleep(nanoseconds: 2 * 1_000_000_000)
            // Simulate a successful response
            loadState = .idle
        } catch {
            loadState = .error("Failed to load gain history. Please try again.")
        }
    }
}
