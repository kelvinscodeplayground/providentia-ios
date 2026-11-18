import SwiftUI

let baseUrl = "http://localhost:21007"

struct ContentView: View {
    @State private var needInit: Bool = false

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
        .task {
            await checkHealth()
        }
    }

    private func checkHealth() async {
        guard let url = URL(string: "\(baseUrl)/api/healthcheck") else { return }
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
        } catch {
            print("Error checking health: \(error)")
        }
    }
}

#Preview {
    ContentView()
}
