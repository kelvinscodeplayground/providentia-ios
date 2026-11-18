import SwiftUI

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
            try? await Task.sleep(for: .seconds(5))
            needInit = true
        }
    }
}

#Preview {
    ContentView()
}
