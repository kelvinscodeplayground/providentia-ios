import SwiftUI

struct DashboardView: View {
    @Environment(AuthUserStore.self) private var authUserStore
    @State private var loadState: LoadState = .idle
    @State private var overviewData: OverviewApiResponse? = nil

    private enum LoadState: Equatable {
        case idle
        case loading
        case error(String)
    }

    // Sheet is shown whenever we are loading or in an error state.
    private var isSheetPresented: Binding<Bool> {
        Binding(
            get: { loadState != .idle },
            set: { if !$0 { loadState = .idle } }
        )
    }

    var body: some View {
        NavigationStack {
            VStack {
                VStack {
                    HStack {
                        Text("Total: ")
                        Text(overviewData?.total.formatted() ?? "-")
                    }

                    HStack {
                        Text("Free: ")
                        Text(overviewData?.free.formatted() ?? "-")
                    }

                    HStack {
                        Text("Paid: ")
                        Text(overviewData?.paid.formatted() ?? "-")
                    }
                }

                Spacer()
            }
            .navigationTitle("Dashboard")
            .sheet(isPresented: isSheetPresented) {
                sheetContent
                    .frame(maxWidth: .infinity)
                    .presentationDetents([.height(200)])
                    .presentationDragIndicator(loadState == .loading ? .hidden : .visible)
                    .interactiveDismissDisabled(loadState == .loading)
            }
            .task {
                await loadOverview()
            }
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
                    Button("Retry") { Task { await loadOverview() } }
                        .buttonStyle(.borderedProminent)
                }
            }
            .padding()
        }
    }

    private func loadOverview() async {
        loadState = .loading
        do {
            overviewData = try await fetchOverviewData()
            loadState = .idle
        } catch Net.NetError.unauthorized {
            // Net already routes to login; don't show the error sheet.
            loadState = .idle
            await authUserStore.logout()
        } catch {
            loadState = .error("Failed to load dashboard. Please try again.")
        }
    }

    private func fetchOverviewData() async throws -> OverviewApiResponse {
        let url = AppConstants.baseURL.appendingPathComponent("/stats/overview")

        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        let (data, http) = try await Net.data(for: request)
        print("overview status:", http.statusCode)
        guard (200...299).contains(http.statusCode) else {
            throw URLError(.badServerResponse)
        }

        let body = try JSONDecoder().decode(CommonApiResponse<OverviewApiResponse>.self, from: data)
        guard body.success else {
            throw URLError(.badServerResponse)
        }
        return body.data
    }
}
