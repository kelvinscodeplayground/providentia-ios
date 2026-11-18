import SwiftUI

struct ContentView: View {
    @Environment(AuthUserStore.self) var authUserStore
    @State private var needInit: Bool = false
    @State private var showLogin: Bool = false

    var body: some View {
        TabView {
            Tab("Dashboard", systemImage: "house") {
                DashboardView()
            }

            Tab("Gain History", systemImage: "chart.bar") {
                GainHistoryView()
            }

            Tab("Profile", systemImage: "person") {
                ProfileView()
            }
        }
        .fullScreenCover(isPresented: $needInit) {
            NeedInitView()
        }
        .fullScreenCover(isPresented: $showLogin) {
            LoginView()
        }
        .task {
            await checkHealth()
        }
        .onChange(of: authUserStore.isLoggedIn) { _, isLoggedIn in
            if !isLoggedIn { showLogin = true }
        }
    }

    private func checkHealth() async {
        let url = AppConstants.baseURL.appendingPathComponent("healthcheck")
        var request = URLRequest(url: url)
        request.httpMethod = "GET"

        do {
            let (data, resp) = try await URLSession.shared.data(for: request)
            let healthcheckResponse = try JSONDecoder().decode(
                CommonApiResponse<HealthcheckResponse>.self, from: data)

            guard let httpResponse = resp as? HTTPURLResponse,
                (200...299).contains(httpResponse.statusCode)
            else {
                print(
                    "Healthcheck failed with status code: \((resp as? HTTPURLResponse)?.statusCode ?? -1)"
                )
                return
            }
            needInit = !healthcheckResponse.data.initialized

            if !authUserStore.isLoggedIn {
                showLogin = true
            }
        } catch {
            print("Error checking health: \(error)")
        }
    }
}

#Preview {
    ContentView()
        .environment(AuthUserStore())
}
